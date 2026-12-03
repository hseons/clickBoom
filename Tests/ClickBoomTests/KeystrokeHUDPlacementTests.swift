import XCTest
@testable import ClickBoom

final class KeystrokeHUDPlacementTests: XCTestCase {
    func testPlacementAndClampingOnVisibleScreen() {
        let visible = CGRect(x: -1280, y: 0, width: 1280, height: 800)
        let size = CGSize(width: 180, height: 70)
        let mouse = CGPoint(x: -40, y: 20)
        XCTAssertEqual(KeystrokeHUDPlacement.bottomCenter.origin(size: size, visible: visible, mouse: mouse), CGPoint(x: -730, y: 96))
        XCTAssertEqual(KeystrokeHUDPlacement.bottomLeft.origin(size: size, visible: visible, mouse: mouse), CGPoint(x: -1256, y: 96))
        XCTAssertEqual(KeystrokeHUDPlacement.nearPointer.origin(size: size, visible: visible, mouse: mouse), CGPoint(x: -244, y: 44))
    }
}
