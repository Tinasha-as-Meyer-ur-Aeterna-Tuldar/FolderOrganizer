// Domain/Rename/RenameItem.swift
//
// Rename対象1件のデータモデル
// - original : 実ファイル名（不変）
// - normalized : 正規化結果（不変）
// - editedName : 手動編集値（可変）
// - finalName : 実際に使われる名前（edited ?? normalized）
//

import Foundation

struct RenameItem: Identifiable, Hashable, Codable {

    // MARK: - Identity

    let id: UUID

    // MARK: - Immutable

    let original: String
    let normalized: String

    // MARK: - Mutable (User Edit)

    var editedName: String?

    // MARK: - Metadata

    let source: RenameItemSource
    let issues: Set<RenameIssue>

    // MARK: - Computed

    /// 実際に使用される最終名
    var finalName: String {
        editedName ?? normalized
    }

    /// 手動編集されているか
    var isEdited: Bool {
        editedName != nil
    }

    // MARK: - Update API

    /// 手動編集を適用
    func updatingFinalName(_ newName: String) -> RenameItem {
        RenameItem(
            id: self.id,
            original: self.original,
            normalized: self.normalized,
            editedName: newName,
            source: .manual,
            issues: self.issues
        )
    }

    /// 手動編集をクリア（normalizedに戻す）
    func clearingEditedNameKeepingNormalized() -> RenameItem {
        RenameItem(
            id: self.id,
            original: self.original,
            normalized: self.normalized,
            editedName: nil,
            source: .auto,
            issues: self.issues
        )
    }
}
