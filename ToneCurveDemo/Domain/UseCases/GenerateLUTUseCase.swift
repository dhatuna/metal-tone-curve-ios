//
//  GenerateLUTUseCase.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated protocol GenerateLUTUseCase {
    func generateRGBA(from set: CurveSet, size: Int) -> [Float]
}
