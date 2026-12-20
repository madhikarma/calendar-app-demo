//
//  CalendarDemoUITests.swift
//  CalendarDemoUITests
//
//  Created by Shagun Madhikarmi on 20/12/2026.
//

import XCTest

final class CalendarDemoUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testSwipeButtonsAndSelection() throws {
        let app = XCUIApplication()
        app.launch()

        let title = app.staticTexts["calendar.title"]
        let grid = app.collectionViews["calendar.grid"]
        let selection = app.staticTexts["selectedDate"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        let initialTitle = title.label

        func waitForTitle(_ format: String, line: UInt = #line) {
            let expectation = expectation(for: NSPredicate(format: format, initialTitle), evaluatedWith: title)
            XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed, line: line)
        }

        grid.swipeLeft()
        waitForTitle("label != %@")
        app.buttons["Previous month"].tap()
        waitForTitle("label == %@")
        app.buttons["Next month"].tap()
        waitForTitle("label != %@")
        app.buttons["Today"].tap()
        waitForTitle("label == %@")

        // The third week is always inside the displayed month.
        let todaySelection = selection.label
        let offset = { (week: CGFloat) in CGVector(dx: 0.5, dy: (week + 0.5) / 6) }
        grid.coordinate(withNormalizedOffset: offset(1)).tap()
        let first = selection.label
        grid.coordinate(withNormalizedOffset: offset(2)).tap()
        XCTAssertNotEqual(first, selection.label)
        XCTAssertNotEqual(todaySelection, "No date selected")
        XCTAssertTrue(grid.buttons[selection.label].isSelected)
        XCTAssertEqual(title.label, initialTitle)

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Calendar"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testRotationKeepsVisibleMonth() throws {
        let app = XCUIApplication()
        XCUIDevice.shared.orientation = .portrait
        defer { XCUIDevice.shared.orientation = .portrait }
        app.launch()

        let title = app.staticTexts["calendar.title"]
        let grid = app.collectionViews["calendar.grid"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        app.buttons["Next month"].tap()
        app.buttons["Next month"].tap()
        let month = title.label
        let portraitWidth = grid.frame.width

        for orientation in [UIDeviceOrientation.landscapeLeft, .portrait] {
            XCUIDevice.shared.orientation = orientation
            let isLandscape = orientation == .landscapeLeft
            let resized = expectation(
                for: NSPredicate { _, _ in (grid.frame.width > portraitWidth) == isLandscape },
                evaluatedWith: nil
            )
            wait(for: [resized], timeout: 10)
            XCTAssertEqual(title.label, month)

            // The second week is always inside the displayed month, so its middle day must name that month.
            grid.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.5 / 6)).tap()
            XCTAssertTrue(app.staticTexts["selectedDate"].label.hasSuffix(month))
            XCTAssertEqual(title.label, month)
        }
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
