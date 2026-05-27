//
//  MetalDevice.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Metal

final class MetalDevice {
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let library: MTLLibrary

    init() {
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue(),
              let library = device.makeDefaultLibrary() else {
            fatalError("Metal is not supported on this device")
        }
        self.device = device
        self.commandQueue = queue
        self.library = library
    }
}
