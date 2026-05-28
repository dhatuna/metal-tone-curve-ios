//
//  CurveLUTGenerator.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated struct CurveLUTGenerator: GenerateLUTUseCase {
    let evaluator: EvaluateCurveUseCase

    func generateRGBA(from set: CurveSet, size: Int) -> [Float] {
        guard size > 1 else { return [] }
        var rgba = [Float](repeating: 0, count: size * 4)
        for i in 0..<size {
            let x = Double(i) / Double(size - 1)
            let m = evaluator.evaluate(set.master, at: x)
            rgba[i * 4 + 0] = Float(evaluator.evaluate(set.red, at: m))
            rgba[i * 4 + 1] = Float(evaluator.evaluate(set.green, at: m))
            rgba[i * 4 + 2] = Float(evaluator.evaluate(set.blue, at: m))
            rgba[i * 4 + 3] = 1
        }
        return rgba
    }
}
