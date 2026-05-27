//
//  MonotoneCubicInterpolatorTests.swift
//  ToneCurveDemoTests
//
//  Created by jk on 5/26/26.
//

import Testing
@testable import ToneCurveDemo

struct MonotoneCubicInterpolatorTests {
    private let sut = MonotoneCubicInterpolator()

    private func curve(_ pairs: [(Double, Double)]) -> ToneCurve {
        ToneCurve(
            channel: .rgb,
            points: pairs.map { ControlPoint(input: $0.0, output: $0.1) }
        )
    }

    @Test func identityCurveReturnsInput() {
        let c = curve([(0, 0), (1, 1)])
        #expect(abs(sut.evaluate(c, at: 0.25) - 0.25) < 1e-9)
        #expect(abs(sut.evaluate(c, at: 0.5) - 0.5) < 1e-9)
        #expect(abs(sut.evaluate(c, at: 0.75) - 0.75) < 1e-9)
    }

    @Test func passesThroughControlPoints() {
        let c = curve([(0, 0), (0.25, 0.1), (0.75, 0.9), (1, 1)])
        for p in c.points {
            #expect(abs(sut.evaluate(c, at: p.input) - p.output) < 1e-9)
        }
    }

    @Test func clampsBeyondEndpoints() {
        let c = curve([(0.2, 0.1), (0.8, 0.9)])
        #expect(sut.evaluate(c, at: -1) == 0.1)
        #expect(sut.evaluate(c, at: 0) == 0.1)
        #expect(sut.evaluate(c, at: 1) == 0.9)
        #expect(sut.evaluate(c, at: 2) == 0.9)
    }

    @Test func emptyCurveReturnsInput() {
        let c = curve([])
        #expect(sut.evaluate(c, at: 0.3) == 0.3)
    }

    @Test func singlePointReturnsThatOutput() {
        let c = curve([(0.4, 0.7)])
        #expect(sut.evaluate(c, at: 0.0) == 0.7)
        #expect(sut.evaluate(c, at: 0.4) == 0.7)
        #expect(sut.evaluate(c, at: 1.0) == 0.7)
    }

    @Test func handlesUnsortedInput() {
        let sortedCurve = curve([(0, 0), (0.3, 0.2), (0.7, 0.8), (1, 1)])
        let shuffled = curve([(1, 1), (0, 0), (0.7, 0.8), (0.3, 0.2)])
        for x in stride(from: 0.0, through: 1.0, by: 0.05) {
            let a = sut.evaluate(sortedCurve, at: x)
            let b = sut.evaluate(shuffled, at: x)
            #expect(abs(a - b) < 1e-12)
        }
    }

    @Test func preservesMonotonicityOnSCurve() {
        let c = curve([(0, 0), (0.25, 0.1), (0.5, 0.5), (0.75, 0.9), (1, 1)])
        var previous = -Double.infinity
        for x in stride(from: 0.0, through: 1.0, by: 0.005) {
            let y = sut.evaluate(c, at: x)
            #expect(y >= previous - 1e-12)
            previous = y
        }
    }

    @Test func flatSegmentStaysFlat() {
        let c = curve([(0, 0), (0.4, 0.5), (0.6, 0.5), (1, 1)])
        for x in stride(from: 0.4, through: 0.6, by: 0.01) {
            #expect(abs(sut.evaluate(c, at: x) - 0.5) < 1e-9)
        }
    }

    @Test func staysWithinUnitRangeForUnitInputs() {
        let c = curve([(0, 0), (0.2, 0.05), (0.5, 0.5), (0.8, 0.95), (1, 1)])
        for x in stride(from: 0.0, through: 1.0, by: 0.005) {
            let y = sut.evaluate(c, at: x)
            #expect(y >= -1e-12)
            #expect(y <= 1 + 1e-12)
        }
    }
}
