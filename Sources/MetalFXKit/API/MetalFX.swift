//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 16/04/26.
//

import Foundation
import UIKit

public enum MetalFX {

    @available(iOS 13.0.0, *)
    public static func passthrough(_ image: UIImage) async throws -> UIImage {
        try MetalRenderer.runPassthrough(on: image)
    }
    
    @available(iOS 13.0.0, *)
    public static func blur(
        _ image: UIImage,
        radius: Float
    ) async throws -> UIImage {

        try MetalRenderer.run(
            shader: "gaussianBlur",
            image: image,
            params: [radius]
        )
    }
    
    @available(iOS 13.0.0, *)
    public static func fade(
        from imageA: UIImage,
        to imageB: UIImage,
        progress: Float
    ) async throws -> UIImage {

        try MetalRenderer.runTransition(
            shader: "fadeTransition",
            from: imageA,
            to: imageB,
            progress: progress
        )
    }
    
    @available(iOS 13.0.0, *)
    public static func directionalWipe(
        from: UIImage,
        to: UIImage,
        progress: Float
    ) async throws -> UIImage {

        try MetalRenderer.runTransition(
            shader: "directionalWipe",
            from: from,
            to: to,
            progress: progress
        )
    }
}
