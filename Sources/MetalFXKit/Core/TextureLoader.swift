//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 17/04/26.
//

import Foundation
import Metal
import MetalKit
import UIKit

enum TextureLoader {

    static func texture(from image: UIImage, device: MTLDevice) -> MTLTexture? {
        guard let cgImage = image.cgImage else { return nil }

        let loader = MTKTextureLoader(device: device)
        return try? loader.newTexture(cgImage: cgImage, options: [
            MTKTextureLoader.Option.SRGB: false
        ])
    }

    static func emptyTexture(width: Int, height: Int, device: MTLDevice) -> MTLTexture? {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: width,
            height: height,
            mipmapped: false
        )

        desc.usage = [.shaderRead, .shaderWrite]
        return device.makeTexture(descriptor: desc)
    }

    static func image(from texture: MTLTexture) -> UIImage {
        let width = texture.width
        let height = texture.height
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width

        var bytes = [UInt8](repeating: 0, count: width * height * bytesPerPixel)

        texture.getBytes(
            &bytes,
            bytesPerRow: bytesPerRow,
            from: MTLRegionMake2D(0, 0, width, height),
            mipmapLevel: 0
        )

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let ctx = CGContext(
            data: &bytes,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!

        let cgImage = ctx.makeImage()!
        return UIImage(cgImage: cgImage)
    }
}
