// FolderOrganizer/Views/Edit/EditModeOverlayView.swift
//
// 編集 Overlay
// - 上：original 表示（スペース可視化）
// - 中：NSTextView（Enter 確定 / Esc キャンセル）
// - 下：編集中テキストのプレビュー（スペース可視化）
// - 取り消し（元の名前に戻す）ボタン
//
// ✅ buildResult() は存在しないので makeResult() を使う
// ✅ 「半角スペース2回で '. ' に変換」される挙動を NSTextViewDelegate で抑止
//

import SwiftUI
import AppKit

struct EditModeOverlayView: View {

    // MARK: - Inputs

    @StateObject var viewModel: EditModeViewModel
    let onCommit: (EditModeResult) -> Void
    let onCancel: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // ステータス
            Text(viewModel.statusLabelText)
                .foregroundStyle(.secondary)
                .font(.system(size: 12, weight: .semibold))

            // 変更前（original）
            SpaceMarkerTextView(
                text: viewModel.originalName,
                fontSize: 14
            )
            .opacity(0.9)

            // 編集欄（TextEditor ではなく NSTextView）
            EditingTextView(
                text: $viewModel.editingText,
                fontSize: 16,
                wantsFocus: true,
                onCommit: {
                    // ✅ buildResult() ではなく makeResult()
                    onCommit(viewModel.makeResult())
                },
                onCancel: {
                    onCancel()
                }
            )
            .frame(minHeight: 260)

            // プレビュー（スペースマーカー）
            SpaceMarkerTextView(
                text: viewModel.editingText,
                fontSize: 16
            )

            HStack {
                Text("Enter：確定　Esc：キャンセル")
                    .foregroundStyle(.secondary)

                Spacer()

                Button("取り消し（元の名前に戻す）") {
                    viewModel.resetToOriginal()
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(nsColor: .windowBackgroundColor))
                .shadow(radius: 18)
        )
        .padding(18)
    }
}

// MARK: - NSTextView Wrapper

private struct EditingTextView: NSViewRepresentable {

    // MARK: - Inputs

    @Binding var text: String
    let fontSize: CGFloat
    let wantsFocus: Bool
    let onCommit: () -> Void
    let onCancel: () -> Void

    // MARK: - Make

    func makeNSView(context: Context) -> NSScrollView {

        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let textView = CommitCancelTextView()
        textView.delegate = context.coordinator

        // 表示
        textView.isRichText = false
        textView.drawsBackground = false
        textView.backgroundColor = .clear

        // フォント・色
        let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.font = font
        textView.textColor = NSColor.labelColor
        textView.insertionPointColor = NSColor.controlAccentColor
        textView.typingAttributes = [
            .font: font,
            .foregroundColor: NSColor.labelColor
        ]

        // 折り返し（幅追従）
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = true
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.heightTracksTextView = false
        textView.textContainerInset = NSSize(width: 10, height: 10)

        // Enter / Esc
        textView.onCommit = onCommit
        textView.onCancel = onCancel

        // 初期値
        textView.string = text
        
        // 🔥 ここを return より前に
        textView.translatesAutoresizingMaskIntoConstraints = true
        textView.autoresizingMask = [.width, .height]

        scrollView.documentView = textView
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? NSTextView else { return }

        // 外部更新があれば反映
        if textView.string != text {
            textView.string = text
        }

        // 初回フォーカス
        if wantsFocus, context.coordinator.didFocus == false {
            context.coordinator.didFocus = true
            DispatchQueue.main.async {
                textView.window?.makeFirstResponder(textView)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, NSTextViewDelegate {

        @Binding var text: String
        var didFocus: Bool = false

        /// 「スペース2回 → ". "」の自動置換を抑止するためのガード
        private var isHandlingDoubleSpaceFix: Bool = false

        init(text: Binding<String>) {
            self._text = text
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text = textView.string
        }

        /// ✅ ここで “. ” 自動置換 を検出して無効化する
        func textView(
            _ textView: NSTextView,
            shouldChangeTextIn affectedCharRange: NSRange,
            replacementString: String?
        ) -> Bool {

            guard isHandlingDoubleSpaceFix == false else { return true }
            guard let replacementString else { return true }

            // システムが勝手に ". " を入れようとするケースをブロック
            // （だいたい affectedCharRange.length == 2 で "  " が対象になりがち）
            if replacementString == ". " {

                // 可能なら対象文字列を確認して「ダブルスペース由来」っぽい時だけ潰す
                if let range = Range(affectedCharRange, in: textView.string) {
                    let target = String(textView.string[range])

                    // "  " が ". " にされるのを防ぐ
                    if target == "  " {
                        isHandlingDoubleSpaceFix = true
                        defer { isHandlingDoubleSpaceFix = false }

                        // 自前で "  " を入れ直す（結果的に ". " を無効化）
                        textView.replaceCharacters(in: affectedCharRange, with: "  ")
                        text = textView.string
                        return false
                    }
                }
            }

            return true
        }
    }
}

// MARK: - NSTextView (Enter / Esc)

private final class CommitCancelTextView: NSTextView {

    var onCommit: (() -> Void)?
    var onCancel: (() -> Void)?

    override func keyDown(with event: NSEvent) {

        // Enter = 確定（改行しない）
        if event.keyCode == 36 {
            onCommit?()
            return
        }

        // Esc = キャンセル
        if event.keyCode == 53 {
            onCancel?()
            return
        }

        super.keyDown(with: event)
    }
}
