//
//  CurveLUTGenerator.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

struct CurveLUTGenerator: GenerateLUTUseCase {
    let evaluator: EvaluateCurveUseCase

    func generate(from curve: ToneCurve, size: Int) -> [Float] {
        guard size > 1 else { return [] }
        return (0..<size).map { i in
            let x = Double(i) / Double(size - 1)
            return Float(evaluator.evaluate(curve, at: x))
        }
    }
}
