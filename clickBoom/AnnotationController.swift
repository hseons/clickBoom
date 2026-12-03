import AppKit
import Carbon
import Combine
import os
import SwiftUI

private let annotationLog = Logger(subsystem: "mumu.AIGG.clickBoom", category: "annotation")

// MARK: - 窗口

/// 标注窗口必须能成为 key window，才能接住键盘（Esc / ⌘Z / 工具快捷键）。
/// 其余行为沿用覆盖层：所有 Space 可见、全屏 App 之上、不参与窗口循环。
final class AnnotationWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

/// 画布宿主视图只做一件事：整块区域用十字光标，方便对准要圈的位置。
final class AnnotationHostingView<Content: View>: NSHostingView<Content> {
    required init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .crosshair)
    }
}

/// 工具条面板不抢 key，画布上的键盘操作不会被打断。
final class AnnotationToolbarWindow: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

// MARK: - 控制器

/// 标注模式的状态机：进入 / 退出、工具切换、笔画提交、撤销清空、自动擦除和文字输入。
/// 所有绘制状态集中在这里，SwiftUI 画布只负责把 `document` 和 `draftStroke` 画出来。
@MainActor
final class AnnotationController: NSObject, ObservableObject {
    static let shared = AnnotationController()

    @Published private(set) var isActive = false
    @Published private(set) var isPinned = false
    @Published var tool: AnnotationTool = .pen
    @Published var colorHex: String = "#FF453A"
    @Published var lineWidth: Double = AnnotationLineWidth.medium.rawValue
    @Published var autoErase = AnnotationAutoErase()
    @Published private(set) var document = AnnotationDocument()
    @Published private(set) var draftStroke: AnnotationStroke?
    @Published private(set) var eraseOpacity: Double = 1

    private var windows: [AnnotationWindow] = []
    private var toolbarWindow: AnnotationToolbarWindow?
    private var screenFrames: [CGRect] = []
    private var layout = AnnotationScreenLayout(unionFrame: .zero)

    private var monitor: Any?
    private var resignObserver: NSObjectProtocol?
    private var eraseTimer: Timer?
    private var sampler = AnnotationSampler()
    private var strokeStart: CGPoint?
    private var lastFlags: NSEvent.ModifierFlags = []
    private var previousApp: NSRunningApplication?
    private var eraseResetAt: Date?

    private var textField: NSTextField?
    private var textAnchor: CGPoint?
    private var isCommittingText = false

    private override init() {
        super.init()
    }

    // MARK: 进入 / 退出

    func toggle() {
        if isPinned {
            resumeDrawing()
        } else {
            isActive ? deactivate() : activate()
        }
    }

    func activate() {
        guard !isActive else { return }
        let screens = NSScreen.screens
        guard let firstScreen = screens.first else { return }

        previousApp = NSWorkspace.shared.frontmostApplication
        screenFrames = screens.map(\.frame)
        let union = screenFrames.dropFirst().reduce(firstScreen.frame) { $0.union($1) }
        layout = AnnotationScreenLayout(unionFrame: union)

        document.clear()
        draftStroke = nil
        eraseOpacity = 1
        eraseResetAt = nil
        isPinned = false
        let appState = AppState.shared
        colorHex = AnnotationPalette.normalized(appState.effectColorHex)
        autoErase = AnnotationAutoErase(
            isEnabled: appState.annotationAutoEraseEnabled,
            seconds: appState.annotationAutoEraseSeconds
        )
        isActive = true

        NSApp.activate(ignoringOtherApps: true)
        AppState.shared.setAnnotating(true)
        buildWindows(for: screens)
        // 工具条跟随指针所在屏幕；多屏时不必把鼠标移回主屏才能点工具。
        let pointerScreen = screens.first(where: { $0.frame.contains(NSEvent.mouseLocation) }) ?? firstScreen
        buildToolbar(on: pointerScreen)
        installMonitor()
        observeResignation()
        startEraseTimer()
        NSCursor.crosshair.push()
        annotationLog.notice("annotation activate screens=\(screens.count, privacy: .public) union=\(NSStringFromRect(union), privacy: .public)")
    }

    func deactivate() {
        guard isActive else { return }
        let wasPinned = isPinned
        cancelTextEditing()
        removeMonitor()
        removeResignObserver()
        eraseTimer?.invalidate()
        eraseTimer = nil
        toolbarWindow?.orderOut(nil)
        toolbarWindow?.close()
        toolbarWindow = nil
        for window in windows {
            window.orderOut(nil)
            window.close()
        }
        windows.removeAll()
        screenFrames.removeAll()
        draftStroke = nil
        strokeStart = nil
        document.clear()
        eraseOpacity = 1
        eraseResetAt = nil
        isPinned = false
        isActive = false
        if !wasPinned { NSCursor.pop() }
        AppState.shared.setAnnotating(false)
        annotationLog.notice("annotation deactivate")
        if !wasPinned { previousApp?.activate(options: []) }
        previousApp = nil
    }

    /// 保留标记，画布让鼠标事件穿过，随后把焦点交还原 App。
    func pinAndPassThrough() {
        guard isActive, !isPinned else { return }
        commitText()
        draftStroke = nil
        strokeStart = nil
        isPinned = true
        for window in windows { window.ignoresMouseEvents = true }
        toolbarWindow?.orderOut(nil)
        NSCursor.pop()
        AppState.shared.setAnnotating(false)
        previousApp?.activate(options: [])
    }

    func resumeDrawing() {
        guard isActive, isPinned else { return }
        if let frontmost = NSWorkspace.shared.frontmostApplication,
           frontmost.bundleIdentifier != Bundle.main.bundleIdentifier {
            previousApp = frontmost
        }
        isPinned = false
        eraseResetAt = Date()
        AppState.shared.setAnnotating(true)
        NSApp.activate(ignoringOtherApps: true)
        for window in windows { window.ignoresMouseEvents = false }
        windows.first?.makeKey()
        toolbarWindow?.orderFrontRegardless()
        NSCursor.crosshair.push()
    }

    // MARK: 画布动作

    func undo() {
        guard textField == nil else { return }
        document.undo()
        eraseOpacity = 1
    }

    func clear() {
        guard textField == nil else { return }
        document.clear()
        draftStroke = nil
        eraseOpacity = 1
    }

    func setAutoErase(enabled: Bool, seconds: Double) {
        autoErase = AnnotationAutoErase(isEnabled: enabled, seconds: seconds)
    }

    func screensChanged() {
        guard isActive else { return }
        let screens = NSScreen.screens
        guard let first = screens.first else { deactivate(); return }
        let frames = screens.map(\.frame)
        guard frames != screenFrames else { return }
        cancelTextEditing()
        removeResignObserver()
        toolbarWindow?.close()
        toolbarWindow = nil
        for window in windows { window.close() }
        windows.removeAll()
        screenFrames = frames
        layout = AnnotationScreenLayout(unionFrame: frames.dropFirst().reduce(first.frame) { $0.union($1) })
        buildWindows(for: screens, makeKey: !isPinned)
        let pointerScreen = screens.first(where: { $0.frame.contains(NSEvent.mouseLocation) }) ?? first
        buildToolbar(on: pointerScreen)
        if isPinned {
            for window in windows { window.ignoresMouseEvents = true }
            toolbarWindow?.orderOut(nil)
        }
        observeResignation()
    }

    // MARK: 窗口搭建

    private func buildWindows(for screens: [NSScreen], makeKey: Bool = true) {
        windows = screens.enumerated().map { index, screen in
            let window = AnnotationWindow(
                contentRect: screen.frame,
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            window.isReleasedWhenClosed = false
            window.setFrame(screen.frame, display: false)
            window.level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + 1)
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
            window.backgroundColor = .clear
            window.isOpaque = false
            window.hasShadow = false
            window.ignoresMouseEvents = false
            window.acceptsMouseMovedEvents = true
            window.animationBehavior = .none
            window.contentView = AnnotationHostingView(
                rootView: AnnotationOverlayView(
                    controller: self,
                    screenFrame: screen.frame,
                    layout: layout,
                    isPrimary: index == 0
                )
            )
            window.orderFrontRegardless()
            return window
        }
        if makeKey { windows.first?.makeKey() }
    }

    private func buildToolbar(on screen: NSScreen) {
        let host = NSHostingView(rootView: AnnotationToolbarView(controller: self))
        host.layoutSubtreeIfNeeded()
        let fitting = host.fittingSize
        let size = (fitting.width > 40 && fitting.height > 20)
            ? fitting
            : NSSize(width: 640, height: 50)

        let panel = AnnotationToolbarWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + 2)
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.animationBehavior = .none
        panel.contentView = host
        panel.setContentSize(size)

        let origin = CGPoint(
            x: screen.frame.midX - size.width / 2,
            y: screen.frame.maxY - size.height - 14
        )
        panel.setFrameOrigin(origin)
        panel.orderFrontRegardless()
        toolbarWindow = panel
    }

    // MARK: 事件

    private func installMonitor() {
        monitor = NSEvent.addLocalMonitorForEvents(
            matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp, .mouseMoved, .keyDown, .flagsChanged]
        ) { [weak self] event in
            guard let self else { return event }
            return self.handle(event)
        }
    }

    private func removeMonitor() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }

    private func observeResignation() {
        resignObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, self.isActive, !self.isPinned else { return }
                self.deactivate()
            }
        }
    }

    private func removeResignObserver() {
        if let resignObserver {
            NotificationCenter.default.removeObserver(resignObserver)
        }
        resignObserver = nil
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        guard isActive else { return event }
        if let toolbarWindow, event.window === toolbarWindow {
            if textField != nil, event.type == .leftMouseDown {
                commitText()
            }
            return event
        }

        switch event.type {
        case .leftMouseDown:
            guard let point = globalPoint(for: event) else { return event }
            if textField != nil {
                commitText()
                return nil
            }
            beginStroke(at: point, in: event.window)
            return nil
        case .leftMouseDragged:
            guard let point = globalPoint(for: event) else { return event }
            updateStroke(to: point, flags: event.modifierFlags)
            return nil
        case .leftMouseUp:
            guard let point = globalPoint(for: event) else { return event }
            finishStroke(at: point, flags: event.modifierFlags)
            return nil
        case .keyDown:
            return handleKey(event)
        case .flagsChanged:
            lastFlags = event.modifierFlags
            if draftStroke != nil, let point = globalPoint(for: event) {
                updateStroke(to: point, flags: event.modifierFlags)
            }
            return event
        default:
            return event
        }
    }

    private func globalPoint(for event: NSEvent) -> CGPoint? {
        guard let window = event.window, windows.contains(where: { $0 === window }) else { return nil }
        return window.convertPoint(toScreen: event.locationInWindow)
    }

    private func handleKey(_ event: NSEvent) -> NSEvent? {
        if textField != nil {
            if event.keyCode == 53 {
                cancelTextEditing()
                return nil
            }
            if event.keyCode == 36 || event.keyCode == 76 {
                // 用英文键盘时，系统内联补全也会产生 marked text，回车应直接提交；
                // 真正的中文输入法组合中，回车属于选词，交给 field editor。
                let editor = event.window?.firstResponder as? NSTextView
                if editor?.hasMarkedText() == true, Self.isInputMethodActive {
                    return event
                }
                commitText()
                return nil
            }
            return event
        }

        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if flags.contains(.command) {
            let characters = event.charactersIgnoringModifiers?.lowercased()
            if characters == "z" {
                undo()
                return nil
            }
            if event.keyCode == 51 {
                clear()
                return nil
            }
            return event
        }

        if event.keyCode == 53 {
            deactivate()
            return nil
        }

        if event.charactersIgnoringModifiers?.lowercased() == "f" {
            pinAndPassThrough()
            return nil
        }

        guard let character = event.charactersIgnoringModifiers?.lowercased().first else { return event }
        if let matched = AnnotationTool.allCases.first(where: { $0.shortcutCharacter == character }) {
            tool = matched
            return nil
        }
        switch character {
        case "1": lineWidth = AnnotationLineWidth.thin.rawValue
        case "2": lineWidth = AnnotationLineWidth.medium.rawValue
        case "3": lineWidth = AnnotationLineWidth.thick.rawValue
        default: return event
        }
        return nil
    }

    // MARK: 笔画

    private func beginStroke(at point: CGPoint, in window: NSWindow?) {
        window?.makeKey()
        guard tool != .text else {
            beginTextEditing(at: point)
            return
        }
        if tool == .number {
            document.add(AnnotationStroke(
                tool: .number,
                points: [point],
                colorHex: colorHex,
                lineWidth: lineWidth,
                text: String(document.nextNumber)
            ))
            eraseOpacity = 1
            return
        }
        strokeStart = point
        sampler.reset()
        var stroke = AnnotationStroke(
            tool: tool,
            points: [point],
            colorHex: colorHex,
            lineWidth: lineWidth
        )
        if tool == .pen {
            sampler.append(point, at: ProcessInfo.processInfo.systemUptime, force: true)
        } else {
            stroke.points.append(point)
        }
        draftStroke = stroke
        eraseOpacity = 1
    }

    private func updateStroke(to point: CGPoint, flags: NSEvent.ModifierFlags) {
        guard var draft = draftStroke, let start = strokeStart else { return }
        let snapping = flags.contains(.shift)
        switch draft.tool {
        case .pen:
            guard draft.points.count < AnnotationDocument.maximumPointsPerStroke else { return }
            if sampler.append(point, at: ProcessInfo.processInfo.systemUptime) {
                draft.points.append(point)
                draft.updatedAt = Date()
                draftStroke = draft
            }
        case .arrow, .rectangle, .ellipse:
            let end: CGPoint
            switch draft.tool {
            case .arrow:
                end = AnnotationGeometry.constrainedEnd(from: start, to: point, snap: snapping)
            case .rectangle, .ellipse:
                end = AnnotationGeometry.constrainedBoxEnd(from: start, to: point, snap: snapping)
            default:
                end = point
            }
            draft.points = [start, end]
            draft.updatedAt = Date()
            draftStroke = draft
        case .text:
            break
        case .number:
            break
        }
    }

    private func finishStroke(at point: CGPoint, flags: NSEvent.ModifierFlags) {
        guard var draft = draftStroke, let start = strokeStart else { return }
        defer {
            draftStroke = nil
            strokeStart = nil
            sampler.reset()
        }

        if draft.tool == .pen {
            if draft.points.count < AnnotationDocument.maximumPointsPerStroke,
               let last = draft.points.last,
               hypot(point.x - last.x, point.y - last.y) >= 0.01 {
                draft.points.append(point)
            }
        } else {
            let end: CGPoint
            switch draft.tool {
            case .arrow:
                end = AnnotationGeometry.constrainedEnd(from: start, to: point, snap: flags.contains(.shift))
            case .rectangle, .ellipse:
                end = AnnotationGeometry.constrainedBoxEnd(from: start, to: point, snap: flags.contains(.shift))
            default:
                end = point
            }
            draft.points = [start, end]
        }

        // 误点不留下一个看不见的小点：形状至少拖动 3pt，画笔至少 2 个点。
        let distance = hypot(point.x - start.x, point.y - start.y)
        if draft.tool != .pen, distance < 3 { return }
        draft.updatedAt = Date()
        document.add(draft)
        eraseOpacity = 1
    }

    // MARK: 自动擦除

    private func startEraseTimer() {
        let timer = Timer(
            timeInterval: 0.1,
            target: self,
            selector: #selector(tickErase),
            userInfo: nil,
            repeats: true
        )
        RunLoop.main.add(timer, forMode: .common)
        eraseTimer = timer
    }

    @objc private func tickErase() {
        guard isActive, !isPinned else { return }
        guard let change = document.lastChange else {
            eraseOpacity = 1
            return
        }
        let lastChange = max(change, eraseResetAt ?? change)
        let now = Date()
        eraseOpacity = autoErase.opacity(lastChange: lastChange, now: now)
        if autoErase.isExpired(lastChange: lastChange, now: now) {
            document.clear()
            draftStroke = nil
            eraseOpacity = 1
        }
    }

    // MARK: 文字

    private func beginTextEditing(at point: CGPoint) {
        guard let index = layout.screenIndex(containingGlobal: point, in: screenFrames),
              index < windows.count else { return }
        let frame = screenFrames[index]
        let window = windows[index]
        let local = layout.canvasPoint(fromGlobal: point, inGlobalFrame: frame)
        let fontSize = AnnotationTextMetrics.fontSize(forLineWidth: lineWidth)
        let height = AnnotationTextMetrics.lineHeight(forLineWidth: lineWidth) + 8
        let width = min(CGFloat(280), frame.width - 24)
        let x = min(max(local.x - 2, 8), max(8, frame.width - width - 8))
        // local 是「屏幕左上角为原点、y 向下」的画布坐标；NSHostingView 自己也是
        // 翻转坐标系（y 向下），而普通 NSView 是左下角原点。按父视图实际方向换算。
        let superviewIsFlipped = window.contentView?.isFlipped ?? false
        let y: CGFloat
        if superviewIsFlipped {
            y = min(max(local.y - 2, 8), max(8, frame.height - height - 8))
        } else {
            y = min(
                max(frame.height - local.y - height + 4, 8),
                max(8, frame.height - height - 8)
            )
        }

        let field = NSTextField(frame: NSRect(x: x, y: y, width: width, height: height))
        field.font = .systemFont(ofSize: fontSize, weight: .semibold)
        field.textColor = nsColor(hex: colorHex)
        field.backgroundColor = NSColor.black.withAlphaComponent(0.55)
        field.drawsBackground = true
        field.isBezeled = false
        field.isBordered = false
        field.focusRingType = .none
        field.placeholderString = "输入文字，回车确认"
        field.isAutomaticTextCompletionEnabled = false
        field.cell?.usesSingleLineMode = true
        field.delegate = self
        field.target = self
        field.action = #selector(commitTextAction(_:))
        window.contentView?.addSubview(field)
        window.makeKey()
        let becameFirstResponder = window.makeFirstResponder(field)
        textField = field
        textAnchor = point
        let focused = window.firstResponder === field
        let responderName = window.firstResponder.map { String(describing: type(of: $0)) } ?? "nil"
        annotationLog.notice("annotation text begin local=\(NSStringFromPoint(local), privacy: .public) frame=\(NSStringFromRect(field.frame), privacy: .public) key=\(window.isKeyWindow, privacy: .public) accepted=\(becameFirstResponder, privacy: .public) focused=\(focused, privacy: .public) responder=\(responderName, privacy: .public)")
    }

    @objc private func commitTextAction(_ sender: NSTextField) {
        commitText()
    }

    /// 回车提交、Esc 取消。输入法组合期间 AppKit 不会把回车映射成
    /// insertNewline，所以这里只会在选词结束后触发。
    func control(_ control: NSControl, textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        switch commandSelector {
        case #selector(NSResponder.insertNewline(_:)), #selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)):
            commitText()
            return true
        case #selector(NSResponder.cancelOperation(_:)):
            cancelTextEditing()
            return true
        default:
            return false
        }
    }

    private func commitText() {
        annotationLog.notice("annotation text commit attempt field=\(self.textField != nil, privacy: .public) anchor=\(self.textAnchor != nil, privacy: .public) busy=\(self.isCommittingText, privacy: .public)")
        guard let field = textField, let anchor = textAnchor, !isCommittingText else { return }
        isCommittingText = true
        let content = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        annotationLog.notice("annotation text commit length=\(content.count, privacy: .public)")
        if !content.isEmpty {
            document.add(AnnotationStroke(
                tool: .text,
                points: [anchor],
                colorHex: colorHex,
                lineWidth: lineWidth,
                text: content
            ))
            eraseOpacity = 1
        }
        teardownTextField()
        isCommittingText = false
    }

    private func cancelTextEditing() {
        guard textField != nil else { return }
        teardownTextField()
    }

    private func teardownTextField() {
        textField?.delegate = nil
        textField?.target = nil
        if let field = textField {
            if let window = field.window, window.firstResponder is NSTextView {
                window.makeFirstResponder(nil)
            }
            field.abortEditing()
            field.removeFromSuperview()
        }
        textField = nil
        textAnchor = nil
        windows.first(where: { $0.isKeyWindow })?.makeFirstResponder(nil)
    }

    private func nsColor(hex: String) -> NSColor {
        let normalized = AnnotationPalette.normalized(hex)
        let body = normalized.dropFirst()
        guard body.count == 6, let value = UInt32(body, radix: 16) else { return .white }
        return NSColor(
            srgbRed: CGFloat((value >> 16) & 0xFF) / 255,
            green: CGFloat((value >> 8) & 0xFF) / 255,
            blue: CGFloat(value & 0xFF) / 255,
            alpha: 1
        )
    }

    /// 当前是否选中了真正的输入法（拼音、五笔、日文等）。
    /// 英文键盘布局不算，避免把系统内联补全的 marked text 误判成选词。
    private static var isInputMethodActive: Bool {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
              let raw = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else {
            return false
        }
        let identifier = Unmanaged<CFString>.fromOpaque(raw).takeUnretainedValue() as String
        return identifier.contains("inputmethod")
    }
}

// MARK: - 文字输入委托

extension AnnotationController: NSTextFieldDelegate {
    func controlTextDidEndEditing(_ obj: Notification) {
        guard textField != nil, !isCommittingText else { return }
        commitText()
    }
}
