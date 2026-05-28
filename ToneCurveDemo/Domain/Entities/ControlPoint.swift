//
//  ControlPoint.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated struct ControlPoint: Equatable, Identifiable {
    let id: UUID
    var input: Double
    var output: Double
    let isEndpoint: Bool

    init(id: UUID = UUID(), input: Double, output: Double, isEndpoint: Bool = false) {
        self.id = id
        self.input = input
        self.output = output
        self.isEndpoint = isEndpoint
    }
}
