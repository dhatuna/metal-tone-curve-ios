//
//  MonotoneCubicInterpolator.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated struct MonotoneCubicInterpolator: EvaluateCurveUseCase {
    func evaluate(_ curve: ToneCurve, at x: Double) -> Double {
        let sorted = curve.points.sorted { $0.input < $1.input }

        guard let first = sorted.first else { return x }
        guard sorted.count > 1 else { return first.output }
        let last = sorted[sorted.count - 1]

        if x <= first.input { return first.output }
        if x >= last.input { return last.output }

        let n = sorted.count
        let xs = sorted.map(\.input)
        let ys = sorted.map(\.output)

        var deltas = [Double](repeating: 0, count: n - 1)
        for i in 0..<(n - 1) {
            deltas[i] = (ys[i + 1] - ys[i]) / (xs[i + 1] - xs[i])
        }

        var m = [Double](repeating: 0, count: n)
        m[0] = deltas[0]
        m[n - 1] = deltas[n - 2]
        for i in 1..<(n - 1) {
            m[i] = (deltas[i - 1] + deltas[i]) / 2
        }

        for i in 0..<(n - 1) {
            if deltas[i] == 0 {
                m[i] = 0
                m[i + 1] = 0
                continue
            }
            let alpha = m[i] / deltas[i]
            let beta = m[i + 1] / deltas[i]
            if alpha < 0 { m[i] = 0 }
            if beta < 0 { m[i + 1] = 0 }

            let a = m[i] / deltas[i]
            let b = m[i + 1] / deltas[i]
            let sumSq = a * a + b * b
            if sumSq > 9 {
                let tau = 3 / sumSq.squareRoot()
                m[i] = tau * a * deltas[i]
                m[i + 1] = tau * b * deltas[i]
            }
        }

        var lo = 0
        var hi = n - 1
        while lo < hi - 1 {
            let mid = (lo + hi) / 2
            if xs[mid] <= x { lo = mid } else { hi = mid }
        }
        let i = lo

        let h = xs[i + 1] - xs[i]
        let t = (x - xs[i]) / h
        let t2 = t * t
        let t3 = t2 * t

        let h00 = 2 * t3 - 3 * t2 + 1
        let h10 = t3 - 2 * t2 + t
        let h01 = -2 * t3 + 3 * t2
        let h11 = t3 - t2

        return h00 * ys[i] + h10 * h * m[i] + h01 * ys[i + 1] + h11 * h * m[i + 1]
    }
}
