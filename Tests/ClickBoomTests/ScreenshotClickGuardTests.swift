import Carbon
import XCTest
@testable import ClickBoom

@MainActor
final class ScreenshotClickGuardTests: XCTestCase {
    func testScreenshotSelectionSuppressesOnlyItsClick() {
        let guardController = ScreenshotClickGuard.shared
        guardController.stop()
        defer { guardController.stop() }
        guardController.handleKey(code: Int64(kVK_ANSI_4), flags: [.maskCommand, .maskShift])
        XCTAssertTrue(guardController.consumeLeftClick(phase: .down))
        XCTAssertTrue(guardController.consumeLeftClick(phase: .up))
        XCTAssertFalse(guardController.consumeLeftClick(phase: .down))
    }

    func testEscapeCancelsScreenshotSelection() {
        let guardController = ScreenshotClickGuard.shared
        guardController.stop()
        defer { guardController.stop() }
        guardController.handleKey(code: Int64(kVK_ANSI_4), flags: [.maskCommand, .maskShift])
        guardController.handleKey(code: Int64(kVK_Escape), flags: [])
        XCTAssertFalse(guardController.consumeLeftClick(phase: .down))
    }
}
