// FolderOrganizer/App/AppTheme.swift
//
// アプリ全体の色・スタイル定義
// ・Issue 可視化用の色を追加
//

import SwiftUI

enum AppTheme {

    enum colors {

        // 既存色（※他にも定義があればそのまま残す）
        static let primaryText = Color.primary
        static let secondaryText = Color.secondary

        /// 変更済み・強調表示用
        static let accent = Color.accentColor

        // MARK: - Selection

        /// List 選択行の背景
        static let selectionBackground = Color.accentColor.opacity(0.18)

        // MARK: - Diff (既存があればそのまま)

        static let diffInsert = Color.green
        static let diffDelete = Color.red
        static let diffReplace = Color.orange
        static let diffSpace = Color.gray.opacity(0.4)

        // MARK: - Issue Colors（v0.2）

        /// RenameIssue.warning 用（目立ちすぎない注意色）
        static let issueWarning = Color.yellow.opacity(0.85)

        /// RenameIssue.error 用（明確な警告色）
        static let issueError = Color.red
        
        // editorBackground
        static let editorBackground = Color(nsColor: .textBackgroundColor)

        // overlayBackground
        static let overlayBackground = Color(nsColor: .windowBackgroundColor)
    }
}
