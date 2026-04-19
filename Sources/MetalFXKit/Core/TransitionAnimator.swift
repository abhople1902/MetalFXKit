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
        steps: Int = 30,
        render: @escaping @Sendable (Float) async -> UIImage?,
        update: @escaping @MainActor (UIImage?) -> Void
    ) {
        Task {
            let frameTime = duration / Double(steps)

            for step in 0...steps {
                let progress = Float(step) / Float(steps)

                let image = await render(progress)

                await update(image)

                try? await Task.sleep(
                    nanoseconds: UInt64(frameTime * 1_000_000_000)
                )
            }
        }
    }
}
