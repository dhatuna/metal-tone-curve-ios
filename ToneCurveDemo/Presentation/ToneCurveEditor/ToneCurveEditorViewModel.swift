//
//  ToneCurveEditorViewModel.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import Combine
import Metal
import MetalKit

@MainActor
final class ToneCurveEditorViewModel: ObservableObject {
    @Published var curve: ToneCurve
    @Published var selectedSampleName: String
    @Published private(set) var inputTexture: MTLTexture?

    let metal: MetalDevice
    let renderer: ToneCurveRenderer
    let evaluator: EvaluateCurveUseCase
    let availableSamples: [String]

    private let imageRepository: ImageRepository
    private let textureLoader: MTKTextureLoader

    init(
        metal: MetalDevice,
        renderer: ToneCurveRenderer,
        evaluator: EvaluateCurveUseCase,
        imageRepository: ImageRepository,
        initialCurve: ToneCurve
    ) {
        self.metal = metal
        self.renderer = renderer
        self.evaluator = evaluator
        self.imageRepository = imageRepository
        self.curve = initialCurve
        self.availableSamples = imageRepository.sampleNames
        self.selectedSampleName = imageRepository.sampleNames.first ?? ""
        self.textureLoader = MTKTextureLoader(device: metal.device)
    }

    var imageAspectRatio: CGFloat {
        guard let t = inputTexture, t.height > 0 else { return 1 }
        return CGFloat(t.width) / CGFloat(t.height)
    }

    func loadSelectedSample() {
        do {
            let cgImage = try imageRepository.loadImage(named: selectedSampleName)
            let texture = try textureLoader.newTexture(
                cgImage: cgImage,
                options: [
                    .SRGB: NSNumber(value: false),
                    .textureUsage: NSNumber(value: MTLTextureUsage.shaderRead.rawValue),
                    .textureStorageMode: NSNumber(value: MTLStorageMode.shared.rawValue)
                ]
            )
            self.inputTexture = texture
        } catch {
            print("Failed to load \(selectedSampleName): \(error)")
        }
    }

    func resetCurve() {
        curve = .identity(channel: curve.channel)
    }
}
