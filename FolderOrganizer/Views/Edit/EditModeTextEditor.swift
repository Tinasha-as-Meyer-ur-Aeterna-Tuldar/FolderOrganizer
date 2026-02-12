// Views/Edit/EditModeTextEditor.swift
//
// EditMode 用の TextEditor（macOS / AppKit）
// - Enter / Esc を捕まえて commit / cancel を流す
// - 改行は禁止（Enter は確定）
// - Sandbox_EditorVerify で解決した「文字が見えない」対策（autoresizing）を適用
//

import SwiftUI
import AppKit

struct EditModeTextEditor: NSViewRepresentable {

    // MARK: - Inputs

    @Binding var text: String
    let fontSize: CGFloat
    let wantsFocus: Bool
    let onCommit: () -> Void
    let onCancel: () -> Void

    // MARK: - NSViewRepresentable

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> NSScrollView {

        // Scroll
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        // TextView
        let textView = CommitCancelTextView()
        textView.delegate = context.coordinator

        // 表示
        textView.isRichText = false
        textView.drawsBackground = false
        textView.backgroundColor = .clear

        // 🔥 Sandbox で解決した「文字が見えない」対策：return より前に必ず入れる
        textView.translatesAutoresizingMaskIntoConstraints = true
        textView.autoresizingMask = [.width, .height]

        // 自動置換系（不要な挙動を抑制）
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.isAutomaticDataDetectionEnabled = false

        // フォント & 色
        let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.font = font
        textView.textColor = NSColor.labelColor
        textView.insertionPointColor = NSColor.controlAccentColor
        textView.typingAttributes = [
            .font: font,
            .foregroundColor: NSColor.labelColor
        ]

        textView.string = text

        // 折り返し（幅追従）
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = true
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.heightTracksTextView = false
        textView.textContainerInset = NSSize(width: 10, height: 10)

        // Enter / Esc
        textView.onCommit = onCommit
        textView.onCancel = onCancel

        scrollView.documentView = textView

        // 初回フォーカス
        if wantsFocus {
            DispatchQueue.main.async {
                textView.window?.makeFirstResponder(textView)
            }
        }

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? CommitCancelTextView else { return }

        if textView.string != text {
            textView.string = text
        }

        if wantsFocus {
            DispatchQueue.main.async {
                textView.window?.makeFirstResponder(textView)
            }
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, NSTextViewDelegate {
        private let parent: EditModeTextEditor

        init(parent: EditModeTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}

// MARK: - NSTextView (Enter/Esc handling)

final class CommitCancelTextView: NSTextView {

    var onCommit: (() -> Void)?
    var onCancel: (() -> Void)?

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 36: // Enter
            onCommit?()
            return
        case 53: // Esc
            onCancel?()
            return
        default:
            break
        }
        super.keyDown(with: event)
    }

    override func insertNewline(_ sender: Any?) {
        // 改行は禁止（Enter は確定）
    }
}
