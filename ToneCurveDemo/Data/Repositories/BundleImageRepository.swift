//
//  BundleImageRepository.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import CoreGraphics
import UIKit

final class BundleImageRepository: ImageRepository {
    let sampleNames: [String] = [
        "IMG_7979",
        "IMG_6817",
        "IMG_0402",
        "IMG_2654"
    ]

    func loadImage(named name: String) throws -> CGImage {
        guard let uiImage = UIImage(named: name) else {
            throw ImageRepositoryError.notFound(name)
        }
        guard let cgImage = uiImage.cgImage else {
            throw ImageRepositoryError.decodingFailed(name)
        }
        return cgImage
    }
}
