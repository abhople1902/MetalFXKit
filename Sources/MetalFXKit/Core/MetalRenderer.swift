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
    
    
//    static func runTransition(
//        shader: String,
//        from imageA: UIImage,
//        to imageB: UIImage,
//        params: [Float] = []
//    ) throws -> UIImage {
//
//        let context = MetalContext.shared
//        let device = context.device
//        let queue = context.commandQueue
//
//        guard
//            let texA = TextureLoader.texture(from: imageA, device: device),
//            let texB = TextureLoader.texture(from: imageB, device: device),
//            texA.width == texB.width,
//            texA.height == texB.height,
//            let outTex = TextureLoader.emptyTexture(
//                width: texA.width,
//                height: texA.height,
//                device: device
//            )
//        else {
//            throw NSError(domain: "Texture error", code: -1)
//        }
//
//        let pipeline = try MetalPipeline.makeComputePipeline(functionName: shader)
//
//        guard
//            let commandBuffer = queue.makeCommandBuffer(),
//            let encoder = commandBuffer.makeComputeCommandEncoder()
//        else {
//            throw NSError(domain: "Command buffer error", code: -1)
//        }
//
//        encoder.setComputePipelineState(pipeline)
//
//        // Two input textures
//        encoder.setTexture(texA, index: 0)
//        encoder.setTexture(texB, index: 1)
//        encoder.setTexture(outTex, index: 2)
//
//        if !params.isEmpty {
//            var p = params
//            encoder.setBytes(&p, length: MemoryLayout<Float>.size * p.count, index: 0)
//        }
//
//        let w = pipeline.threadExecutionWidth
//        let h = pipeline.maxTotalThreadsPerThreadgroup / w
//
//        let threadsPerGroup = MTLSize(width: w, height: h, depth: 1)
//        let threadsPerGrid = MTLSize(width: texA.width, height: texA.height, depth: 1)
//
//        encoder.dispatchThreads(threadsPerGrid, threadsPerThreadgroup: threadsPerGroup)
//
//        encoder.endEncoding()
//        commandBuffer.commit()
//        commandBuffer.waitUntilCompleted()
//
//        return TextureLoader.image(from: outTex)
//    }
    
    
    static func runTransition(
        shader: String,
        from imageA: UIImage,
        to imageB: UIImage,
        progress: Float
    ) throws -> UIImage {

        let context = MetalContext.shared
        let device = context.device
        let queue = context.commandQueue

        guard
            let texA = TextureLoader.texture(from: imageA, device: device),
            let texB = TextureLoader.texture(from: imageB, device: device),
            texA.width == texB.width,
            texA.height == texB.height,
            let outTex = TextureLoader.emptyTexture(
                width: texA.width,
                height: texA.height,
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

        // Textures
        encoder.setTexture(texA, index: 0)
        encoder.setTexture(texB, index: 1)
        encoder.setTexture(outTex, index: 2)

        // Progress (THIS is step 2 in practice)
        var p = max(0, min(progress, 1)) // clamp
        encoder.setBytes(
            &p,
            length: MemoryLayout<Float>.size,
            index: 0
        )

        let w = pipeline.threadExecutionWidth
        let h = pipeline.maxTotalThreadsPerThreadgroup / w

        let threadsPerGroup = MTLSize(width: w, height: h, depth: 1)
        let threadsPerGrid = MTLSize(
            width: texA.width,
            height: texA.height,
            depth: 1
        )

        encoder.dispatchThreads(threadsPerGrid, threadsPerThreadgroup: threadsPerGroup)

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        return TextureLoader.image(from: outTex)
    }
    
    
}
