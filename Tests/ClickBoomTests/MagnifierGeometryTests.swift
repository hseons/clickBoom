import XCTest
@testable import ClickBoom

final class MagnifierGeometryTests: XCTestCase {
    func testCaptureRectClampsInsideDisplayAtAllZoomLevels() {
        let bounds = CGRect(x: 2560, y: -900, width: 1600, height: 900)
        for zoom in [2, 4, 6] {
            let rect = MagnifierGeometry.captureRect(
                pointer: CGPoint(x: 4158, y: -895), zoom: zoom, displayBounds: bounds
            )
            XCTAssertTrue(bounds.contains(rect))
            XCTAssertEqual(rect.width, MagnifierGeometry.diameter / CGFloat(zoom))
        }
    }

    func testPanelStaysWithinVisibleFrame() {
        let visible = CGRect(x: -1440, y: 0, width: 1440, height: 900)
        let origin = MagnifierGeometry.panelOrigin(pointer: CGPoint(x: -20, y: 10), visible: visible)
        let frame = CGRect(origin: origin, size: CGSize(width: 252, height: 252))
        XCTAssertTrue(visible.contains(frame))
    }

    func testPanelAvoidsCaptureAreaOnEitherSide() {
        let visible = CGRect(x: 0, y: 0, width: 1280, height: 800)
        for pointer in [CGPoint(x: 200, y: 400), CGPoint(x: 1160, y: 400)] {
            let panel = CGRect(
                origin: MagnifierGeometry.panelOrigin(pointer: pointer, visible: visible),
                size: CGSize(width: 252, height: 252)
            )
            let capture = MagnifierGeometry.captureRect(pointer: pointer, zoom: 2, displayBounds: visible)
            XCTAssertFalse(panel.intersects(capture))
        }
    }
}
