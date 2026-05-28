//
//  AppDependencies.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import Combine

@MainActor
final class AppDependencies: ObservableObject {
    let metal: MetalDevice
    let evaluator: EvaluateCurveUseCase
    let lutGenerator: GenerateLUTUseCase
    let computeRenderer: ToneCurveRenderer
    let fragmentRenderer: ToneCurveFragmentRenderer
    let imageRepository: ImageRepository

    init() {
        let metal = MetalDevice()
        let evaluator = MonotoneCubicInterpolator()
        let lutGenerator = CurveLUTGenerator(evaluator: evaluator)

        self.metal = metal
        self.evaluator = evaluator
        self.lutGenerator = lutGenerator
        self.computeRenderer = ToneCurveRenderer(metal: metal, generateLUT: lutGenerator)
        self.fragmentRenderer = ToneCurveFragmentRenderer(metal: metal, generateLUT: lutGenerator)
        self.imageRepository = BundleImageRepository()
    }
}
