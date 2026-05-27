//
//  ControlPoint.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

struct ControlPoint: Equatable, Identifiable {
    let id: UUID
    var input: Double
    var output: Double

    init(id: UUID = UUID(), input: Double, output: Double) {
        self.id = id
        self.input = input
        self.output = output
    }
}
