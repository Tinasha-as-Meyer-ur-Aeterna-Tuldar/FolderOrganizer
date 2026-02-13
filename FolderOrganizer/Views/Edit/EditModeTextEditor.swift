// FolderOrganizer/Views/Edit/EditModeTextEditor.swift
//
// SwiftUI から AppKit の NSTextView を使う Editor
// - Enter：確定 / Esc：キャンセル
// - 初期フォーカス付与（wantsFocus）
// - 文字が「下寄り」にならないように NSScrollView + documentView 構成で上詰め
// - 高速で半角スペース2回 → 「. 」になる挙動を抑止（insertText をフックして「  」へ戻す）
// - 日本語IME（markedText）を壊さない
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
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {

        // ScrollView（上詰め・安定配置）
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = false
        scrollView.hasHorizontalScroller = false
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false
        scrollView.autohidesScrollers = true

        // TextView
        let textView = CommitCancelTextView()
        textView.delegate = context.coordinator

        // 見た目
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsImageEditing = false
        textView.backgroundColor = .clear
        textView.drawsBackground = false

        // 🔥 Sandbox で解決した「文字が見えない」対策：return より前に必ず入れる
        textView.translatesAutoresizingMaskIntoConstraints = true
        textView.autoresizingMask = [.width, .height]

        // フォント
        textView.font = .systemFont(ofSize: fontSize)

        // 折り返し（横スクロールしない）
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = true
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.heightTracksTextView = false
        textView.textContainer?.lineFragmentPadding = 0

        // 上寄せに見えるように inset を明示（ここが効く）
        textView.textContainerInset = NSSize(width: 8, height: 8)

        // サイズ（縦は伸びる前提・高さは SwiftUI の frame が決める）
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)

        // 自動置換系（日本語IMEは殺さずに、不要な置換だけ抑制）
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticDataDetectionEnabled = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isAutomaticTextCompletionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.smartInsertDeleteEnabled = false

        // コールバック
        textView.onCommit = onCommit
        textView.onCancel = onCancel
        textView.wantsFocus = wantsFocus

        // 初期テキスト
        textView.string = text

        // ScrollView に載せる
        scrollView.documentView = textView

        // 初期フォーカス（windowに乗った後に当てる）
        DispatchQueue.main.async {
            if self.wantsFocus, let window = scrollView.window {
                window.makeFirstResponder(textView)
            }
        }

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? CommitCancelTextView else { return }

        // SwiftUI → AppKit 反映（IME変換中は触らない）
        if !textView.hasMarkedText(), textView.string != text {
            textView.string = text
        }

        // フォント反映
        let desiredFont = NSFont.systemFont(ofSize: fontSize)
        if textView.font != desiredFont {
            textView.font = desiredFont
        }

        // フォーカス反映（windowに載った後）
        textView.wantsFocus = wantsFocus
        if wantsFocus {
            DispatchQueue.main.async {
                if let window = nsView.window, window.firstResponder != textView {
                    window.makeFirstResponder(textView)
                }
            }
        }

        // container 幅追従（リサイズ時の折り返し安定）
        if let container = textView.textContainer {
            container.containerSize = NSSize(width: nsView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, NSTextViewDelegate {

        private let parent: EditModeTextEditor

        init(_ parent: EditModeTextEditor) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }

            // IME変換中は Binding に流さない（確定できなくなる原因）
            if textView.hasMarkedText() {
                return
            }

            let newValue = textView.string

            // SwiftUI 更新サイクル中の publish 警告を避ける
            DispatchQueue.main.async {
                self.parent.text = newValue
            }
        }
    }
}

// MARK: - NSTextView subclass (Enter/Esc + period-substitution guard)

/// Enter / Esc を処理しつつ、
/// 「高速で半角スペース2回 → . 」に変換される挙動を強制的に打ち消す。
final class CommitCancelTextView: NSTextView {

    var onCommit: (() -> Void)?
    var onCancel: (() -> Void)?
    var wantsFocus: Bool = false

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()

        // window に乗ったタイミングでフォーカスを当てる（初期表示で効きやすい）
        if wantsFocus {
            DispatchQueue.main.async {
                self.window?.makeFirstResponder(self)
            }
        }
    }

    override func doCommand(by selector: Selector) {
        switch selector {

        case #selector(insertNewline(_:)):
            // Enter で確定（改行はしない）
            onCommit?()

        case #selector(cancelOperation(_:)):
            // Esc でキャンセル
            onCancel?()

        default:
            super.doCommand(by: selector)
        }
    }

    override func insertText(_ insertString: Any, replacementRange: NSRange) {

        // ここが「. 」抑止の本体。
        // 2スペースをOS側が ". " に変換してくるケースがあるので、
        // 受け取った ". " を強制的に "  " に置き換える。
        if let s = insertString as? String, s == ". " {
            super.insertText("  ", replacementRange: replacementRange)
            return
        }

        super.insertText(insertString, replacementRange: replacementRange)
    }
}
