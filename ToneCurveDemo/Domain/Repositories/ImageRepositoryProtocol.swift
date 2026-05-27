//
//  ImageRepositoryProtocol.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import CoreGraphics

protocol ImageRepository {
    func loadSampleImage() async throws -> CGImage
}
