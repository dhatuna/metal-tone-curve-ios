//
//  EvaluateCurveUseCase.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

protocol EvaluateCurveUseCase {
    func evaluate(_ curve: ToneCurve, at x: Double) -> Double
}
