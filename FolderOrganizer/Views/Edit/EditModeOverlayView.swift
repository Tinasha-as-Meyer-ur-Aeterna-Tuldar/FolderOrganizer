// FolderOrganizer/Views/Edit/EditModeOverlayView.swift
//
// Edit Mode のオーバーレイ View
// - Diff 表示：editingText をスペースマーカー付きで可視化（左寄せ・折り返し）
// - Editor：入力専用（左寄せ・折り返し・改行禁止）
// - 操作：取り消しボタン（中央寄せ）
// - キー：Enter=確定 / Esc=キャンセル（NSTextView で処理）
// - 重要：Editor 文字が見えない問題を潰す（textColor / typingAttributes を明示）
// - 重要：ステータス表示の 1 行を常に確保し、Editor が上下にズレないようにする
//

import SwiftUI
import AppKit

struct EditModeOverlayView: View {

    // MARK: - Dependencies

    @ObservedObject var viewModel: EditModeViewModel
    let onCommit: (EditModeResult) -> Void
    let onCancel: () -> Void

    // MARK: - UI State

    @State private var wantsFocus: Bool = false

    // MARK: - Constants

    private let editorFontSize: CGFloat = 22
    private let horizontalMargin: CGFloat = 40
    private let maxCardWidth: CGFloat = 980

    /// ステータス1行分の固定高さ（Editor の位置ズレ防止）
    private let statusLineHeight: CGFloat = 16

    var body: some View {
        GeometryReader { geo in
            ZStack {

                Color.black.opacity(0.35)
                    .ignoresSafeArea()

                let cardWidth = min(maxCardWidth, max(420, geo.size.width - (horizontalMargin * 2)))

                VStack(alignment: .leading, spacing: 14) {

                    // ===== ① Diff 表示エリア =====
                    VStack(alignment: .leading, spacing: 8) {

                        // ✅ 常に 1 行確保（空文字でも高さ固定）
                        Text(viewModel.statusLabelText.isEmpty ? " " : viewModel.statusLabelText)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.secondary)
                            .frame(height: statusLineHeight, alignment: .leading)

                        SpaceMarkerTextView(
                            text: viewModel.editingText,
                            fontSize: editorFontSize
                        )
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(NSColor.windowBackgroundColor))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(NSColor.separatorColor), lineWidth: 1)
                        )
                    }

                    // ===== ② Editor =====
                    VStack(alignment: .leading, spacing: 8) {
                        EditingTextView(
                            text: $viewModel.editingText,
                            fontSize: editorFontSize,
                            wantsFocus: $wantsFocus,
                            onCommit: { onCommit(viewModel.makeResult()) },
                            onCancel: { onCancel() }
                        )
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(NSColor.textBackgroundColor))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(NSColor.separatorColor), lineWidth: 1)
                        )

                        Text("Enter：確定　　Esc：キャンセル")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }

                    // ===== ③ 操作エリア =====
                    HStack {
                        Spacer()

                        Button {
                            viewModel.resetToOriginal()
                            wantsFocus = true
                        } label: {
                            Text("取り消し（元の名前に戻す）")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .buttonStyle(.bordered)

                        Spacer()
                    }
                    .padding(.top, 2)
                }
                .padding(18)
                .frame(width: cardWidth, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(NSColor.controlBackgroundColor))
                        .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 10)
                )
            }
            .onAppear {
                DispatchQueue.main.async {
                    wantsFocus = true
                }
            }
        }
    }
}

// MARK: - Diff 可視化（スペースマーカー）

//private struct SpaceMarkerTextView: View {
//
//    let text: String
//    let fontSize: CGFloat
//
//    var body: some View {
//        Text(makeAttributedString(from: text))
//            .font(.system(size: fontSize, weight: .regular, design: .monospaced))
//            .foregroundColor(.primary)
//            .textSelection(.enabled)
//            .frame(maxWidth: .infinity, alignment: .leading)
//    }
//
//    private func makeAttributedString(from input: String) -> AttributedString {
//        var result = AttributedString()
//
//        let normalFont = Font.system(size: fontSize, weight: .regular, design: .monospaced)
//        let markerFont = Font.system(size: fontSize, weight: .bold, design: .monospaced)
//
//        for ch in input {
//            if ch == " " {
//                var part = AttributedString("␣")
//                part.font = markerFont
//                part.foregroundColor = .red
//                result.append(part)
//            } else if ch == "　" {
//                var part = AttributedString("▢")
//                part.font = markerFont
//                part.foregroundColor = .red
//                result.append(part)
//            } else {
//                var part = AttributedString(String(ch))
//                part.font = normalFont
//                part.foregroundColor = .primary
//                result.append(part)
//            }
//        }
//        return result
//    }
//}

// MARK: - Editor（Enter=確定 / Esc=キャンセル）

private struct EditingTextView: NSViewRepresentable {

    @Binding var text: String
    let fontSize: CGFloat
    @Binding var wantsFocus: Bool

    let onCommit: () -> Void
    let onCancel: () -> Void

    func makeNSView(context: Context) -> NSScrollView {

        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder
        scrollView.drawsBackground = false

        let textView = CommitCancelTextView()
        textView.delegate = context.coordinator

        textView.isRichText = false
        textView.importsGraphics = false
        textView.isEditable = true
        textView.isSelectable = true
        textView.allowsUndo = true

        // ✅ ここが「文字が見えない」原因の本丸：明示する
        textView.drawsBackground = false
        textView.backgroundColor = .clear
        textView.textColor = NSColor.labelColor
        textView.insertionPointColor = NSColor.controlAccentColor

        let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.font = font

        // ✅ typingAttributes を常に保持（これが消えると “見えない” が再発する）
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

        // 🔥 ここを return より前に
        textView.translatesAutoresizingMaskIntoConstraints = true
        textView.autoresizingMask = [.width, .height]
        
        scrollView.documentView = textView
        
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? CommitCancelTextView else { return }

        // 外部更新（差分があるときだけ）
        if textView.string != text {
            textView.string = text
        }

        // フォント & attributes を維持
        let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        if textView.font != font {
            textView.font = font
        }

        textView.textColor = NSColor.labelColor
        textView.insertionPointColor = NSColor.controlAccentColor
        textView.typingAttributes = [
            .font: font,
            .foregroundColor: NSColor.labelColor
        ]

        if wantsFocus {
            DispatchQueue.main.async {
                if let window = textView.window {
                    window.makeFirstResponder(textView)
                    let end = (textView.string as NSString).length
                    textView.setSelectedRange(NSRange(location: end, length: 0))
                }
                wantsFocus = false
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        @Binding var text: String

        init(text: Binding<String>) {
            self._text = text
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text = textView.string
        }
    }
}

private final class CommitCancelTextView: NSTextView {

    var onCommit: (() -> Void)?
    var onCancel: (() -> Void)?

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 36, 76: // Return / Enter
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
