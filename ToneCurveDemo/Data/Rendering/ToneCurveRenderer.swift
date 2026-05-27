//
//  ToneCurveRenderer.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Metal

final class ToneCurveRenderer {
    private let metal: MetalDevice
    private let generateLUT: GenerateLUTUseCase

    init(metal: MetalDevice, generateLUT: GenerateLUTUseCase) {
        self.metal = metal
        self.generateLUT = generateLUT
    }

    func render(input: MTLTexture, curve: ToneCurve, into output: MTLTexture) {
        // TODO: build LUT texture, dispatch apply_tone_curve compute kernel
    }
}
