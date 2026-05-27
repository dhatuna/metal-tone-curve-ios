//
//  MetalImageView.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import SwiftUI
import MetalKit

struct MetalImageView: UIViewRepresentable {
    func makeUIView(context: Context) -> MTKView {
        // TODO: configure MTKView, attach renderer delegate
        MTKView()
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        // TODO: trigger redraw on curve change
    }
}
