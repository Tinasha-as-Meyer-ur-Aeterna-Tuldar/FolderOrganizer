// Domain/Rename/RenameItemBuilder.swift
//
// URL から RenameItem を生成する Builder
// - original / normalized をここで確定させる
// - Domain（RenameItem）は「完成形」だけを受け取る
//

import Foundation

final class RenameItemBuilder {

    // MARK: - Result Model（Browse / Preview 用）

    struct Built: Identifiable, Hashable {
        let id: UUID
        let item: RenameItem
        let normalizedName: String

        init(item: RenameItem, normalizedName: String) {
            self.id = item.id
            self.item = item
            self.normalizedName = normalizedName
        }
    }

    // MARK: - Public

    func build(from url: URL) -> Built? {

        let originalName = url.lastPathComponent
        guard !originalName.isEmpty else {
            return nil
        }

        // ===== 正規化 =====
        let normalizedResult = NameNormalizer.normalize(originalName)
        let normalizedName = normalizedResult.normalized

        // ===== issue 検出（正規化後文字列に対して行う）=====
        let issues = TextClassifier.detectIssues(from: normalizedName)

        // ===== Domain モデル生成（v0.3 最終形）=====
        let item = RenameItem(
            original: originalName,
            normalized: normalizedName,
            editedName: nil,
            source: .auto,
            issues: issues
        )

        return Built(item: item, normalizedName: normalizedName)
    }
}
