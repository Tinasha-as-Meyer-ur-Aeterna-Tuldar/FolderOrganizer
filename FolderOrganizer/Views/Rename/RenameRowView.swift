// FolderOrganizer/Views/Rename/RenameRowView.swift
//
// Rename 一覧の 1 行表示（Finder 風）
// - 変更なし：1行（original のみ）
// - 変更あり：2行（original → final）
// - 行全体クリック可能（contentShape + maxWidth infinity）
// - 余白は Row 内 padding で確保（選択ハイライトは行全体）
//

import SwiftUI

struct RenameRowView: View {

    let plan: RenamePlan
    let isSelected: Bool

    private let horizontalPadding: CGFloat = 26

    var body: some View {
        VStack(alignment: .leading, spacing: plan.isNoChange ? 0 : 2) {

            if plan.isNoChange {
                Text(plan.originalName)
                    .foregroundStyle(.primary)
            } else {
                Text(plan.originalName)
                    .foregroundStyle(.secondary)

                Text(plan.item.finalName)
                    .foregroundStyle(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)     // ✅ 行全体（横）
        .padding(.vertical, 8)
        .padding(.horizontal, horizontalPadding)              // ✅ 文字だけ余白
        .contentShape(Rectangle())                            // ✅ 行全体をヒット領域に
    }
}
