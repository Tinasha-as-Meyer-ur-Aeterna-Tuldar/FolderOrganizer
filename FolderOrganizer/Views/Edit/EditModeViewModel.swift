// Views/Edit/EditModeViewModel.swift
//
// 編集オーバーレイ専用 ViewModel
// ・normalized に戻す
// ・original に完全復帰する
// ・編集結果を sourceState 付きで返す
//

import Foundation

final class EditModeViewModel: ObservableObject {

    // MARK: - Immutable

    let originalName: String
    let normalizedName: String

    // MARK: - Editing

    @Published var editingText: String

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

    var isManualEdited: Bool {
        editingText != normalizedName
    }

    // MARK: - Result

    func makeResult() -> EditModeResult {

        if editingText == originalName {
            return EditModeResult(
                sourceState: .none,
                finalName: originalName
            )
        }

        if editingText == normalizedName {
            return EditModeResult(
                sourceState: .normalized,
                finalName: normalizedName
            )
        }

        return EditModeResult(
            sourceState: .edited,
            finalName: editingText
        )
    }

    // MARK: - Reset

    /// 正規化へ戻す
    func clearManualEdit() {
        editingText = normalizedName
    }

    /// 完全に元へ戻す
    func resetToOriginal() {
        editingText = originalName
    }
}

// MARK: - Result Type

struct EditModeResult: Equatable {

    enum SourceState: Equatable {
        case none
        case normalized
        case edited
    }

    let sourceState: SourceState
    let finalName: String
}
