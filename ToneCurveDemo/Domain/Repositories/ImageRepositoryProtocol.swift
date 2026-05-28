//
//  ImageRepositoryProtocol.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import CoreGraphics

nonisolated protocol ImageRepository: Sendable {
    var sampleNames: [String] { get }
    func loadImage(named: String) throws -> CGImage
}

nonisolated enum ImageRepositoryError: Error {
    case notFound(String)
    case decodingFailed(String)
}
