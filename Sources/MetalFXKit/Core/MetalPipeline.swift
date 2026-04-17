//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 16/04/26.
//

import Foundation
import Metal

final class MetalPipeline {

    static func makeComputePipeline(functionName: String) throws -> MTLComputePipelineState {
        let device = MetalContext.shared.device

        let bundle = Bundle.module
        let library = try device.makeDefaultLibrary(bundle: bundle)

        guard let function = library.makeFunction(name: functionName) else {
            throw NSError(domain: "Shader not found", code: -1)
        }

        return try device.makeComputePipelineState(function: function)
    }
}
