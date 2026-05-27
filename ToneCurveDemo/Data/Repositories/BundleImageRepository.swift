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
    func loadSampleImage() async throws -> CGImage {
        // TODO: load sample image from asset catalog
        throw CocoaError(.fileReadNoSuchFile)
    }
}
