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
}
