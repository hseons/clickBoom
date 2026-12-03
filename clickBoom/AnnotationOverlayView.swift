import SwiftUI

// MARK: - 画布

/// 每块屏幕一层透明画布。笔画存全局坐标，这里统一换算成「该屏左上角为原点」再画。
struct AnnotationOverlayView: View {
    @ObservedObject var controller: AnnotationController
    let screenFrame: CGRect
    let layout: AnnotationScreenLayout
    let isPrimary: Bool

    private var eraseOpacity: Double { controller.eraseOpacity }

    var body: some View {
        ZStack {
            Color.black.opacity(0.001)
                .allowsHitTesting(false)

            Canvas { context, _ in
                var faded = context
                faded.opacity = eraseOpacity
                for stroke in controller.document.strokes {
                    draw(stroke, in: &faded)
                }
                if let draft = controller.draftStroke {
                    draw(draft, in: &context)
                }
            }
            .allowsHitTesting(false)

            if isPrimary {
                VStack {
                    Spacer()
                    hintBar
                        .padding(.bottom, 26)
                }
                .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
    }

    private var hintBar: some View {
        HStack(spacing: 12) {
            Label("\(controller.tool.title) · \(Int(controller.lineWidth))pt", systemImage: controller.tool.symbolName)
            Text("P/A/R/O/T/N 切工具 · F 固定并操作 · 1/2/3 线宽 · ⌘Z 撤销 · ⌘⌫ 清空 · Esc 退出")
                .foregroundStyle(.secondary)
        }
        .font(.system(size: 11, weight: .medium, design: .rounded))
        .padding(.horizontal, 14)
        .padding(.vertical, 7)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 0.5))
    }

    private func draw(_ stroke: AnnotationStroke, in context: inout GraphicsContext) {
        let color = Color(hex: stroke.colorHex) ?? .white
        let lineWidth = CGFloat(stroke.lineWidth)
        let points = stroke.points.map {
            layout.canvasPoint(fromGlobal: $0, inGlobalFrame: screenFrame)
        }

        switch stroke.tool {
        case .pen:
            guard let first = points.first else { return }
            var path = Path()
            path.move(to: first)
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        case .arrow:
            guard points.count >= 2 else { return }
            let arrow = AnnotationGeometry.arrow(from: points[0], to: points[1])
            var path = Path()
            path.move(to: arrow.start)
            path.addLine(to: arrow.shaftEnd)
            path.move(to: arrow.tip)
            path.addLine(to: arrow.headLeft)
            path.move(to: arrow.tip)
            path.addLine(to: arrow.headRight)
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        case .rectangle:
            guard points.count >= 2 else { return }
            let rect = AnnotationGeometry.rectangle(from: points[0], to: points[1])
            context.stroke(Path(rect), with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineJoin: .round))
        case .ellipse:
            guard points.count >= 2 else { return }
            let rect = AnnotationGeometry.ellipseRect(from: points[0], to: points[1])
            context.stroke(Path(ellipseIn: rect), with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineJoin: .round))
        case .text:
            guard let anchor = points.first else { return }
            let text = Text(stroke.text ?? "")
                .font(.system(
                    size: AnnotationTextMetrics.fontSize(forLineWidth: stroke.lineWidth),
                    weight: .semibold,
                    design: .rounded
                ))
                .foregroundColor(color)
            context.draw(text, at: anchor, anchor: .topLeading)
        case .number:
            guard let anchor = points.first else { return }
            let badge = CGRect(x: anchor.x - 14, y: anchor.y - 14, width: 28, height: 28)
            context.fill(Path(ellipseIn: badge), with: .color(color))
            context.stroke(Path(ellipseIn: badge), with: .color(.white.opacity(0.9)), lineWidth: 1)
            context.draw(
                Text(stroke.text ?? "").font(.system(size: 13, weight: .bold, design: .rounded)).foregroundColor(.white),
                at: anchor
            )
        }
    }
}

// MARK: - 工具条

/// 标注模式下浮在屏幕顶部的工具条。放在独立面板里，避免抢走画布的键盘焦点。
struct AnnotationToolbarView: View {
    @ObservedObject var controller: AnnotationController
    @ObservedObject private var state = AppState.shared

    private var colors: [String] {
        AnnotationPalette.colors(currentEffectHex: state.effectColorHex)
    }

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(AnnotationTool.allCases) { tool in
                    toolButton(tool)
                }
            }

            divider

            HStack(spacing: 7) {
                ForEach(colors, id: \.self) { hex in
                    colorButton(hex)
                }
            }

            divider

            HStack(spacing: 8) {
                ForEach(AnnotationLineWidth.allCases) { width in
                    widthButton(width)
                }
            }

            divider

            iconButton("arrow.uturn.backward", help: "撤销 ⌘Z", disabled: controller.document.isEmpty) {
                controller.undo()
            }
            iconButton("trash", help: "清空 ⌘⌫", disabled: controller.document.isEmpty) {
                controller.clear()
            }
            iconButton("pin.fill", help: "固定标注并操作原 App（F）") {
                controller.pinAndPassThrough()
            }
            iconButton("xmark", help: "退出标注 Esc") {
                controller.deactivate()
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.28), radius: 14, y: 5)
        .fixedSize()
    }

    private var divider: some View {
        Rectangle()
            .fill(.white.opacity(0.14))
            .frame(width: 1, height: 18)
    }

    private func toolButton(_ tool: AnnotationTool) -> some View {
        Button {
            controller.tool = tool
        } label: {
            Image(systemName: tool.symbolName)
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 28, height: 26)
                .foregroundStyle(controller.tool == tool ? Color.black : Color.primary)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(controller.tool == tool ? Color.accentColor : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .help("\(tool.title)（\(String(tool.shortcutCharacter).uppercased())）")
    }

    private func colorButton(_ hex: String) -> some View {
        Button {
            controller.colorHex = hex
        } label: {
            Circle()
                .fill(Color(hex: hex) ?? .white)
                .frame(width: 16, height: 16)
                .overlay(
                    Circle().strokeBorder(.white.opacity(controller.colorHex == hex ? 0.95 : 0.25), lineWidth: controller.colorHex == hex ? 2 : 0.5)
                )
                .padding(2)
                .overlay(
                    Circle().strokeBorder(.white.opacity(controller.colorHex == hex ? 0.5 : 0), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .help(hex)
    }

    private func widthButton(_ width: AnnotationLineWidth) -> some View {
        Button {
            controller.lineWidth = width.rawValue
        } label: {
            ZStack {
                Circle()
                    .strokeBorder(.primary, lineWidth: 1.4)
                    .frame(width: CGFloat(4 + width.rawValue), height: CGFloat(4 + width.rawValue))
                if controller.lineWidth == width.rawValue {
                    Circle()
                        .fill(.primary.opacity(0.18))
                        .frame(width: 24, height: 24)
                }
            }
            .frame(width: 26, height: 26)
        }
        .buttonStyle(.plain)
        .help("线宽 \(width.title)（\(width.rawValue)pt）")
    }

    private func iconButton(_ symbol: String, help: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .frame(width: 26, height: 26)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.35 : 1)
        .help(help)
    }
}
