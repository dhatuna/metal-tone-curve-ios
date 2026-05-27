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
    private let pipelineState: MTLComputePipelineState
    private let lutSize = 256

    init(metal: MetalDevice, generateLUT: GenerateLUTUseCase) {
        self.metal = metal
        self.generateLUT = generateLUT

        guard let kernel = metal.library.makeFunction(name: "apply_tone_curve") else {
            fatalError("Missing apply_tone_curve kernel in default Metal library")
        }
        do {
            self.pipelineState = try metal.device.makeComputePipelineState(function: kernel)
        } catch {
            fatalError("Failed to build apply_tone_curve pipeline: \(error)")
        }
    }

    func encode(
        commandBuffer: MTLCommandBuffer,
        input: MTLTexture,
        curve: ToneCurve,
        output: MTLTexture
    ) {
        let lut = makeLUTTexture(for: curve)

        guard let encoder = commandBuffer.makeComputeCommandEncoder() else { return }
        encoder.setComputePipelineState(pipelineState)
        encoder.setTexture(input, index: 0)
        encoder.setTexture(output, index: 1)
        encoder.setTexture(lut, index: 2)

        let w = pipelineState.threadExecutionWidth
        let h = max(pipelineState.maxTotalThreadsPerThreadgroup / w, 1)
        let threadsPerGroup = MTLSize(width: w, height: h, depth: 1)
        let groups = MTLSize(
            width: (output.width + w - 1) / w,
            height: (output.height + h - 1) / h,
            depth: 1
        )
        encoder.dispatchThreadgroups(groups, threadsPerThreadgroup: threadsPerGroup)
        encoder.endEncoding()
    }

    private func makeLUTTexture(for curve: ToneCurve) -> MTLTexture {
        let values = generateLUT.generate(from: curve, size: lutSize)
        var rgba = [Float](repeating: 0, count: lutSize * 4)
        for i in 0..<lutSize {
            let v = i < values.count ? values[i] : Float(i) / Float(max(lutSize - 1, 1))
            rgba[i * 4 + 0] = v
            rgba[i * 4 + 1] = v
            rgba[i * 4 + 2] = v
            rgba[i * 4 + 3] = 1
        }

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
