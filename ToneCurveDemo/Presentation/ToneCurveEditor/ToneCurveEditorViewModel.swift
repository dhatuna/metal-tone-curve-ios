//
//  ToneCurveEditorViewModel.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import Combine

@MainActor
final class ToneCurveEditorViewModel: ObservableObject {
    @Published var curve: ToneCurve

    private let renderer: ToneCurveRenderer
    private let imageRepository: ImageRepository

    init(renderer: ToneCurveRenderer, imageRepository: ImageRepository, initialCurve: ToneCurve) {
        self.renderer = renderer
        self.imageRepository = imageRepository
        self.curve = initialCurve
    }
}
