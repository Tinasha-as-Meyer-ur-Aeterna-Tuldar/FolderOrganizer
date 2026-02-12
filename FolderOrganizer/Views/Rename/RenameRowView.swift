//
//  Views/Rename/RenameRowView.swift
//
//  RenamePlan 1行表示
//  ・finalName 表示
//  ・変更がある場合はアクセント表示
//  ・クリックで編集開始通知
//

import SwiftUI

struct RenameRowView: View {

    // MARK: - Inputs

    let plan: RenamePlan
    let isSelected: Bool
    let onOpenEdit: () -> Void

    // MARK: - Body

    var body: some View {
        HStack {

            VStack(alignment: .leading, spacing: 4) {

                // 🔵 original
                Text(plan.item.original)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)

                // 🟢 finalName
                Text(plan.item.finalName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(
                        plan.item.original == plan.item.finalName
                        ? .primary
                        : AppTheme.colors.accent
                    )
            }

            Spacer()
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture {
            onOpenEdit()
        }
        .background(
            isSelected
            ? AppTheme.colors.selectionBackground
            : Color.clear
        )
    }
}
