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
                metal: dependencies.metal,
                computeRenderer: dependencies.computeRenderer,
                fragmentRenderer: dependencies.fragmentRenderer,
                evaluator: dependencies.evaluator,
                imageRepository: dependencies.imageRepository
            )
        )
    }
}
