//
//  WSTagsFieldView.swift
//  Whitesmith
//
//  Created by Ricardo Pereira on 05/11/2021.
//  Copyright © 2021 Whitesmith. All rights reserved.
//

#if canImport(SwiftUI) && canImport(UIKit)
import SwiftUI
import UIKit

/// A SwiftUI wrapper around `WSTagsField`.
///
/// The tags (and optionally the text being typed) are kept in sync with the given bindings,
/// in both directions: tags added or removed by the user update the binding, and changes made to
/// the binding update the field.
///
///     struct ContactsView: View {
///         @State private var tags = ["SwiftUI", "UIKit"]
///
///         var body: some View {
///             WSTagsFieldView(tags: $tags) { field in
///                 field.placeholder = "Enter a tag"
///                 field.tintColor = .systemBlue
///             }
///         }
///     }
///
/// The `configure` closure receives the underlying `WSTagsField` and is called when the view is
/// created and every time SwiftUI updates it, so it can depend on SwiftUI state (e.g. `readOnly`).
/// Event callbacks (`onDidAddTag`, `onDidRemoveTag`, `onDidChangeText`, ...) set in it are still called.
@available(iOS 13.0, *)
public struct WSTagsFieldView: UIViewRepresentable {

    public typealias Configuration = (WSTagsField) -> Void

    @Binding private var tags: [WSTag]
    private let text: Binding<String>?
    private let configure: Configuration?

    /// Creates a tags field bound to a list of `WSTag`.
    /// - Parameters:
    ///   - tags: The tags of the field.
    ///   - text: The text currently being typed (not yet a tag).
    ///   - configure: Customise the underlying `WSTagsField`.
    public init(tags: Binding<[WSTag]>, text: Binding<String>? = nil, configure: Configuration? = nil) {
        self._tags = tags
        self.text = text
        self.configure = configure
    }

    /// Creates a tags field bound to a list of strings.
    /// - Parameters:
    ///   - tags: The tags of the field.
    ///   - text: The text currently being typed (not yet a tag).
    ///   - configure: Customise the underlying `WSTagsField`.
    public init(tags: Binding<[String]>, text: Binding<String>? = nil, configure: Configuration? = nil) {
        self.init(
            tags: Binding<[WSTag]>(
                get: { tags.wrappedValue.map { WSTag($0) } },
                set: { tags.wrappedValue = $0.map { $0.text } }
            ),
            text: text,
            configure: configure
        )
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    public func makeUIView(context: Context) -> WSTagsField {
        let tagsField = WSTagsField()
        // Fill the available width and size the height to fit the tags.
        tagsField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        tagsField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        tagsField.setContentHuggingPriority(.required, for: .vertical)
        tagsField.setContentCompressionResistancePriority(.required, for: .vertical)
        context.coordinator.parent = self
        context.coordinator.apply(to: tagsField)
        return tagsField
    }

    public func updateUIView(_ tagsField: WSTagsField, context: Context) {
        context.coordinator.parent = self
        context.coordinator.apply(to: tagsField)
    }

    @available(iOS 16.0, *)
    public func sizeThatFits(_ proposal: ProposedViewSize, uiView: WSTagsField, context: Context) -> CGSize? {
        guard let width = proposal.width, width.isFinite, width > 0 else {
            return nil
        }
        return uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    }

    public static func dismantleUIView(_ tagsField: WSTagsField, coordinator: Coordinator) {
        tagsField.onDidAddTag = nil
        tagsField.onDidRemoveTag = nil
        tagsField.onDidChangeText = nil
    }

    // MARK: - Coordinator

    public final class Coordinator {

        fileprivate var parent: WSTagsFieldView
        /// True while the field is being updated from the bindings, to avoid writing them back.
        private var isSyncingFromBindings = false

        private var userOnDidAddTag: ((WSTagsField, WSTag) -> Void)?
        private var userOnDidRemoveTag: ((WSTagsField, WSTag) -> Void)?
        private var userOnDidChangeText: ((WSTagsField, String?) -> Void)?

        fileprivate init(_ parent: WSTagsFieldView) {
            self.parent = parent
        }

        fileprivate func apply(to tagsField: WSTagsField) {
            // Let the configuration set its own callbacks and keep them to forward the events.
            tagsField.onDidAddTag = nil
            tagsField.onDidRemoveTag = nil
            tagsField.onDidChangeText = nil

            parent.configure?(tagsField)

            userOnDidAddTag = tagsField.onDidAddTag
            userOnDidRemoveTag = tagsField.onDidRemoveTag
            userOnDidChangeText = tagsField.onDidChangeText

            tagsField.onDidAddTag = { [weak self] field, tag in
                self?.tagsDidChange(in: field)
                self?.userOnDidAddTag?(field, tag)
            }
            tagsField.onDidRemoveTag = { [weak self] field, tag in
                self?.tagsDidChange(in: field)
                self?.userOnDidRemoveTag?(field, tag)
            }
            tagsField.onDidChangeText = { [weak self] field, text in
                self?.textDidChange(in: field)
                self?.userOnDidChangeText?(field, text)
            }

            syncFromBindings(tagsField)
        }

        private func syncFromBindings(_ tagsField: WSTagsField) {
            isSyncingFromBindings = true
            defer { isSyncingFromBindings = false }

            let tags = parent.tags
            if tagsField.tags != tags {
                tagsField.removeTags()
                tagsField.addTags(tags)
            }

            if let text = parent.text, (tagsField.text ?? "") != text.wrappedValue {
                tagsField.text = text.wrappedValue
            }

            // The field may refuse tags (duplicates or `onValidateTag`): reflect what it really has.
            // Bindings can't be written while SwiftUI is updating the view, hence the async.
            if tagsField.tags != tags {
                let fieldTags = tagsField.tags
                DispatchQueue.main.async { [weak self] in
                    self?.parent.tags = fieldTags
                }
            }
        }

        private func tagsDidChange(in tagsField: WSTagsField) {
            guard !isSyncingFromBindings, parent.tags != tagsField.tags else {
                return
            }
            parent.tags = tagsField.tags
        }

        private func textDidChange(in tagsField: WSTagsField) {
            guard !isSyncingFromBindings, let text = parent.text else {
                return
            }
            let newText = tagsField.text ?? ""
            if text.wrappedValue != newText {
                text.wrappedValue = newText
            }
        }

    }

}
#endif
