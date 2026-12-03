import XCTest
@testable import ClickBoom

// MARK: - 纯逻辑

final class AnnotationModelTests: XCTestCase {
    func testToolMetadataAndUniqueShortcuts() {
        XCTAssertEqual(Set(AnnotationTool.allCases.map(\.shortcutCharacter)).count, AnnotationTool.allCases.count)
        XCTAssertTrue(AnnotationTool.text.isTapTool)
        XCTAssertFalse(AnnotationTool.pen.isTapTool)
        XCTAssertTrue(AnnotationTool.number.isTapTool)
        XCTAssertEqual(AnnotationTool.allCases.map(\.title), ["画笔", "箭头", "矩形", "椭圆", "文字", "编号"])
    }

    func testPaletteStartsWithEffectColorAndDeduplicates() {
        let colors = AnnotationPalette.colors(currentEffectHex: "#66e8ff")
        XCTAssertEqual(colors.first, "#66E8FF")
        XCTAssertEqual(colors.count, 7)

        // 当前色恰好是常用色时不再重复出现。
        let duplicated = AnnotationPalette.colors(currentEffectHex: "#FF453A")
        XCTAssertEqual(duplicated.first, "#FF453A")
        XCTAssertEqual(duplicated.count, 6)
        XCTAssertEqual(Set(duplicated).count, duplicated.count)
    }

    func testPaletteNormalizesInvalidHex() {
        XCTAssertEqual(AnnotationPalette.normalized("ff453a"), "#FF453A")
        XCTAssertEqual(AnnotationPalette.normalized("#00ff00"), "#00FF00")
        XCTAssertEqual(AnnotationPalette.normalized("red"), "#FFFFFF")
        XCTAssertEqual(AnnotationPalette.normalized("#12345"), "#FFFFFF")
        XCTAssertEqual(AnnotationPalette.normalized("#GGGGGG"), "#FFFFFF")
    }

    func testTextMetricsGrowWithLineWidth() {
        let thin = AnnotationTextMetrics.fontSize(forLineWidth: 2)
        let thick = AnnotationTextMetrics.fontSize(forLineWidth: 7)
        XCTAssertLessThan(thin, thick)
        XCTAssertGreaterThan(AnnotationTextMetrics.estimatedWidth(text: "AB", lineWidth: 4), 0)
        XCTAssertGreaterThan(
            AnnotationTextMetrics.estimatedHeight(text: "A\nB", lineWidth: 4),
            AnnotationTextMetrics.estimatedHeight(text: "A", lineWidth: 4)
        )
    }

    // MARK: 采样

    func testSamplerRejectsTooCloseOrTooFastPoints() {
        var sampler = AnnotationSampler()
        let t0 = 100.0
        XCTAssertTrue(sampler.append(CGPoint(x: 0, y: 0), at: t0))
        // 距离太近
        XCTAssertFalse(sampler.append(CGPoint(x: 1, y: 0), at: t0 + 1))
        // 距离够了但时间太密（1/120 秒）
        XCTAssertFalse(sampler.append(CGPoint(x: 5, y: 0), at: t0 + 0.001))
        // 时间和距离都满足
        XCTAssertTrue(sampler.append(CGPoint(x: 5, y: 0), at: t0 + 0.02))
    }

    func testSamplerForceKeepsEndPointButStillDropsDuplicates() {
        var sampler = AnnotationSampler()
        XCTAssertTrue(sampler.append(CGPoint(x: 0, y: 0), at: 0))
        XCTAssertTrue(sampler.append(CGPoint(x: 3, y: 0), at: 0, force: true))
        XCTAssertFalse(sampler.append(CGPoint(x: 3.1, y: 0), at: 0, force: true))
        sampler.reset()
        XCTAssertTrue(sampler.append(CGPoint(x: 9, y: 9), at: 0))
    }

    // MARK: 笔画

    func testStrokeValidity() {
        XCTAssertTrue(AnnotationStroke(tool: .pen, points: [.zero, CGPoint(x: 1, y: 1)], colorHex: "#FFFFFF", lineWidth: 2).isValid)
        XCTAssertFalse(AnnotationStroke(tool: .pen, points: [.zero], colorHex: "#FFFFFF", lineWidth: 2).isValid)
        XCTAssertFalse(AnnotationStroke(tool: .arrow, points: [.zero], colorHex: "#FFFFFF", lineWidth: 2).isValid)
        XCTAssertFalse(AnnotationStroke(tool: .text, points: [.zero], colorHex: "#FFFFFF", lineWidth: 2, text: "   ").isValid)
        XCTAssertTrue(AnnotationStroke(tool: .text, points: [.zero], colorHex: "#FFFFFF", lineWidth: 2, text: "看这里").isValid)
        XCTAssertTrue(AnnotationStroke(tool: .number, points: [.zero], colorHex: "#FFFFFF", lineWidth: 2, text: "1").isValid)
        XCTAssertFalse(AnnotationStroke(tool: .number, points: [.zero], colorHex: "#FFFFFF", lineWidth: 2, text: "0").isValid)
    }

    func testPenHitTest() {
        let stroke = AnnotationStroke(
            tool: .pen,
            points: [CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 0), CGPoint(x: 100, y: 100)],
            colorHex: "#FFFFFF",
            lineWidth: 4
        )
        XCTAssertTrue(stroke.hitTest(CGPoint(x: 50, y: 2)))
        XCTAssertFalse(stroke.hitTest(CGPoint(x: 50, y: 30)))
        XCTAssertTrue(stroke.hitTest(CGPoint(x: 100, y: 60)))
    }

    func testShapeHitTests() {
        let rect = AnnotationStroke(
            tool: .rectangle,
            points: [CGPoint(x: 10, y: 10), CGPoint(x: 110, y: 60)],
            colorHex: "#FFFFFF",
            lineWidth: 4
        )
        XCTAssertTrue(rect.hitTest(CGPoint(x: 60, y: 11)), "边框附近应命中")
        XCTAssertFalse(rect.hitTest(CGPoint(x: 60, y: 35)), "矩形内部不命中")

        let ellipse = AnnotationStroke(
            tool: .ellipse,
            points: [CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 50)],
            colorHex: "#FFFFFF",
            lineWidth: 4
        )
        XCTAssertTrue(ellipse.hitTest(CGPoint(x: 50, y: 1)), "椭圆上边缘应命中")
        XCTAssertFalse(ellipse.hitTest(CGPoint(x: 50, y: 25)), "椭圆中心不命中")

        let arrow = AnnotationStroke(
            tool: .arrow,
            points: [CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 0)],
            colorHex: "#FFFFFF",
            lineWidth: 2
        )
        XCTAssertTrue(arrow.hitTest(CGPoint(x: 50, y: 1)))
        XCTAssertFalse(arrow.hitTest(CGPoint(x: 50, y: 30)))
    }

    func testTextHitTestUsesEstimatedBounds() {
        let stroke = AnnotationStroke(
            tool: .text,
            points: [CGPoint(x: 10, y: 20)],
            colorHex: "#FFFFFF",
            lineWidth: 4,
            text: "AB"
        )
        XCTAssertTrue(stroke.hitTest(CGPoint(x: 12, y: 10)))
        XCTAssertFalse(stroke.hitTest(CGPoint(x: 200, y: 200)))
    }

    func testDocumentAddsUndoesClearsAndCaps() {
        var document = AnnotationDocument()
        let pen = AnnotationStroke(tool: .pen, points: [.zero, CGPoint(x: 10, y: 10)], colorHex: "#FFFFFF", lineWidth: 2)
        document.add(pen)
        XCTAssertEqual(document.count, 1)
        XCTAssertNotNil(document.lastChange)
        XCTAssertTrue(document.hitTest(CGPoint(x: 5, y: 5)) != nil)

        XCTAssertEqual(document.undo()?.id, pen.id)
        XCTAssertTrue(document.isEmpty)
        XCTAssertNil(document.undo())

        document.add(pen)
        document.clear()
        XCTAssertTrue(document.isEmpty)

        for index in 0..<(AnnotationDocument.maximumStrokes + 5) {
            let x = CGFloat(index)
            document.add(AnnotationStroke(
                tool: .pen,
                points: [CGPoint(x: x, y: 0), CGPoint(x: x + 1, y: 1)],
                colorHex: "#FFFFFF",
                lineWidth: 2
            ))
        }
        XCTAssertEqual(document.count, AnnotationDocument.maximumStrokes)
        // 最老的几条被挤掉，最后一条还在。
        XCTAssertFalse(document.strokes.contains(where: { $0.points.first?.x == 0 }))
        XCTAssertTrue(document.strokes.contains(where: { $0.points.first?.x == CGFloat(AnnotationDocument.maximumStrokes + 4) }))
    }

    func testNumberSequenceFollowsUndoAndClear() {
        var document = AnnotationDocument()
        XCTAssertEqual(document.nextNumber, 1)
        let first = AnnotationStroke(tool: .number, points: [CGPoint(x: 30, y: 30)], colorHex: "#FF453A", lineWidth: 4, text: "1")
        document.add(first)
        XCTAssertEqual(document.nextNumber, 2)
        XCTAssertTrue(first.hitTest(CGPoint(x: 35, y: 30)))
        document.undo()
        XCTAssertEqual(document.nextNumber, 1)
        document.add(first)
        document.clear()
        XCTAssertEqual(document.nextNumber, 1)
    }

    func testDocumentRejectsOversizedStroke() {
        var document = AnnotationDocument()
        let points = (0...AnnotationDocument.maximumPointsPerStroke).map { CGPoint(x: CGFloat($0), y: 0) }
        document.add(AnnotationStroke(tool: .pen, points: points, colorHex: "#FFFFFF", lineWidth: 2))
        XCTAssertTrue(document.isEmpty)
    }

    // MARK: 自动擦除

    func testAutoEraseFadesThenExpires() {
        let erase = AnnotationAutoErase(isEnabled: true, seconds: 3)
        let start = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(erase.opacity(lastChange: start, now: start.addingTimeInterval(2.9)), 1, accuracy: 0.0001)
        XCTAssertEqual(erase.opacity(lastChange: start, now: start.addingTimeInterval(3.225)), 0.5, accuracy: 0.05)
        XCTAssertEqual(erase.opacity(lastChange: start, now: start.addingTimeInterval(3.5)), 0, accuracy: 0.0001)
        XCTAssertFalse(erase.isExpired(lastChange: start, now: start.addingTimeInterval(3.4)))
        XCTAssertTrue(erase.isExpired(lastChange: start, now: start.addingTimeInterval(3.45)))
    }

    func testAutoEraseCanBeDisabled() {
        let erase = AnnotationAutoErase(isEnabled: false, seconds: 1)
        let start = Date()
        XCTAssertEqual(erase.opacity(lastChange: start, now: start.addingTimeInterval(100)), 1)
        XCTAssertFalse(erase.isExpired(lastChange: start, now: start.addingTimeInterval(100)))
    }

    func testAutoEraseClampsSeconds() {
        XCTAssertEqual(AnnotationAutoErase(isEnabled: true, seconds: 0).seconds, 1)
        XCTAssertEqual(AnnotationAutoErase(isEnabled: true, seconds: 99).seconds, 10)
        XCTAssertEqual(AnnotationAutoErase(isEnabled: true, seconds: 6.5).seconds, 6.5)
    }
}

// MARK: - 几何

final class AnnotationGeometryTests: XCTestCase {
    func testDistanceToSegmentHandlesDegenerateAndBeyondEnds() {
        XCTAssertEqual(
            AnnotationGeometry.distance(from: CGPoint(x: 0, y: 5), toSegment: CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0)),
            5,
            accuracy: 0.0001
        )
        XCTAssertEqual(
            AnnotationGeometry.distance(from: CGPoint(x: -3, y: 4), toSegment: CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0)),
            5,
            accuracy: 0.0001
        )
        XCTAssertEqual(
            AnnotationGeometry.distance(from: CGPoint(x: 4, y: 3), toSegment: CGPoint(x: 0, y: 0), .zero),
            5,
            accuracy: 0.0001
        )
    }

    func testRectangleNormalizesAnyDiagonal() {
        let rect = AnnotationGeometry.rectangle(from: CGPoint(x: 100, y: 80), to: CGPoint(x: 10, y: 20))
        XCTAssertEqual(rect, CGRect(x: 10, y: 20, width: 90, height: 60))
    }

    func testArrowHeadHasFixedAngleAndAdaptiveLength() {
        let arrow = AnnotationGeometry.arrow(from: .zero, to: CGPoint(x: 100, y: 0))
        XCTAssertEqual(arrow.length, 100, accuracy: 0.0001)
        XCTAssertEqual(hypot(arrow.tip.x - arrow.headLeft.x, arrow.tip.y - arrow.headLeft.y), 26, accuracy: 0.0001)
        let tipToLeft = atan2(arrow.headLeft.y - arrow.tip.y, arrow.headLeft.x - arrow.tip.x)
        let tipToStart = atan2(arrow.start.y - arrow.tip.y, arrow.start.x - arrow.tip.x)
        XCTAssertEqual(abs(tipToLeft - tipToStart) * 180 / .pi, AnnotationGeometry.arrowHeadAngleDegrees, accuracy: 0.01)

        // 很短的箭头不会用 26pt 的固定头，按 28% 收缩。
        let short = AnnotationGeometry.arrow(from: .zero, to: CGPoint(x: 20, y: 0))
        XCTAssertEqual(hypot(short.tip.x - short.headLeft.x, short.tip.y - short.headLeft.y), 9, accuracy: 0.0001)
        XCTAssertTrue(AnnotationGeometry.arrow(from: .zero, to: .zero).isEmpty)
    }

    func testShiftSnapsArrowToFifteenDegreesKeepingLength() {
        let start = CGPoint(x: 10, y: 20)
        let end = CGPoint(x: 110, y: 37.6) // 约 10°
        let snapped = AnnotationGeometry.constrainedEnd(from: start, to: end, snap: true)
        let angle = atan2(snapped.y - start.y, snapped.x - start.x) * 180 / .pi
        XCTAssertEqual(angle, 15, accuracy: 0.0001)
        XCTAssertEqual(
            hypot(snapped.x - start.x, snapped.y - start.y),
            hypot(end.x - start.x, end.y - start.y),
            accuracy: 0.0001
        )
        XCTAssertEqual(AnnotationGeometry.constrainedEnd(from: start, to: end, snap: false), end)
    }

    func testShiftMakesRectangleSquare() {
        let start = CGPoint(x: 10, y: 10)
        XCTAssertEqual(
            AnnotationGeometry.constrainedBoxEnd(from: start, to: CGPoint(x: 110, y: 60), snap: true),
            CGPoint(x: 110, y: 110)
        )
        XCTAssertEqual(
            AnnotationGeometry.constrainedBoxEnd(from: start, to: CGPoint(x: -40, y: 30), snap: true),
            CGPoint(x: -40, y: 60)
        )
        XCTAssertEqual(
            AnnotationGeometry.constrainedBoxEnd(from: start, to: CGPoint(x: 15, y: 15), snap: false),
            CGPoint(x: 15, y: 15)
        )
    }

    func testEllipseOutlineHit() {
        let rect = CGRect(x: 0, y: 0, width: 100, height: 50)
        XCTAssertTrue(AnnotationGeometry.isPoint(CGPoint(x: 50, y: 0), nearEllipseIn: rect, tolerance: 4))
        XCTAssertFalse(AnnotationGeometry.isPoint(CGPoint(x: 50, y: 25), nearEllipseIn: rect, tolerance: 4))
        XCTAssertFalse(AnnotationGeometry.isPoint(CGPoint(x: 200, y: 0), nearEllipseIn: rect, tolerance: 4))
    }

    // MARK: 多屏 / 竖屏

    func testScreenLayoutHandlesNegativeOriginAndPortraitScreen() {
        // 主屏 1440×900 在右，副屏是 1080×1920 的竖屏，位于主屏左侧（x 为负）。
        let main = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let portrait = CGRect(x: -1080, y: 0, width: 1080, height: 1920)
        let union = main.union(portrait)
        XCTAssertEqual(union, CGRect(x: -1080, y: 0, width: 2520, height: 1920))
        let layout = AnnotationScreenLayout(unionFrame: union)

        XCTAssertEqual(layout.canvasFrame(forGlobalFrame: portrait), CGRect(x: 0, y: 0, width: 1080, height: 1920))
        XCTAssertEqual(layout.canvasFrame(forGlobalFrame: main), CGRect(x: 1080, y: 1020, width: 1440, height: 900))

        // 本地画布 ↔ 全局坐标往返。
        let global = CGPoint(x: 100, y: 200)
        let local = layout.canvasPoint(fromGlobal: global, inGlobalFrame: main)
        XCTAssertEqual(local, CGPoint(x: 100, y: 700))
        XCTAssertEqual(layout.globalPoint(fromCanvas: local, inGlobalFrame: main), global)

        // 竖屏顶部落点：y 接近 1920，换算后本地 y 接近 0。
        let top = CGPoint(x: -500, y: 1900)
        let topLocal = layout.canvasPoint(fromGlobal: top, inGlobalFrame: portrait)
        XCTAssertEqual(topLocal, CGPoint(x: 580, y: 20))

        XCTAssertEqual(layout.screenIndex(containingGlobal: CGPoint(x: -500, y: 1000), in: [main, portrait]), 1)
        XCTAssertEqual(layout.screenIndex(containingGlobal: CGPoint(x: 500, y: 500), in: [main, portrait]), 0)
        XCTAssertNil(layout.screenIndex(containingGlobal: CGPoint(x: 3000, y: 3000), in: [main, portrait]))
    }

    func testScreenIndexHandlesExactEdge() {
        let left = CGRect(x: -100, y: 0, width: 100, height: 100)
        let right = CGRect(x: 0, y: 0, width: 100, height: 100)
        let layout = AnnotationScreenLayout(unionFrame: left.union(right))
        // 边界点归先匹配的屏幕，保证不会出现「哪块都不属于」的空白。
        XCTAssertEqual(layout.screenIndex(containingGlobal: CGPoint(x: 0, y: 50), in: [right, left]), 0)
    }
}

// MARK: - 快捷键与状态

@MainActor
final class AnnotationIntegrationTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "clickBoom.annotation.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    private func makeState() -> AppState {
        AppState(defaults: defaults)
    }

    func testAnnotationHotKeySlotAndDefault() {
        XCTAssertEqual(HotKeySlot.annotation.rawValue, 3)
        XCTAssertEqual(HotKeySlot.annotation.title, "屏幕标注")
        XCTAssertEqual(HotKeySpec.annotationDefault.label, "⌃⌥D")
        XCTAssertTrue(HotKeySpec.annotationDefault.isValid)
        // 三个槽位 id 不能复用。
        XCTAssertEqual(Set(HotKeySlot.allCases.map(\.rawValue)).count, HotKeySlot.allCases.count)
    }

    func testAnnotationSettingsPersistButActiveFlagDoesNot() {
        let state = makeState()
        XCTAssertTrue(state.annotationHotkeyEnabled)
        XCTAssertEqual(state.annotationHotKeySpec, .annotationDefault)
        XCTAssertTrue(state.annotationAutoEraseEnabled)
        XCTAssertEqual(state.annotationAutoEraseSeconds, 3)
        XCTAssertFalse(state.isAnnotating)

        state.annotationAutoEraseEnabled = false
        state.annotationAutoEraseSeconds = 7
        state.setAnnotating(true)
        XCTAssertTrue(state.isAnnotating)

        let reloaded = makeState()
        XCTAssertFalse(reloaded.annotationAutoEraseEnabled)
        XCTAssertEqual(reloaded.annotationAutoEraseSeconds, 7)
        XCTAssertFalse(reloaded.isAnnotating, "标注状态不写入 UserDefaults")
    }

    func testBackupRoundTripsAnnotationFields() {
        let source = makeState()
        let custom = HotKeySpec(keyCode: 2, modifiers: 0x1000 | 0x0200) // ⌃⇧D 附近的合法组合
        source.annotationHotKeySpec = custom
        source.annotationHotkeyEnabled = false
        source.annotationAutoEraseEnabled = false
        source.annotationAutoEraseSeconds = 9

        let backup = source.settingsBackup()
        XCTAssertEqual(backup.annotationHotKeySpec, custom.storageValue)
        XCTAssertEqual(backup.annotationAutoEraseSeconds, 9)
        XCTAssertEqual(backup.schemaVersion, SettingsBackupLogic.schemaVersion)

        let target = makeState()
        target.applySettingsBackup(backup)
        XCTAssertEqual(target.annotationHotKeySpec, custom)
        XCTAssertFalse(target.annotationHotkeyEnabled)
        XCTAssertFalse(target.annotationAutoEraseEnabled)
        XCTAssertEqual(target.annotationAutoEraseSeconds, 9)
    }

    func testPresentationSettingsBackupKeepsHUDPlacementAndMagnifier() {
        let source = makeState()
        source.keystrokeHUDPlacementRaw = KeystrokeHUDPlacement.nearPointer.rawValue
        source.magnifierZoom = 6
        source.magnifierHotkeyEnabled = false
        let backup = source.settingsBackup()
        XCTAssertEqual(backup.keystrokeHUDPlacement, KeystrokeHUDPlacement.nearPointer.rawValue)
        XCTAssertEqual(backup.magnifierZoom, 6)

        let target = makeState()
        target.keystrokeHUDPlacementRaw = KeystrokeHUDPlacement.bottomCenter.rawValue
        target.magnifierZoom = 2
        target.applySettingsBackup(backup)
        XCTAssertEqual(target.keystrokeHUDPlacement, .nearPointer)
        XCTAssertEqual(target.magnifierZoom, 6)
        XCTAssertFalse(target.magnifierHotkeyEnabled)
    }

    func testOldBackupWithoutAnnotationFieldsKeepsCurrentDefaults() throws {
        let json = """
        {
          "schemaVersion": 2,
          "hotKeySpec": "11:4352",
          "hotKeyEnabled": true,
          "autoSilenceInFullScreen": true,
          "excludedApps": []
        }
        """.data(using: .utf8)!
        let backup = try SettingsBackupLogic.decode(json)
        let state = makeState()
        state.annotationAutoEraseSeconds = 6
        state.applySettingsBackup(backup)
        XCTAssertEqual(state.annotationHotKeySpec, .annotationDefault)
        XCTAssertTrue(state.annotationAutoEraseEnabled)
        XCTAssertEqual(state.annotationAutoEraseSeconds, 6, "旧备份没有该字段时保持当前值")
    }

    func testRuntimeStatusAnnotatingOutranksPresentationButNotPause() {
        XCTAssertEqual(
            RuntimeStatus.resolve(
                isEnabled: true,
                isPaused: false,
                isAnnotating: true,
                isPresentationMode: true,
                excludedApp: nil,
                autoSilenceInFullScreen: true,
                isFullScreen: true,
                appName: "Xcode"
            ),
            .annotating
        )
        XCTAssertEqual(
            RuntimeStatus.resolve(
                isEnabled: true,
                isPaused: true,
                isAnnotating: true,
                excludedApp: nil,
                autoSilenceInFullScreen: true,
                isFullScreen: false,
                appName: "Xcode"
            ),
            .paused
        )
        XCTAssertEqual(
            RuntimeStatus.resolve(
                isEnabled: false,
                isPaused: false,
                isAnnotating: true,
                excludedApp: nil,
                autoSilenceInFullScreen: true,
                isFullScreen: false,
                appName: "Xcode"
            ),
            .disabled
        )
        XCTAssertFalse(RuntimeStatus.annotating.isRunning, "标注期间必须停掉点击特效")
    }
}
