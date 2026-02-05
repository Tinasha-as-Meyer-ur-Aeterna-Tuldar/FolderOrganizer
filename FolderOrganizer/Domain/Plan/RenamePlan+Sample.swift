// FolderOrganizer/Domain/Plan/RenamePlan+Sample.swift
//
// テスト用 RenamePlan サンプル生成
// - UI の動線確認（一覧 → Enter → Edit Overlay）に使う
//

import Foundation

extension RenamePlan {

    static func samplePlans() -> [RenamePlan] {

        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("FolderOrganizer-Sample", isDirectory: true)

        // ダミーの親フォルダ
        let targetParent = root.appendingPathComponent("Target", isDirectory: true)

        let names: [String] = [
            "[ABC(山田太郎)] すごい作品　第1巻",
            "【佐藤花子】 別の作品  2巻",
            "タイトル　サブタイトル　Vol.3",
            "  余分な  スペース   第04巻  "
        ]

        return names.enumerated().map { idx, name in
            let originalURL = root.appendingPathComponent("Original\(idx)", isDirectory: true)
                .appendingPathComponent(name, isDirectory: true)

            // Phase 1 未実装なので、normalized は仮で original と同じ（後でパイプラインに差し替える）
            let item = RenameItem(
                original: name,
                normalized: name,
                editedName: nil,
                source: .auto,
                issues: []
            )

            return RenamePlan(
                originalURL: originalURL,
                targetParentURL: targetParent,
                item: item
            )
        }
    }
}
