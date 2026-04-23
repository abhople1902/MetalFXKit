//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 17/04/26.
//

import Foundation

import Metal
import UIKit

final class MetalRenderer {

    static func runPassthrough(on image: UIImage) throws -> UIImage {
        let context = MetalContext.shared
        let device = context.device
        let queue = context.commandQueue

        guard
            let inputTexture = TextureLoader.texture(from: image, device: device),
            let outputTexture = TextureLoader.emptyTexture(
                width: inputTexture.width,
                height: inputTexture.height,
                device: device
            )
        else {
            throw NSError(domain: "Texture error", code: -1)
        }

        let pipeline = try MetalPipeline.makeComputePipeline(functionName: "passthrough")

        guard
            let commandBuffer = queue.makeCommandBuffer(),
            let encoder = commandBuffer.makeComputeCommandEncoder()
        else {
            throw NSError(domain: "Command buffer error", code: -1)
        }

        encoder.setComputePipelineState(pipeline)
        encoder.setTexture(inputTexture, index: 0)
        encoder.setTexture(outputTexture, index: 1)

        let w = pipeline.threadExecutionWidth
        let h = pipeline.maxTotalThreadsPerThreadgroup / w

        let threadsPerGroup = MTLSize(width: w, height: h, depth: 1)
        let threadsPerGrid = MTLSize(
            width: inputTexture.width,
            height: inputTexture.height,
            depth: 1
        )

        encoder.dispatchThreads(threadsPerGrid, threadsPerThreadgroup: threadsPerGroup)

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        return TextureLoader.image(from: outputTexture)
    }
    
    static func run(
        shader: String,
        image: UIImage,
        params: [Float] = []
    ) throws -> UIImage {

        let context = MetalContext.shared
        let device = context.device
        let queue = context.commandQueue

        guard
            let inputTexture = TextureLoader.texture(from: image, device: device),
            let outputTexture = TextureLoader.emptyTexture(
                width: inputTexture.width,
                height: inputTexture.height,
                device: device
            )
        else {
            throw NSError(domain: "Texture error", code: -1)
        }

        let pipeline = try MetalPipeline.makeComputePipeline(functionName: shader)

        guard
            let commandBuffer = queue.makeCommandBuffer(),
            let encoder = commandBuffer.makeComputeCommandEncoder()
        else {
            throw NSError(domain: "Command buffer error", code: -1)
        }

        encoder.setComputePipelineState(pipeline)
        encoder.setTexture(inputTexture, index: 0)
        encoder.setTexture(outputTexture, index: 1)

        if !params.isEmpty {
            var p = params
            encoder.setBytes(&p, length: MemoryLayout<Float>.size * p.count, index: 0)
        }

        let w = pipeline.threadExecutionWidth
        let h = pipeline.maxTotalThreadsPerThreadgroup / w

        let threadsPerGroup = MTLSize(width: w, height: h, depth: 1)
        let threadsPerGrid = MTLSize(
            width: inputTexture.width,
            height: inputTexture.height,
            depth: 1
        )

        encoder.dispatchThreads(threadsPerGrid, threadsPerThreadgroup: threadsPerGroup)

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        return TextureLoader.image(from: outputTexture)
    }
    
    
    struct WipeUniforms {
        var progress: Float
        var direction: SIMD2<Float>
    }
    
    static func runTransition(
        shader: String,
        from imageA: UIImage,
        to imageB: UIImage,
        progress: Float,
        direction: SIMD2<Float>?
    ) throws -> UIImage {

        let context = MetalContext.shared
        let device = context.device
        let queue = context.commandQueue

        
        guard
            let texA = TextureLoader.texture(from: imageA, device: device)
        else {
            throw MetalRendererError.textureCreationFailed("Failed to create texture from imageA")
        }

        guard
            let texB = TextureLoader.texture(from: imageB, device: device)
        else {
            throw MetalRendererError.textureCreationFailed("Failed to create texture from imageB")
        }
        
        guard texA.width == texB.width,
              texA.height == texB.height else {
            throw MetalRendererError.sizeMismatch(
                a: CGSize(width: texA.width, height: texA.height),
                b: CGSize(width: texB.width, height: texB.height)
            )
        }
        
        
        guard let outTex = TextureLoader.emptyTexture(
            width: texA.width,
            height: texA.height,
            device: device
        )
        else {
            throw MetalRendererError.textureCreationFailed("Failed to create output texture")
        }
        
        

        let pipeline = try MetalPipeline.makeComputePipeline(functionName: shader)

        guard
            let commandBuffer = queue.makeCommandBuffer(),
            let encoder = commandBuffer.makeComputeCommandEncoder()
        else {
            throw MetalRendererError.commandBufferCreationFailed
        }

        encoder.setComputePipelineState(pipeline)

        // Textures
        encoder.setTexture(texA, index: 0)
        encoder.setTexture(texB, index: 1)
        encoder.setTexture(outTex, index: 2)

        // Progress (THIS is step 2 in practice)
        var uniforms: WipeUniforms
        if let dir = direction {
            uniforms = WipeUniforms(
                progress: max(0, min(progress, 1)),
                direction: dir
            )
            encoder.setBytes(
                &uniforms,
                length: MemoryLayout<WipeUniforms>.stride,
                index: 0
            )
        } else {
//            var p = max(0, min(progress, 1)) // clamp
//            encoder.setBytes(
//                &p,
//                length: MemoryLayout<Float>.size,
//                index: 0
//            )
            uniforms = WipeUniforms(
                progress: max(0, min(progress, 1)),
                direction: SIMD2(0, 0)
            )
            encoder.setBytes(
                &uniforms,
                length: MemoryLayout<WipeUniforms>.stride,
                index: 0
            )
        }

        
        dispatch(encoder: encoder, pipeline: pipeline, width: texA.width, height: texA.height)

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        return TextureLoader.image(from: outTex)
    }
    
    
    private static func dispatch(
        encoder: MTLComputeCommandEncoder,
        pipeline: MTLComputePipelineState,
        width: Int,
        height: Int
    ) {
        let w = pipeline.threadExecutionWidth
        let h = pipeline.maxTotalThreadsPerThreadgroup / w

        let threadsPerGroup = MTLSize(width: w, height: h, depth: 1)
        let threadsPerGrid = MTLSize(width: width, height: height, depth: 1)

        encoder.dispatchThreads(threadsPerGrid, threadsPerThreadgroup: threadsPerGroup)
    }
    
    
    
    
    static func runEffect(
        shader: String,
        image: UIImage,
        params: [Float] = [],
        padding: Int
    ) throws -> UIImage {

        let context = MetalContext.shared
        let device = context.device
        let queue = context.commandQueue

        guard
            let inputTexture = TextureLoader.texture(from: image, device: device)
        else {
            throw MetalRendererError.textureCreationFailed("Input texture failed")
        }

        let outWidth  = inputTexture.width + padding * 2
        let outHeight = inputTexture.height + padding * 2

        guard
            let outputTexture = TextureLoader.emptyTexture(
                width: outWidth,
                height: outHeight,
                device: device
            )
        else {
            throw MetalRendererError.textureCreationFailed("Output texture failed")
        }

        let pipeline = try MetalPipeline.makeComputePipeline(functionName: shader)

        guard
            let commandBuffer = queue.makeCommandBuffer(),
            let encoder = commandBuffer.makeComputeCommandEncoder()
        else {
            throw MetalRendererError.commandBufferCreationFailed
        }

        encoder.setComputePipelineState(pipeline)

        encoder.setTexture(inputTexture, index: 0)
        encoder.setTexture(outputTexture, index: 1)

        // Pass params
        if !params.isEmpty {
            var p = params
            encoder.setBytes(&p, length: MemoryLayout<Float>.size * p.count, index: 0)
        }

        // Pass padding info (VERY IMPORTANT)
        var pad = SIMD2<Int32>(Int32(padding), Int32(padding))
        encoder.setBytes(&pad, length: MemoryLayout<SIMD2<Int32>>.stride, index: 1)

        dispatch(
            encoder: encoder,
            pipeline: pipeline,
            width: outWidth,
            height: outHeight
        )

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        return TextureLoader.image(from: outputTexture)
    }
}
