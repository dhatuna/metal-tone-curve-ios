//
//  CurveSet.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated struct CurveSet: Equatable {
    var master: ToneCurve
    var red: ToneCurve
    var green: ToneCurve
    var blue: ToneCurve

    static var identity: CurveSet {
        CurveSet(
            master: .identity(channel: .rgb),
            red: .identity(channel: .red),
            green: .identity(channel: .green),
            blue: .identity(channel: .blue)
        )
    }

    subscript(channel: CurveChannel) -> ToneCurve {
        get {
            switch channel {
            case .rgb: return master
            case .red: return red
            case .green: return green
            case .blue: return blue
            }
        }
        set {
            switch channel {
            case .rgb: master = newValue
            case .red: red = newValue
            case .green: green = newValue
            case .blue: blue = newValue
            }
        }
    }
}
