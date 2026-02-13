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
        item.original
    }

    var normalizedName: String {
        item.normalized
    }

    var currentFinalName: String {
        item.finalName
    }
}

// MARK: - Immutable Update API（List 側で plan を安全に差し替える）
extension RenamePlan {

    /// 手動編集を採用
    func updatingFinalName(_ newName: String) -> RenamePlan {
        RenamePlan(
            id: self.id,
            originalURL: self.originalURL,
            targetParentURL: self.targetParentURL,
            item: self.item.updatingFinalName(newName)
        )
    }

    /// 正規化へ戻す
    func clearingEditedName() -> RenamePlan {
        RenamePlan(
            id: self.id,
            originalURL: self.originalURL,
            targetParentURL: self.targetParentURL,
            item: self.item.clearingEditedNameKeepingNormalized()
        )
    }

    /// 完全に元の名前へ戻す（normalizedも無視）
       func resetToOriginal() -> RenamePlan {
           RenamePlan(
               id: self.id,
               originalURL: self.originalURL,
               targetParentURL: self.targetParentURL,
               item: RenameItem(
                   id: self.item.id,
                   original: self.item.original,
                   normalized: self.item.original,
                   editedName: nil,
                   source: .manual,
                   issues: self.item.issues
               )
           )
       }
   }
