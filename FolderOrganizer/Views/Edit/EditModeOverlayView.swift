// Views/Edit/EditModeOverlayView.swift
//
// 編集専用 Overlay（Editor + Diff）
// - 3行構成：Original → Diff（現在の編集状態） → Editor
// - Enter = 確定（makeResult を返す）
// - Esc = キャンセル
// - 「取り消し（元の名前に戻す）」も提供
//

import SwiftUI

struct EditModeOverlayView: View {

    // MARK: - Inputs

    @StateObject private var viewModel: EditModeViewModel
    let onCommit: (EditModeResult) -> Void
    let onCancel: () -> Void

    // MARK: - Init

    init(
        viewModel: EditModeViewModel,
        onCommit: @escaping (EditModeResult) -> Void,
        onCancel: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onCommit = onCommit
        self.onCancel = onCancel
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            // 背景（クリック貫通防止も兼ねる）
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            overlayCard
        }
    }

    // MARK: - Overlay Card

    private var overlayCard: some View {
        VStack(alignment: .leading, spacing: 10) {

            // ◆ Original（変更前）
            SpaceMarkerTextView(
                text: viewModel.originalName,
                fontSize: 13
            )
            .foregroundStyle(.secondary)
            .padding(.bottom, 2)

            // ◆ Diff（現在の編集状態）
            SpaceMarkerTextView(
                text: viewModel.editingText,
                fontSize: 14
            )
            .foregroundStyle(.primary)

            Divider()
                .padding(.vertical, 2)

            // ◆ Editor（高さを抑える）
            EditModeTextEditor(
                text: $viewModel.editingText,
                fontSize: 15,
                wantsFocus: true,
                onCommit: {
                    let result = viewModel.makeResult()
                    onCommit(result)
                },
                onCancel: {
                    onCancel()
                }
            )
            .frame(minHeight: 90, maxHeight: 160)   // 🔥 高さを抑える
            .background(AppTheme.colors.editorBackground)
            .cornerRadius(6)

            // 操作説明 + ボタン
            footer
        }
        .padding(16)
        .frame(maxWidth: 920)
        .background(AppTheme.colors.overlayBackground)
        .cornerRadius(10)
        .shadow(radius: 14)
        .padding(24)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack(spacing: 12) {
            Text("Enter：確定")
            Text("Esc：キャンセル")

            Spacer()

            Button("取り消し（元の名前に戻す）") {
                viewModel.resetToOriginal()
            }
        }
        .font(.system(size: 11))
        .foregroundStyle(.secondary)
        .padding(.top, 4)
    }
}
