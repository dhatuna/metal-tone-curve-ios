//
//  ToneCurveFragmentRenderer.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Metal

final class ToneCurveFragmentRenderer {
    private let metal: MetalDevice
    private let generateLUT: GenerateLUTUseCase
    private let pipelineState: MTLRenderPipelineState
    private let lutSize = 256

    init(
        metal: MetalDevice,
        generateLUT: GenerateLUTUseCase,
        colorPixelFormat: MTLPixelFormat = .rgba8Unorm
    ) {
        self.metal = metal
        self.generateLUT = generateLUT

        guard let vertexFn = metal.library.makeFunction(name: "tone_curve_vertex"),
              let fragmentFn = metal.library.makeFunction(name: "tone_curve_fragment") else {
            fatalError("Missing tone_curve_vertex / tone_curve_fragment in default Metal library")
        }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertexFn
        descriptor.fragmentFunction = fragmentFn
        descriptor.colorAttachments[0].pixelFormat = colorPixelFormat

        do {
            self.pipelineState = try metal.device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            fatalError("Failed to build tone_curve_fragment pipeline: \(error)")
        }
    }

    func encode(
        commandBuffer: MTLCommandBuffer,
        input: MTLTexture,
        curves: CurveSet,
        output: MTLTexture
    ) {
        let lut = makeLUTTexture(for: curves)

        let descriptor = MTLRenderPassDescriptor()
        descriptor.colorAttachments[0].texture = output
        descriptor.colorAttachments[0].loadAction = .clear
        descriptor.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
        descriptor.colorAttachments[0].storeAction = .store

        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else { return }
        encoder.setRenderPipelineState(pipelineState)
        encoder.setFragmentTexture(input, index: 0)
        encoder.setFragmentTexture(lut, index: 1)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        encoder.endEncoding()
    }

    private func makeLUTTexture(for curves: CurveSet) -> MTLTexture {
        let rgba = generateLUT.generateRGBA(from: curves, size: lutSize)

        let descriptor = MTLTextureDescriptor()
        descriptor.textureType = .type1D
        descriptor.pixelFormat = .rgba32Float
        descriptor.width = lutSize
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared

        guard let texture = metal.device.makeTexture(descriptor: descriptor) else {
            fatalError("Failed to allocate LUT texture")
        }
        rgba.withUnsafeBytes { buffer in
            texture.replace(
                region: MTLRegionMake1D(0, lutSize),
                mipmapLevel: 0,
                withBytes: buffer.baseAddress!,
                bytesPerRow: lutSize * MemoryLayout<Float>.size * 4
            )
        }
        return texture
    }
}
