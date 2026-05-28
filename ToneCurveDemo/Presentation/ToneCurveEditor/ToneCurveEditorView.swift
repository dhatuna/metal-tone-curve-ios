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
                curve: viewModel.curve
            )
            .aspectRatio(viewModel.imageAspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)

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
