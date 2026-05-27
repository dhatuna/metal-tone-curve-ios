//
//  ContentView.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import SwiftUI

struct ContentView: View {
    let dependencies: AppDependencies

    var body: some View {
        ToneCurveEditorView(
            viewModel: ToneCurveEditorViewModel(
                renderer: dependencies.renderer,
                imageRepository: dependencies.imageRepository,
                initialCurve: .identity()
            )
        )
    }
}
