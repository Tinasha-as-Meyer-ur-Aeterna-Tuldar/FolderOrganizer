// Domain/Rename/RenameItemBuilder.swift
//
// URL から RenameItem を生成する責務
// - NameNormalizer を使用
// - Issue 判定
// - v0.3 最終設計（id 追加対応）
//

import Foundation

final class RenameItemBuilder {

    // MARK: - Built Result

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

        // ===== Issue 判定 =====
        let issues = TextClassifier.detectIssues(from: normalizedName)

        // ===== Domain モデル生成 =====
        let item = RenameItem(
            id: UUID(),                    // ← 追加（超重要）
            original: originalName,
            normalized: normalizedName,
            editedName: nil,
            source: .auto,
            issues: issues
        )

        return Built(
            item: item,
            normalizedName: normalizedName
        )
    }
}
