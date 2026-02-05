// FolderOrganizer/Domain/Plan/RenamePlan.swift
//
// 1件ぶんのリネーム計画
// - originalURL: 元の場所
// - targetParentURL: 移動先フォルダ
// - item.finalName: 最終ファイル名（edited ?? normalized）
//

import Foundation

struct RenamePlan: Identifiable, Hashable, Codable {

    // MARK: - Identity
    let id: UUID

    // MARK: - Paths
    let originalURL: URL
    let targetParentURL: URL

    // MARK: - Item
    let item: RenameItem

    // MARK: - Computed

    var finalURL: URL {
        targetParentURL.appendingPathComponent(item.finalName)
    }

    // MARK: - Init

    init(
        id: UUID = UUID(),
        originalURL: URL,
        targetParentURL: URL,
        item: RenameItem
    ) {
        self.id = id
        self.originalURL = originalURL
        self.targetParentURL = targetParentURL
        self.item = item
    }
}

// MARK: - View / Edit で使う補助プロパティ（struct の項目名は増やさない）
extension RenamePlan {

    var originalName: String {
        originalURL.lastPathComponent
    }

    var isChanged: Bool {
        originalName != item.finalName
    }

    /// 変更がない場合（1行表示用）
    var isNoChange: Bool {
        !isChanged
    }
}

// MARK: - Immutable Update API（List 側で plan を安全に差し替える）
extension RenamePlan {

    /// 手動編集を採用（source=manual）
    func updatingFinalName(_ newName: String) -> RenamePlan {
        RenamePlan(
            id: self.id,
            originalURL: self.originalURL,
            targetParentURL: self.targetParentURL,
            item: self.item.updatingFinalName(newName)
        )
    }

    /// 正規化のみ採用（editedName を消し、source=auto）
    func clearingEditedName() -> RenamePlan {
        RenamePlan(
            id: self.id,
            originalURL: self.originalURL,
            targetParentURL: self.targetParentURL,
            item: self.item.clearingEditedNameKeepingNormalized()
        )
    }

    /// 元の名前に完全回帰（normalized も original に戻す）
    func revertingToOriginal() -> RenamePlan {
        RenamePlan(
            id: self.id,
            originalURL: self.originalURL,
            targetParentURL: self.targetParentURL,
            item: self.item.revertingToOriginal()
        )
    }
}
