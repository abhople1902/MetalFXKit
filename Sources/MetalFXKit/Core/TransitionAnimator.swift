//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 18/04/26.
//

import Foundation

import UIKit

public struct TransitionAnimator {

    @available(iOS 13.0, *)
    public static func animate(
        duration: Double,
        steps: Int = 30, // can keep but no longer critical
        render: @escaping @Sendable (Float) async -> UIImage?,
        update: @escaping @MainActor (UIImage?) -> Void
    ) {
        Task {
            let start = CACurrentMediaTime()

            while true {
                let elapsed = CACurrentMediaTime() - start
                let progress = Float(min(elapsed / duration, 1.0))

                let image = await render(progress)
                await update(image)

                if progress >= 1.0 {
                    break
                }

                // small delay to avoid tight loop (not frame-defining anymore)
                try? await Task.sleep(nanoseconds: 16_000_000) // ~60 FPS cap
            }
        }
    }
}
