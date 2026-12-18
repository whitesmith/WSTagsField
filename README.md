# WSTagsField

[![SwiftPM Compatible](https://img.shields.io/badge/SwiftPM-Compatible-brightgreen.svg)](https://swift.org/package-manager/)
[![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange.svg?style=flat)](https://developer.apple.com/swift/)
[![Platforms iOS](https://img.shields.io/badge/Platforms-iOS-lightgray.svg?style=flat)](http://www.apple.com/ios/)
[![Build Status](https://app.bitrise.io/app/059bc89743c769dc/status.svg?token=Wu0zdJtTsCQlVFSG1XuGIw&branch=master)]()
[![License MIT](https://img.shields.io/badge/License-MIT-lightgrey.svg?style=flat)](https://opensource.org/licenses/MIT)

An iOS text field that represents tags, hashtags, tokens in general.

![WSTagsField](http://i.giphy.com/3o72F8JCGkjrF4Lwvm.gif)

## Usage

``` swift
let tagsField = WSTagsField()
tagsField.layoutMargins = UIEdgeInsets(top: 2, left: 6, bottom: 2, right: 6)
tagsField.contentInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
tagsField.spaceBetweenLines = 5.0
tagsField.spaceBetweenTags = 10.0
tagsField.font = .systemFont(ofSize: 12.0)
tagsField.backgroundColor = .white
tagsField.tintColor = .green
tagsField.textColor = .black
tagsField.fieldTextColor = .blue
tagsField.selectedColor = .black
tagsField.selectedTextColor = .red
tagsField.delimiter = ","
tagsField.isDelimiterVisible = true
tagsField.placeholderColor = .green
tagsField.placeholderAlwaysVisible = true
tagsField.keyboardAppearance = .dark
tagsField.returnKeyType = .next
tagsField.acceptTagOption = .space
tagsField.shouldTokenizeAfterResigningFirstResponder = true

// Events
tagsField.onDidAddTag = { field, tag in
    print("DidAddTag", tag.text)
}

tagsField.onDidRemoveTag = { field, tag in
    print("DidRemoveTag", tag.text)
}

tagsField.onDidChangeText = { _, text in
    print("DidChangeText")
}

tagsField.onDidChangeHeightTo = { _, height in
    print("HeightTo", height)
}

tagsField.onValidateTag = { tag, tags in
    // custom validations, called before tag is added to tags list
    return tag.text != "#" && !tags.contains(where: { $0.text.uppercased() == tag.text.uppercased() })
}

print("List of Tags Strings:", tagsField.tags.map({$0.text}))
```

### SwiftUI

`WSTagsFieldView` wraps `WSTagsField` for SwiftUI. The tags, and optionally the text being typed, are kept in sync with bindings in both directions. The field fills the available width and grows to fit its tags.

``` swift
struct ContentView: View {
    @State private var tags = ["SwiftUI", "UIKit"]
    @State private var text = ""
    @State private var readOnly = false

    var body: some View {
        WSTagsFieldView(tags: $tags, text: $text) { field in
            // Customise the underlying `WSTagsField`.
            // Called on creation and on every SwiftUI update, so it can depend on state.
            field.placeholder = "Enter a tag"
            field.acceptTagOption = [.return, .comma]
            field.readOnly = readOnly
            field.onDidAddTag = { _, tag in
                print("DidAddTag", tag.text)
            }
        }
    }
}
```

The `tags` binding can also be a `Binding<[WSTag]>`. Tags rejected by the field (duplicates or `onValidateTag`) are removed from the binding.

## Installation

WSTagsField is distributed with the [Swift Package Manager](https://swift.org/package-manager/) only. CocoaPods and Carthage are no longer supported.

In Xcode, go to _"File" > "Add Package Dependencies..."_ and use this repository: `https://github.com/whitesmith/WSTagsField`.

Or add it to the dependencies of your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/whitesmith/WSTagsField.git", from: "6.0.0")
]
```

## Requirements

* iOS 15.0+
* Xcode 15+ (Swift 5.9)

# Contributing

The best way to contribute is by submitting a pull request. We'll do our best to respond to your patch as soon as possible. You can also submit a [new GitHub issue](https://github.com/whitesmith/WSTagsField/issues/new) if you find bugs or have questions. :octocat:

# Credits
![Whitesmith](http://i.imgur.com/Si2l3kd.png)

This project was inspired by [CLTokenInputView](https://github.com/clusterinc/CLTokenInputView).
