//
//  ToneCurve.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated struct ToneCurve: Equatable {
    var channel: CurveChannel
    var points: [ControlPoint]

    static func identity(channel: CurveChannel = .rgb) -> ToneCurve {
        ToneCurve(
            channel: channel,
            points: [
                ControlPoint(input: 0, output: 0, isEndpoint: true),
                ControlPoint(input: 1, output: 1, isEndpoint: true)
            ]
        )
    }
}
