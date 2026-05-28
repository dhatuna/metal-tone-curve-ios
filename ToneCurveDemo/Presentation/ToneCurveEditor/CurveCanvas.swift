//
//  CurveCanvas.swift
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

import SwiftUI

struct CurveCanvas: View {
    @Binding var curve: ToneCurve
    let evaluator: EvaluateCurveUseCase

    @State private var dragStart: [UUID: ControlPoint] = [:]

    private let coordinateSpace = "curveCanvas"
    private let handleSize: CGFloat = 22

    private var tint: Color {
        switch curve.channel {
        case .rgb: return .primary
        case .red: return .red
        case .green: return .green
        case .blue: return .blue
        }
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                background(side: side)
                    .contentShape(Rectangle())
                    .onTapGesture(coordinateSpace: .named(coordinateSpace)) { location in
                        addPoint(at: location, side: side)
                    }
                referenceDiagonal(side: side)
                curvePath(side: side)
                handles(side: side)
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .coordinateSpace(name: coordinateSpace)
        }
    }

    private func background(side: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.03)
            Path { path in
                for i in 1..<4 {
                    let v = CGFloat(i) / 4 * side
                    path.move(to: CGPoint(x: v, y: 0))
                    path.addLine(to: CGPoint(x: v, y: side))
                    path.move(to: CGPoint(x: 0, y: v))
                    path.addLine(to: CGPoint(x: side, y: v))
                }
            }
            .stroke(Color.gray.opacity(0.25), lineWidth: 0.5)
        }
        .frame(width: side, height: side)
    }

    private func referenceDiagonal(side: CGFloat) -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: side))
            path.addLine(to: CGPoint(x: side, y: 0))
        }
        .stroke(Color.gray.opacity(0.4), style: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))
    }

    private func curvePath(side: CGFloat) -> some View {
        Path { path in
            let steps = 128
            for i in 0...steps {
                let x = Double(i) / Double(steps)
                let y = evaluator.evaluate(curve, at: x)
                let p = pointInCanvas(input: x, output: y, side: side)
                if i == 0 {
                    path.move(to: p)
                } else {
                    path.addLine(to: p)
                }
            }
        }
        .stroke(tint, lineWidth: 2)
    }

    private func handles(side: CGFloat) -> some View {
        ForEach(curve.points) { point in
            Circle()
                .strokeBorder(tint, lineWidth: 2)
                .background(Circle().fill(Color.white))
                .frame(width: handleSize, height: handleSize)
                .position(pointInCanvas(input: point.input, output: point.output, side: side))
                .gesture(dragGesture(for: point.id, side: side))
                .onTapGesture(count: 2) {
                    deletePoint(id: point.id)
                }
        }
    }

    private func addPoint(at location: CGPoint, side: CGFloat) {
        let input = max(0, min(1, Double(location.x / side)))
        let output = max(0, min(1, 1 - Double(location.y / side)))
        curve.points.append(ControlPoint(input: input, output: output))
    }

    private func deletePoint(id: UUID) {
        guard let idx = curve.points.firstIndex(where: { $0.id == id }) else { return }
        if curve.points[idx].isEndpoint { return }
        curve.points.remove(at: idx)
    }

    private func dragGesture(for id: UUID, side: CGFloat) -> some Gesture {
        DragGesture(coordinateSpace: .named(coordinateSpace))
            .onChanged { value in
                guard let idx = curve.points.firstIndex(where: { $0.id == id }) else { return }
                let start = dragStart[id] ?? curve.points[idx]
                if dragStart[id] == nil { dragStart[id] = start }

                let dx = Double(value.translation.width / side)
                let dy = Double(value.translation.height / side)

                if !start.isEndpoint {
                    curve.points[idx].input = max(0, min(1, start.input + dx))
                }
                curve.points[idx].output = max(0, min(1, start.output - dy))
            }
            .onEnded { _ in
                dragStart[id] = nil
            }
    }

    private func pointInCanvas(input: Double, output: Double, side: CGFloat) -> CGPoint {
        CGPoint(x: CGFloat(input) * side, y: (1 - CGFloat(output)) * side)
    }
}
