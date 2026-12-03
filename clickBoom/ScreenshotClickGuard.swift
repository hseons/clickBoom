import AppKit
import Carbon
import Foundation

/// 在系统区域截图的选取点击期间隐藏 ClickBoom 的点击特效。
/// 只响应 ⌘⇧4 和 Esc，不保存其他键盘内容。没有输入监控授权时保持停用。
@MainActor
final class ScreenshotClickGuard {
    static let shared = ScreenshotClickGuard()

    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var selectionPending = false
    private var timeout: Timer?

    func startIfPermitted() {
        guard tap == nil, CGPreflightListenEventAccess() else { return }
        let mask: CGEventMask = 1 << CGEventType.keyDown.rawValue
        guard let created = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: screenshotGuardTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return }
        guard let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0) else {
            CFMachPortInvalidate(created)
            return
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: created, enable: true)
        guard CGEvent.tapIsEnabled(tap: created) else {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
            CFMachPortInvalidate(created)
            return
        }
        tap = created
        source = runLoopSource
    }

    func stop() {
        timeout?.invalidate()
        timeout = nil
        selectionPending = false
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        source = nil
        tap = nil
    }

    func reenable() {
        if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
    }

    func handleKey(code: Int64, flags: CGEventFlags) {
        if code == Int64(kVK_Escape) {
            selectionPending = false
            timeout?.invalidate()
            return
        }
        guard code == Int64(kVK_ANSI_4),
              flags.contains(.maskCommand), flags.contains(.maskShift) else { return }
        selectionPending = true
        timeout?.invalidate()
        timeout = Timer.scheduledTimer(withTimeInterval: 120, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.selectionPending = false }
        }
    }

    /// 截图选择的鼠标按下与抬起都不播放特效；抬起后恢复正常点击。
    func consumeLeftClick(phase: ClickInput.Phase) -> Bool {
        guard selectionPending else { return false }
        if phase == .up {
            selectionPending = false
            timeout?.invalidate()
        }
        return true
    }
}

private nonisolated func screenshotGuardTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else { return Unmanaged.passUnretained(event) }
    let guardController = Unmanaged<ScreenshotClickGuard>.fromOpaque(userInfo).takeUnretainedValue()
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        Task { @MainActor in guardController.reenable() }
    } else if type == .keyDown {
        let code = event.getIntegerValueField(.keyboardEventKeycode)
        let flags = event.flags
        Task { @MainActor in guardController.handleKey(code: code, flags: flags) }
    }
    return Unmanaged.passUnretained(event)
}
