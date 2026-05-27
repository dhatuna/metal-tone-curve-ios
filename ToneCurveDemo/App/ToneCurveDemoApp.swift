//
//  ToneCurveDemoApp.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import SwiftUI

@main
struct ToneCurveDemoApp: App {
    @StateObject private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            ContentView(dependencies: dependencies)
        }
    }
}
