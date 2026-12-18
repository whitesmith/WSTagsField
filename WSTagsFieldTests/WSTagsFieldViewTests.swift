//
//  WSTagsFieldViewTests.swift
//  WSTagsFieldTests
//
//  Copyright © 2021 Whitesmith. All rights reserved.
//

import XCTest
import SwiftUI
@testable import WSTagsField

@available(iOS 13.0, *)
private final class Model: ObservableObject {
    @Published var tags: [String] = []
    @Published var text = ""
    @Published var readOnly = false
    var addedTags: [String] = []
}

@available(iOS 13.0, *)
private struct Host: View {
    @ObservedObject var model: Model

    var body: some View {
        VStack {
            WSTagsFieldView(tags: $model.tags, text: $model.text) { field in
                field.readOnly = model.readOnly
                field.onDidAddTag = { [model] _, tag in model.addedTags.append(tag.text) }
            }
            Spacer()
        }
    }
}

@available(iOS 13.0, *)
class WSTagsFieldViewTests: XCTestCase {

    private var window: UIWindow!
    private var model: Model!

    override func setUp() {
        super.setUp()
        model = Model()
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
        window.rootViewController = UIHostingController(rootView: Host(model: model))
        window.makeKeyAndVisible()
        settle()
    }

    override func tearDown() {
        window.isHidden = true
        window = nil
        model = nil
        super.tearDown()
    }

    private func settle() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        window.layoutIfNeeded()
    }

    private var tagsField: WSTagsField {
        func find(in view: UIView) -> WSTagsField? {
            if let field = view as? WSTagsField { return field }
            for subview in view.subviews {
                if let field = find(in: subview) { return field }
            }
            return nil
        }
        return find(in: window)!
    }

    func testBindingUpdatesField() {
        model.tags = ["Whitesmith", "SwiftUI"]
        settle()
        XCTAssertEqual(tagsField.tags.map { $0.text }, ["Whitesmith", "SwiftUI"])

        model.tags = ["SwiftUI"]
        settle()
        XCTAssertEqual(tagsField.tags.map { $0.text }, ["SwiftUI"])

        model.text = "typing"
        settle()
        XCTAssertEqual(tagsField.text, "typing")
    }

    func testFieldUpdatesBinding() {
        tagsField.addTag("Whitesmith")
        tagsField.addTag("UIKit")
        settle()
        XCTAssertEqual(model.tags, ["Whitesmith", "UIKit"])

        tagsField.removeTag("Whitesmith")
        settle()
        XCTAssertEqual(model.tags, ["UIKit"])

        tagsField.text = "abc"
        tagsField.onTextFieldDidChange(tagsField.textField)
        settle()
        XCTAssertEqual(model.text, "abc")
    }

    func testDuplicatesAreReflectedInBinding() {
        model.tags = ["iOS", "iOS", "UIKit"]
        settle()
        XCTAssertEqual(tagsField.tags.map { $0.text }, ["iOS", "UIKit"])
        XCTAssertEqual(model.tags, ["iOS", "UIKit"])
    }

    func testConfigurationCallbacksAreForwardedAndStateIsApplied() {
        tagsField.addTag("Whitesmith")
        settle()
        XCTAssertEqual(model.addedTags, ["Whitesmith"])
        XCTAssertEqual(model.tags, ["Whitesmith"])

        model.readOnly = true
        settle()
        XCTAssertTrue(tagsField.readOnly)
        // Updating the configuration must not wrap the callbacks more than once.
        tagsField.addTag("UIKit")
        settle()
        XCTAssertEqual(model.addedTags, ["Whitesmith", "UIKit"])
        XCTAssertEqual(model.tags, ["Whitesmith", "UIKit"])
    }

    func testHeightGrowsWithTags() {
        let initialHeight = tagsField.frame.height
        XCTAssertGreaterThan(initialHeight, 0)
        model.tags = (1...20).map { "Tag number \($0)" }
        settle()
        XCTAssertGreaterThan(tagsField.frame.height, initialHeight)
        XCTAssertEqual(tagsField.frame.width, 320, accuracy: 1)
    }

}
