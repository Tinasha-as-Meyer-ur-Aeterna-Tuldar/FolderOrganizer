// FolderOrganizer/Domain/Plan/RenameItem.swift
//
// 1行ぶんのリネーム対象
// - original: 元のファイル名
// - normalized: 自動正規化候補（Phase 1/2 の結果）
// - editedName: ユーザー編集後の名前（未編集なら nil）
// - finalName: 実際に使われる最終名（editedName ?? normalized）
//

import Foundation

struct RenameItem: Identifiable, Hashable, Codable {

    // MARK: - Identity
    let id: UUID

    // MARK: - Names
    let original: String
    let normalized: String
    let editedName: String?

    // MARK: - Meta
    var source: RenameItemSource
    var issues: Set<RenameIssue>

    // MARK: - Computed

    /// 実際に使われる名前
    var finalName: String {
        editedName ?? normalized
    }

    // MARK: - Init
    init(
        id: UUID = UUID(),
        original: String,
        normalized: String? = nil,
        editedName: String? = nil,
        source: RenameItemSource = .auto,
        issues: Set<RenameIssue> = []
    ) {
        self.id = id
        self.original = original
        self.normalized = normalized ?? original
        self.editedName = editedName
        self.source = source
        self.issues = issues
    }
}

// MARK: - Immutable Update API
extension RenameItem {

    /// ユーザー編集による最終名更新
    /// - editedName を更新し、source を manual にする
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

    /// 自動正規化の結果を更新（Phase 1/2 用）
    /// - editedName は維持（ユーザー編集があればそちらが final を決めるため）
    /// - source は維持（manual のままでもOK：ユーザー編集が優先されるため）
    func updatingNormalized(_ newName: String) -> RenameItem {
        RenameItem(
            id: self.id,
            original: self.original,
            normalized: newName,
            editedName: self.editedName,
            source: self.source,
            issues: self.issues
        )
    }

    /// 「正規化のみ採用」＝ editedName を消して、source を auto に戻す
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

    /// 「元の名前に戻す」＝ normalized も original に戻し、editedName も消す
    func revertingToOriginal() -> RenameItem {
        RenameItem(
            id: self.id,
            original: self.original,
            normalized: self.original,
            editedName: nil,
            source: .auto,
            issues: self.issues
        )
    }
}
