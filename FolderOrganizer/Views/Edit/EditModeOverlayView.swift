// FolderOrganizer/Views/Edit/EditModeOverlayView.swift
//
// 編集専用の Overlay
// - Original / Diff を表示
// - Enter / Esc は Editor 側で処理し、ここでは onCommit / onCancel を受けるだけ
//

import SwiftUI

struct EditModeOverlayView: View {

    // MARK: - Inputs

    @StateObject var viewModel: EditModeViewModel

    let onCommit: (EditModeResult) -> Void
    let onCancel: () -> Void

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
            overlayCard
        }
    }

    private var overlayCard: some View {
        VStack(alignment: .leading, spacing: 10) {

            // ◆ Original（変更前）
            SpaceMarkerTextView(
                text: viewModel.originalName,
                fontSize: 15
            )
            .foregroundStyle(.secondary)
            
            Divider()
                .padding(.vertical, 2)


            // ◆ Diff（現在の編集状態）
            SpaceMarkerTextView(
                text: viewModel.editingText,
                fontSize: 15
            )
            .foregroundStyle(.primary)

            Divider()
                .padding(.vertical, 2)

            // ◆ Editor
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
            .frame(height: 80)
            .fixedSize(horizontal: false, vertical: false)
            .layoutPriority(1)
            .background(AppTheme.colors.editorBackground)
            .cornerRadius(6)

            footer
        }
        .frame(minWidth: 800)
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(AppTheme.colors.overlayBackground)
        .cornerRadius(10)
        .shadow(radius: 14)
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Text("Enter：確定    Esc：キャンセル")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            Spacer()

            Button("取り消し（元の名前に戻す）") {
                viewModel.resetToOriginal()
                let result = viewModel.makeResult()
                onCommit(result)
            }
        }
    }
}
