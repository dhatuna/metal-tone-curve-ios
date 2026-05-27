//
//  GenerateLUTUseCase.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

protocol GenerateLUTUseCase {
    func generate(from curve: ToneCurve, size: Int) -> [Float]
}
