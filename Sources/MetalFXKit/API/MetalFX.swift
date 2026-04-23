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
            progress: progress,
            direction: nil
        )
    }
    
    
    
    
    
    public static func prepareImagesForTransition(
        from: UIImage,
        to: UIImage
    ) -> (UIImage, UIImage) {
        let target = from.size
        return (from, to.resized(to: target))
    }
    
    @available(iOS 13.0.0, *)
    public static func directionalWipe(
        from: UIImage,
        to: UIImage,
        progress: Float,
        direction: WipeDirection
    ) async throws -> UIImage {
        
//        let a: UIImage
//        let b: UIImage
//
//        if autoResize {
//            let target = from.size
//            a = from
//            b = to.resized(to: target)
//        } else {
//            a = from
//            b = to
//        }

        try MetalRenderer.runTransition(
            shader: "directionalWipe",
            from: from,
            to: to,
            progress: progress,
            direction: direction.vector
        )
    }
    
    
    
    
    @available(iOS 13.0.0, *)
    public static func edgeBleed(
        _ image: UIImage,
        bleedRadius: Float,
        blurRadius: Float,
        padding: Int = 64
    ) async throws -> UIImage {

        try MetalRenderer.runEffect(
            shader: "edgeBleedBlur",
            image: image,
            params: [bleedRadius, blurRadius],
            padding: padding
        )
    }
}
