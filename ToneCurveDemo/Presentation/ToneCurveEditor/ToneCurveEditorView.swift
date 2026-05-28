//
//  ToneCurveEditorView.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import SwiftUI

struct ToneCurveEditorView: View {
    @StateObject var viewModel: ToneCurveEditorViewModel

    var body: some View {
        VStack(spacing: 16) {
            MetalImageView(
                metal: viewModel.metal,
                renderer: viewModel.renderer,
                inputTexture: viewModel.inputTexture,
                curve: viewModel.effectiveCurve
            )
            .aspectRatio(viewModel.imageAspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            .overlay(alignment: .topLeading) {
                if viewModel.isComparingOriginal {
                    Text("ORIGINAL")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(12)
                }
            }
            .onLongPressGesture(
                minimumDuration: 0,
                maximumDistance: .infinity,
                perform: {},
                onPressingChanged: { isPressing in
                    viewModel.isComparingOriginal = isPressing
                }
            )

            Picker("Sample", selection: $viewModel.selectedSampleName) {
                ForEach(Array(viewModel.availableSamples.enumerated()), id: \.element) { idx, name in
                    Text("Sample \(idx + 1)").tag(name)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            CurveCanvas(curve: $viewModel.curve, evaluator: viewModel.evaluator)
                .frame(height: 260)
                .padding(.horizontal)

            HStack {
                Button("Reset") { viewModel.resetCurve() }
                Spacer()
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .task {
            await viewModel.loadSelectedSample()
        }
        .onChange(of: viewModel.selectedSampleName) {
            Task { await viewModel.loadSelectedSample() }
        }
    }
}
