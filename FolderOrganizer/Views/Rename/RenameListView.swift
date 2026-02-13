// FolderOrganizer/Views/Rename/RenameListView.swift
//
// Rename 一覧（選択 / ダブルクリック編集 / Enterで編集開始）
// ・Finder 風 List(selection:)
// ・overlay が閉じたら必ず List にフォーカスを戻す
//

import SwiftUI

struct RenameListView: View {

    // MARK: - Inputs

    @Binding var plans: [RenamePlan]

    // MARK: - Selection / Focus

    @State private var selectedPlanID: RenamePlan.ID?
    @State private var editingPlan: RenamePlan?

    @FocusState private var isListFocused: Bool

    // MARK: - Body

    var body: some View {
        ZStack {

            listContent

            // ===== 編集オーバーレイ =====
            if let editingPlan {

                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        closeOverlayAndRestoreFocus()
                    }

                EditModeOverlayView(
                    viewModel: EditModeViewModel(
                        originalName: editingPlan.item.original,
                        normalizedName: editingPlan.item.normalized,
                        initialEditingText: editingPlan.item.finalName
                    ),
                    onCommit: { result in
                        applyEditResult(result, to: editingPlan)
                        closeOverlayAndRestoreFocus()
                    },
                    onCancel: {
                        closeOverlayAndRestoreFocus()
                    }
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(16)
        .onAppear {
            if selectedPlanID == nil {
                selectedPlanID = plans.first?.id
            }
            DispatchQueue.main.async {
                isListFocused = true
            }
        }
        .onChange(of: editingPlan) { _, newValue in
            if newValue == nil {
                DispatchQueue.main.async {
                    isListFocused = true
                }
            }
        }
        .onKeyDown(isEnabled: editingPlan == nil && isListFocused) { event in
            return handleKeyDown(event)
        }
    }

    // MARK: - List

    private var listContent: some View {
        List(selection: $selectedPlanID) {
            ForEach(plans) { plan in
                RenameRowView(
                    plan: plan,
                    isSelected: selectedPlanID == plan.id
                )
                .tag(plan.id)
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedPlanID = plan.id
                }
                .simultaneousGesture(
                    TapGesture(count: 2).onEnded {
                        selectedPlanID = plan.id
                        openEditMode(for: plan)
                    }
                )
            }
        }
        .listStyle(.plain)
        .focusable()
        .focused($isListFocused)
    }

    // MARK: - Key Handling

    private func handleKeyDown(_ event: NSEvent) -> Bool {

        // Return / Enter
        if event.modifierFlags.intersection(.deviceIndependentFlagsMask).isEmpty {
            if event.keyCode == 36 || event.keyCode == 76 {
                startEditingFromSelection()
                return true
            }
        }

        return false
    }

    // MARK: - Edit Flow

    private func startEditingFromSelection() {
        guard editingPlan == nil else { return }
        guard let id = selectedPlanID else { return }
        guard let plan = plans.first(where: { $0.id == id }) else { return }

        openEditMode(for: plan)
    }

    private func openEditMode(for plan: RenamePlan) {
        editingPlan = plan
        isListFocused = false
    }

    private func closeOverlayAndRestoreFocus() {
        editingPlan = nil
        DispatchQueue.main.async {
            isListFocused = true
        }
    }

    // MARK: - Apply Edit Result

    private func applyEditResult(
        _ result: EditModeResult,
        to plan: RenamePlan
    ) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else {
            return
        }

        switch result.sourceState {

        case .none:
            // 🔥 元の名前に完全に戻す
            plans[index] = plan.clearingEditedName()

        case .normalized:
            // 正規化状態に戻す
            plans[index] = plan.clearingEditedName()

        case .edited:
            // 手動編集
            plans[index] = plan.updatingFinalName(result.finalName)
        }
    }
}
