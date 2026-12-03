import AppKit
import Combine
import ScreenCaptureKit
import SwiftUI

nonisolated enum MagnifierGeometry {
    static let diameter: CGFloat = 240

    static func captureRect(pointer: CGPoint, zoom: Int, displayBounds: CGRect) -> CGRect {
        let side = diameter / CGFloat(max(2, zoom))
        return CGRect(
            x: min(max(pointer.x - side / 2, displayBounds.minX), displayBounds.maxX - side),
            y: min(max(pointer.y - side / 2, displayBounds.minY), displayBounds.maxY - side),
            width: side,
            height: side
        )
    }

    static func panelOrigin(pointer: CGPoint, visible: CGRect) -> CGPoint {
        let side = diameter + 12
        // 镜片与最大取样半径（2× 时 60pt）保持间距，避免把镜片本身截进去。
        let gap: CGFloat = 72
        let right = pointer.x + gap
        let left = pointer.x - gap - side
        let x = right + side <= visible.maxX - 8 ? right : left
        let y = pointer.y - side / 2
        return CGPoint(
            x: min(max(x, visible.minX + 8), max(visible.minX + 8, visible.maxX - side - 8)),
            y: min(max(y, visible.minY + 8), max(visible.minY + 8, visible.maxY - side - 8))
        )
    }
}

struct MagnifierView: View {
    @ObservedObject var controller: MagnifierController

    var body: some View {
        ZStack {
            Circle().fill(.black.opacity(0.9))
            if let image = controller.image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .interpolation(.none)
                    .frame(width: MagnifierGeometry.diameter, height: MagnifierGeometry.diameter)
                    .clipShape(Circle())
            }
            Circle().strokeBorder(.white.opacity(0.85), lineWidth: 2)
            Circle().strokeBorder(.black.opacity(0.45), lineWidth: 1).padding(3)
            Rectangle().fill(.white.opacity(0.8)).frame(width: 1, height: 18)
            Rectangle().fill(.white.opacity(0.8)).frame(width: 18, height: 1)
        }
        .frame(width: MagnifierGeometry.diameter + 12, height: MagnifierGeometry.diameter + 12)
        .shadow(color: .black.opacity(0.4), radius: 12, y: 5)
        .allowsHitTesting(false)
    }
}

/// 只在显示期间按 8 fps 截取指针附近区域；截图不保存或上传。
@MainActor
final class MagnifierController: ObservableObject {
    static let shared = MagnifierController()

    @Published private(set) var isVisible = false
    @Published private(set) var needsPermission = false
    @Published private(set) var captureError: String?
    @Published private(set) var image: CGImage?

    private var panel: NSPanel?
    private var timer: Timer?
    private var captureInFlight = false
    private var generation = 0

    func show() {
        guard !isVisible else { return }
        guard CGPreflightScreenCaptureAccess() else {
            needsPermission = true
            return
        }
        needsPermission = false
        captureError = nil
        isVisible = true
        generation += 1
        makePanelIfNeeded()
        panel?.orderFrontRegardless()
        refresh()
        let timer = Timer(timeInterval: 0.125, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func hide() {
        generation += 1
        timer?.invalidate()
        timer = nil
        isVisible = false
        image = nil
        panel?.orderOut(nil)
    }

    func toggle() {
        isVisible ? hide() : show()
    }

    func requestPermission() {
        _ = CGRequestScreenCaptureAccess()
        needsPermission = !CGPreflightScreenCaptureAccess()
        if !needsPermission { show() }
    }

    private func makePanelIfNeeded() {
        guard panel == nil else { return }
        let side = MagnifierGeometry.diameter + 12
        let panel = NSPanel(
            contentRect: CGRect(x: 0, y: 0, width: side, height: side),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + 2)
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.contentView = NSHostingView(rootView: MagnifierView(controller: self))
        self.panel = panel
    }

    private func refresh() {
        guard isVisible, !captureInFlight else { return }
        let appKitPoint = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(appKitPoint) } ?? NSScreen.main
        guard let visible = screen?.visibleFrame,
              let displayPoint = CGEvent(source: nil)?.location else { return }
        let screenNumber = screen?.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
        let displayBounds = CGDisplayBounds(CGDirectDisplayID(screenNumber?.uint32Value ?? CGMainDisplayID()))
        panel?.setFrameOrigin(MagnifierGeometry.panelOrigin(pointer: appKitPoint, visible: visible))
        let rect = MagnifierGeometry.captureRect(pointer: displayPoint, zoom: AppState.shared.magnifierZoom, displayBounds: displayBounds)
        captureInFlight = true
        let requestGeneration = generation
        Task {
            defer { captureInFlight = false }
            do {
                let captured = try await SCScreenshotManager.captureImage(in: rect)
                guard isVisible, requestGeneration == generation else { return }
                image = captured
            } catch {
                guard requestGeneration == generation else { return }
                hide()
                needsPermission = !CGPreflightScreenCaptureAccess()
                if !needsPermission { captureError = "画面截取失败：\(error.localizedDescription)" }
            }
        }
    }
}
