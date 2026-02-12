// Views/App/ContentView.swift
//
//  FolderOrganizer
//
//  アプリのメイン画面（設計型 Rename に戻した版）
//  - フォルダ選択 → FolderTreeBuilder でツリー構築
//  - Root直下（タイトル）とその直下（巻）だけを RenamePlan に変換して一覧表示
//  - 編集は RenamePlan 上に反映（実ファイルはまだ rename しない）
//  - 編集確定後も一覧の位置がズレない（再読み込み・並び替えなし）
//

import SwiftUI
import AppKit

struct ContentView: View {

    // MARK: - State

    @State private var rootURL: URL?
    @State private var rootNode: FolderNode?

    /// 設計型 Rename の編集対象（編集結果はここに保持される）
    @State private var plans: [RenamePlan] = []

    /// 「同じフォルダを選び直した」などで完全再生成したいとき用
    @State private var refreshToken: UUID = UUID()

    /// エラー表示（簡易）
    @State private var errorMessage: String?

    // MARK: - Dependencies

    private let treeBuilder = FolderTreeBuilder()
    private let itemBuilder = RenameItemBuilder()

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            header

            Divider()

            content
        }
        .frame(minWidth: 900, minHeight: 600)
        .alert("読み込みエラー", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {

            Button("フォルダを選択") {
                selectFolder()
            }

            if let rootURL {
                Text(rootURL.path)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            } else {
                Text("フォルダが選択されていません")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("再読み込み") {
                reload()
            }
            .disabled(rootURL == nil)
        }
        .padding()
    }

    // MARK: - Content

    private var content: some View {
        Group {
            if rootURL == nil {
                VStack(alignment: .leading, spacing: 10) {
                    Text("フォルダを選択してください")
                        .font(.headline)
                    Text("Root直下（タイトル）と、その直下（巻）を編集対象として一覧化します。")
                        .foregroundStyle(.secondary)
                }
                .padding()
            } else {
                RenameListView(plans: $plans)
                    .id(refreshToken) // 再読み込み時に選択状態なども綺麗にリセットしたいので
            }
        }
    }

    // MARK: - Folder Selection

    private func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            rootURL = url
            reload()
        }
    }

    // MARK: - Reload

    private func reload() {
        guard let rootURL else { return }

        do {
            let node = try treeBuilder.buildTree(from: rootURL)
            rootNode = node

            // 🔥 設計型 RenamePlan に変換（Root直下＝タイトル、深さ2＝巻）
            plans = buildPlans(from: node)

            // 「再読み込み」時は、UI状態も含めてキレイに作り直す
            refreshToken = UUID()

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Plan Build

    /// Root(0) / タイトル(1) / 巻(2) を対象として RenamePlan を作る
    private func buildPlans(from root: FolderNode) -> [RenamePlan] {
        var results: [RenamePlan] = []
        results.reserveCapacity(512)

        func walk(_ node: FolderNode, depth: Int) {
            // depth 0 は root 自身なのでスキップ
            if depth == 1 || depth == 2 {
                if let built = itemBuilder.build(from: node.url) {
                    let plan = RenamePlan(
                        originalURL: node.url,
                        targetParentURL: node.url.deletingLastPathComponent(),
                        item: built.item
                    )
                    results.append(plan)
                }
            }

            // 深さ2までで十分（それより深い＝画像階層などは今回の対象外）
            guard depth < 2 else { return }

            for child in node.children ?? [] {
                walk(child, depth: depth + 1)
            }
        }

        walk(root, depth: 0)
        return results
    }
}

#Preview {
    ContentView()
}
