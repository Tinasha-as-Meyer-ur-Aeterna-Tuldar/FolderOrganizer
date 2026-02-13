// FolderOrganizer/Views/Rename/RenameRowView.swift
//
// Rename 一覧の 1 行表示（表示専用）
// - 選択 / ダブルクリック / Enter などの入力は List 側で扱う
//

import SwiftUI

struct RenameRowView: View {

    // MARK: - Inputs

    let plan: RenamePlan
    let isSelected: Bool

    // MARK: - Body

    var body: some View {
        HStack(alignment: .top, spacing: 10) {

            Image(systemName: plan.item.original == plan.item.finalName
                  ? "circle"
                  : "pencil.circle.fill")
            .foregroundColor(
                plan.item.original == plan.item.finalName
                ? .secondary
                : Color.blue
            )
            .frame(width: 18)

            VStack(alignment: .leading, spacing: 4) {

                // 🔵 original
                Text(plan.item.original)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(nil)

                // 🟢 finalName
                Text(plan.item.finalName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(
                        plan.item.original == plan.item.finalName
                        ? .primary
                        : AppTheme.colors.accent
                    )
                    .lineLimit(nil)
            }

            Spacer()
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
