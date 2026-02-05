// FolderOrganizer/Views/Rename/RenameListView.swift
//
// Rename 一覧（編集用 / Finder 風）
// - List(selection:) で選択（青ハイライト）
// - ↑↓ で移動（List 標準 + local monitor）
// - Enter / ダブルクリックで Edit Mode
// - Overlay 表示中は一覧操作不可（hit testing 無効）
// - Overlay 終了後は List にフォーカス復帰（薄青→青へ）
// - 変更なしは 1 行表示、変更ありは 2 行表示
//

import SwiftUI
import AppKit

struct RenameListView: View {

    @State private var plans: [RenamePlan]
    @State private var selection: Int? = nil
    @State private var editingPlan: RenamePlan? = nil

    @FocusState private var isListFocused: Bool

    init(plans: [RenamePlan]) {
        _plans = State(initialValue: plans)
        _selection = State(initialValue: plans.isEmpty ? nil : 0)
    }

    var body: some View {
        ZStack {
            listBody
                .opacity(editingPlan == nil ? 1.0 : 0.25) // ✅ 編集中は薄くして誤認識を減らす
                .blur(radius: editingPlan == nil ? 0 : 0.5)
                .allowsHitTesting(editingPlan == nil)
                .disabled(editingPlan != nil)

            if let plan = editingPlan {
                // Edit 初期値：再編集でリセットしない（editedName を優先）
                let originalName = plan.originalName
                let normalizedName = plan.item.normalized
                let initialText = plan.item.editedName ?? normalizedName

                EditModeOverlayView(
                    viewModel: EditModeViewModel(
                        originalName: originalName,
                        normalizedName: normalizedName,
                        initialEditingText: initialText
                    ),
                    onCommit: { result in
                        applyEditResult(result, to: plan)
                        closeOverlayAndRestoreFocus()
                    },
                    onCancel: {
                        closeOverlayAndRestoreFocus()
                    }
                )
                .zIndex(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            if selection == nil, !plans.isEmpty { selection = 0 }
            DispatchQueue.main.async { isListFocused = true }
        }
        .onKeyDown(isEnabled: editingPlan == nil) { event in
            handleKeyDown(event)
        }
    }

    // MARK: - List Body

    private var listBody: some View {
        List(selection: $selection) {
            ForEach(plans.indices, id: \.self) { index in
                RenameRowView(
                    plan: plans[index],
                    isSelected: selection == index
                )
                .tag(index)
                .listRowInsets(EdgeInsets())            // ✅ 選択を行全体に（Finder 風）
                .contentShape(Rectangle())              // ✅ 行全体クリック
                .onTapGesture {
                    selection = index
                }
                .onTapGesture(count: 2) {
                    selection = index
                    openEditMode(for: index)
                }
            }
        }
        .listStyle(.plain)
        .focused($isListFocused)
    }

    // MARK: - Keyboard

    private func handleKeyDown(_ event: NSEvent) {

        // TextView 編集中は触らない（安全弁）
        if NSApp.keyWindow?.firstResponder is NSTextView {
            return
        }

        switch event.keyCode {

        case 36, 76: // Enter / Keypad Enter
            if let index = selection {
                openEditMode(for: index)
            }

        default:
            break
        }
    }

    // MARK: - Actions

    private func openEditMode(for index: Int) {
        guard plans.indices.contains(index) else { return }
        editingPlan = plans[index]
        isListFocused = false
    }

    private func closeOverlayAndRestoreFocus() {
        editingPlan = nil
        DispatchQueue.main.async {
            isListFocused = true
        }
    }

    // MARK: - Apply

    private func applyEditResult(
        _ result: EditModeResult,
        to plan: RenamePlan
    ) {
        guard let index = plans.firstIndex(of: plan) else { return }

        switch result.sourceState {

        case .none:
            // original へ完全回帰（正規化も否定）
            plans[index] = plan.revertingToOriginal()

        case .normalized:
            // 正規化のみ採用（edited を消す）
            plans[index] = plan.clearingEditedName()

        case .edited:
            // 手動編集採用
            plans[index] = plan.updatingFinalName(result.finalName)
        }
    }
}
