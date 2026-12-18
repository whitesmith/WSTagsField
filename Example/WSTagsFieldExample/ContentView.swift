//
//  ContentView.swift
//  WSTagsFieldExample
//
//  Created by Ricardo Pereira on 05/11/2021.
//  Copyright © 2021 Whitesmith. All rights reserved.
//

import SwiftUI
import WSTagsField

struct ContentView: View {
    @State private var tags = ["SwiftUI", "UIKit"]
    @State private var text = ""
    @State private var readOnly = false
    @State private var counter = 0

    var body: some View {
        Form {
            Section(header: Text("Tags field")) {
                WSTagsFieldView(tags: $tags, text: $text) { field in
                    field.layoutMargins = UIEdgeInsets(top: 2, left: 6, bottom: 2, right: 6)
                    field.contentInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
                    field.spaceBetweenLines = 5.0
                    field.spaceBetweenTags = 10.0
                    field.placeholder = "Enter a tag"
                    field.placeholderAlwaysVisible = true
                    field.acceptTagOption = [.return, .comma]
                    field.readOnly = readOnly
                    field.textField.accessibilityIdentifier = "tagsTextField"
                }
                .accessibilityIdentifier("tagsField")
            }

            Section(header: Text("State")) {
                Text("Tags: \(tags.joined(separator: ", "))")
                    .accessibilityIdentifier("tagsLabel")
                Text("Text: \(text)")
                    .accessibilityIdentifier("textLabel")
                Toggle("Read only", isOn: $readOnly)
            }

            Section(header: Text("Actions")) {
                Button("Add tag") {
                    counter += 1
                    tags.append("Tag \(counter)")
                }
                Button("Remove last tag") {
                    _ = tags.popLast()
                }
                Button("Remove all tags") {
                    tags.removeAll()
                }
            }
        }
        .navigationBarTitle("SwiftUI")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ContentView()
        }
    }
}
