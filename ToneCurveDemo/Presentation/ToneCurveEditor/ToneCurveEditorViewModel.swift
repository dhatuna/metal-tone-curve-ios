//
//  ToneCurveEditorViewModel.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation
import SwiftUI
import Combine
import Metal
import MetalKit

@MainActor
final class ToneCurveEditorViewModel: ObservableObject {
    @Published var curves: CurveSet
    @Published var activeChannel: CurveChannel = .rgb
    @Published var selectedSampleName: String
    @Published private(set) var inputTexture: MTLTexture?
    @Published var isComparingOriginal: Bool = false
    @Published var pipelineMode: PipelineMode = .compute
    @Published private(set) var frameTimeMs: Double = 0

    var effectiveCurves: CurveSet {
        isComparingOriginal ? .identity : curves
    }

    let metal: MetalDevice
    let computeRenderer: ToneCurveRenderer
    let fragmentRenderer: ToneCurveFragmentRenderer
    let evaluator: EvaluateCurveUseCase
    let availableSamples: [String]

    private let imageRepository: ImageRepository
    private let textureLoader: MTKTextureLoader

    init(
        metal: MetalDevice,
        computeRenderer: ToneCurveRenderer,
        fragmentRenderer: ToneCurveFragmentRenderer,
        evaluator: EvaluateCurveUseCase,
        imageRepository: ImageRepository,
        initialCurves: CurveSet = .identity
    ) {
        self.metal = metal
        self.computeRenderer = computeRenderer
        self.fragmentRenderer = fragmentRenderer
        self.evaluator = evaluator
        self.imageRepository = imageRepository
        self.curves = initialCurves
        self.availableSamples = imageRepository.sampleNames
        self.selectedSampleName = imageRepository.sampleNames.first ?? ""
        self.textureLoader = MTKTextureLoader(device: metal.device)
    }

    var imageAspectRatio: CGFloat {
        guard let t = inputTexture, t.height > 0 else { return 1 }
        return CGFloat(t.width) / CGFloat(t.height)
    }

    var activeCurveBinding: Binding<ToneCurve> {
        Binding(
            get: { self.curves[self.activeChannel] },
            set: { self.curves[self.activeChannel] = $0 }
        )
    }

    func loadSelectedSample() async {
        let name = selectedSampleName
        do {
            let cgImage = try await Task.detached(priority: .userInitiated) { [repo = imageRepository] in
                try repo.loadImage(named: name)
            }.value

            let texture = try await textureLoader.newTexture(
                cgImage: cgImage,
                options: [
                    .SRGB: NSNumber(value: false),
                    .textureUsage: NSNumber(value: MTLTextureUsage.shaderRead.rawValue),
                    .textureStorageMode: NSNumber(value: MTLStorageMode.shared.rawValue)
                ]
            )
            guard name == selectedSampleName else { return }
            self.inputTexture = texture
        } catch {
            print("Failed to load \(name): \(error)")
        }
    }

    func resetActiveChannel() {
        curves[activeChannel] = .identity(channel: activeChannel)
    }

    func recordFrameTime(_ ms: Double) {
        frameTimeMs = frameTimeMs == 0 ? ms : frameTimeMs * 0.9 + ms * 0.1
    }
}
