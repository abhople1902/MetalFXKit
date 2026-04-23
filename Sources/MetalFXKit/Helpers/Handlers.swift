//
//  File.swift
//  MetalFXKit
//
//  Created by Ayush Bhople on 21/04/26.
//

import Foundation

enum MetalRendererError: Error {
    case textureCreationFailed(String)
    case sizeMismatch(
        a: CGSize,
        b: CGSize
    )
    case commandBufferCreationFailed
}


public enum WipeDirection {
    case leftToRight
    case rightToLeft
    case topToBottom
    case bottomToTop
    case diagonalTLtoBR
    case diagonalBRtoTL
    case diagonalTRtoBL
    case diagonalBLtoTR

    var vector: SIMD2<Float> {
        switch self {
        case .leftToRight: return SIMD2(1, 0)
        case .rightToLeft: return SIMD2(-1, 0)
        case .topToBottom: return SIMD2(0, 1)
        case .bottomToTop: return SIMD2(0, -1)

        case .diagonalTLtoBR: return SIMD2(1, 1)
        case .diagonalBRtoTL: return SIMD2(-1, -1)
        case .diagonalTRtoBL: return SIMD2(-1, 1)
        case .diagonalBLtoTR: return SIMD2(1, -1)
        }
    }
}
