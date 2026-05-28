//
//  MetalImageView.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import SwiftUI
import MetalKit

struct MetalImageView: UIViewRepresentable {
    let metal: MetalDevice
    let computeRenderer: ToneCurveRenderer
    let fragmentRenderer: ToneCurveFragmentRenderer
    let pipelineMode: PipelineMode
    let inputTexture: MTLTexture?
    let curves: CurveSet
    let onFrameTime: (Double) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            computeRenderer: computeRenderer,
            fragmentRenderer: fragmentRenderer,
            commandQueue: metal.commandQueue
        )
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: metal.device)
        view.delegate = context.coordinator
        view.framebufferOnly = false
        view.colorPixelFormat = .rgba8Unorm
        view.isPaused = true
        view.enableSetNeedsDisplay = true
        view.autoResizeDrawable = true
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        (view.layer as? CAMetalLayer)?.colorspace = CGColorSpace(name: CGColorSpace.displayP3)
        return view
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.inputTexture = inputTexture
        context.coordinator.curves = curves
        context.coordinator.pipelineMode = pipelineMode
        context.coordinator.onFrameTime = onFrameTime
        uiView.setNeedsDisplay()
    }

    @MainActor
    final class Coordinator: NSObject, MTKViewDelegate {
        private let computeRenderer: ToneCurveRenderer
        private let fragmentRenderer: ToneCurveFragmentRenderer
        private let commandQueue: MTLCommandQueue
        var inputTexture: MTLTexture?
        var curves: CurveSet = .identity
        var pipelineMode: PipelineMode = .compute
        var onFrameTime: ((Double) -> Void)?

        init(
            computeRenderer: ToneCurveRenderer,
            fragmentRenderer: ToneCurveFragmentRenderer,
            commandQueue: MTLCommandQueue
        ) {
            self.computeRenderer = computeRenderer
            self.fragmentRenderer = fragmentRenderer
            self.commandQueue = commandQueue
        }

        nonisolated func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let input = inputTexture,
                  let drawable = view.currentDrawable,
                  let commandBuffer = commandQueue.makeCommandBuffer() else {
                return
            }

            switch pipelineMode {
            case .compute:
                computeRenderer.encode(
                    commandBuffer: commandBuffer,
                    input: input,
                    curves: curves,
                    output: drawable.texture
                )
            case .fragment:
                fragmentRenderer.encode(
                    commandBuffer: commandBuffer,
                    input: input,
                    curves: curves,
                    output: drawable.texture
                )
            }

            let callback = onFrameTime
            commandBuffer.addCompletedHandler { buf in
                let ms = (buf.gpuEndTime - buf.gpuStartTime) * 1000
                DispatchQueue.main.async {
                    callback?(ms)
                }
            }

            commandBuffer.present(drawable)
            commandBuffer.commit()
        }
    }
}
