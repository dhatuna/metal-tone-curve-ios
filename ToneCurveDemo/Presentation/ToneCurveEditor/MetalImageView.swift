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
    let renderer: ToneCurveRenderer
    let inputTexture: MTLTexture?
    let curves: CurveSet

    func makeCoordinator() -> Coordinator {
        Coordinator(renderer: renderer, commandQueue: metal.commandQueue)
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
        uiView.setNeedsDisplay()
    }

    @MainActor
    final class Coordinator: NSObject, MTKViewDelegate {
        private let renderer: ToneCurveRenderer
        private let commandQueue: MTLCommandQueue
        var inputTexture: MTLTexture?
        var curves: CurveSet = .identity

        init(renderer: ToneCurveRenderer, commandQueue: MTLCommandQueue) {
            self.renderer = renderer
            self.commandQueue = commandQueue
        }

        nonisolated func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let input = inputTexture,
                  let drawable = view.currentDrawable,
                  let commandBuffer = commandQueue.makeCommandBuffer() else {
                return
            }

            renderer.encode(
                commandBuffer: commandBuffer,
                input: input,
                curves: curves,
                output: drawable.texture
            )
            commandBuffer.present(drawable)
            commandBuffer.commit()
        }
    }
}
