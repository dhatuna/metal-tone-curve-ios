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
                computeRenderer: viewModel.computeRenderer,
                fragmentRenderer: viewModel.fragmentRenderer,
                pipelineMode: viewModel.pipelineMode,
                inputTexture: viewModel.inputTexture,
                curves: viewModel.effectiveCurves,
                onFrameTime: { viewModel.recordFrameTime($0) }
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
            .overlay(alignment: .topTrailing) {
                Text(String(format: "%.2f ms", viewModel.frameTimeMs))
                    .font(.caption.monospaced())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(12)
            }
            .onLongPressGesture(
                minimumDuration: 0,
                maximumDistance: .infinity,
                perform: {},
                onPressingChanged: { isPressing in
                    viewModel.isComparingOriginal = isPressing
                }
            )

            Picker("Pipeline", selection: $viewModel.pipelineMode) {
                ForEach(PipelineMode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            Picker("Sample", selection: $viewModel.selectedSampleName) {
                ForEach(Array(viewModel.availableSamples.enumerated()), id: \.element) { idx, name in
                    Text("Sample \(idx + 1)").tag(name)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            Picker("Channel", selection: $viewModel.activeChannel) {
                Text("RGB").tag(CurveChannel.rgb)
                Text("R").tag(CurveChannel.red)
                Text("G").tag(CurveChannel.green)
                Text("B").tag(CurveChannel.blue)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            CurveCanvas(curve: viewModel.activeCurveBinding, evaluator: viewModel.evaluator)
                .frame(height: 240)
                .padding(.horizontal)

            HStack {
                Button("Reset \(channelLabel(viewModel.activeChannel))") {
                    viewModel.resetActiveChannel()
                }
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

    private func channelLabel(_ channel: CurveChannel) -> String {
        switch channel {
        case .rgb: return "RGB"
        case .red: return "R"
        case .green: return "G"
        case .blue: return "B"
        }
    }
}
