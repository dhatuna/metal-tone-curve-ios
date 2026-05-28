//
//  PipelineMode.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import Foundation

nonisolated enum PipelineMode: String, CaseIterable, Identifiable {
    case compute
    case fragment

    var id: Self { self }

    var displayName: String {
        switch self {
        case .compute: return "Compute"
        case .fragment: return "Fragment"
        }
    }
}
