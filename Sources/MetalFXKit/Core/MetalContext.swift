//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 16/04/26.
//

import Foundation
import Metal

final class MetalContext: @unchecked Sendable {
    static let shared = MetalContext()

    let device: MTLDevice
    let commandQueue: MTLCommandQueue

    private init() {
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue()
        else {
            fatalError("Metal not supported")
        }

        self.device = device
        self.commandQueue = queue
    }
}
