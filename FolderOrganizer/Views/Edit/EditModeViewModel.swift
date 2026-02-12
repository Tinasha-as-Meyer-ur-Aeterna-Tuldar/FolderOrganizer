// FolderOrganizer/ViewModels/Edit/EditModeViewModel.swift
//
// Edit Mode の状態管理
// - originalName / normalizedName / editingText を管理
// - dirty 判定
// - 結果（none / normalized / edited）を生成
//

import Foundation

final class EditModeViewModel: ObservableObject {

    // MARK: - Input

    let originalName: String
    let normalizedName: String

    // MARK: - State

    @Published var editingText: String

    // MARK: - Init

    init(
        originalName: String,
        normalizedName: String,
        initialEditingText: String
    ) {
        self.originalName = originalName
        self.normalizedName = normalizedName
        self.editingText = initialEditingText
    }

    // MARK: - Derived

    /// “手動で編集されています” を出すか（＝normalized と一致していない）
    var isManualEdited: Bool {
        editingText != normalizedName
    }

    /// ラベルの領域を固定したいので、文字がない場合も " " を返す
    var statusLabelText: String {
        isManualEdited ? "手動で編集されています" : " "
    }

    // MARK: - Actions

    /// 取り消し（元の名前に戻す）
    func resetToOriginal() {
        editingText = originalName
    }

    // MARK: - Result

    /// ✅ ここが “正”。buildResult() ではなく makeResult()
    func makeResult() -> EditModeResult {

        // 1) 何も採用しない（完全に original に戻す）
        if editingText == originalName {
            return EditModeResult(sourceState: .none, finalName: originalName)
        }

        // 2) 正規化のみ採用（editingText が normalized と同一）
        if editingText == normalizedName {
            return EditModeResult(sourceState: .normalized, finalName: normalizedName)
        }

        // 3) ユーザー編集
        return EditModeResult(sourceState: .edited, finalName: editingText)
    }
}

// MARK: - Result Types

struct EditModeResult: Equatable {

    enum SourceState: Equatable {
        case none
        case normalized
        case edited
    }

    let sourceState: SourceState
    let finalName: String
}
