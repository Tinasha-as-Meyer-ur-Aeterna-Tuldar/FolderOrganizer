//
//  Views/Rename/RenameListView.swift
//
//  RenamePlan 一覧表示 + 編集 Overlay 管理
//

import SwiftUI

struct RenameListView: View {

    // MARK: - State

    @Binding var plans: [RenamePlan]

    @State private var selectedPlanID: UUID?
    @State private var editingPlan: RenamePlan?

    @FocusState private var isListFocused: Bool

    // MARK: - Init

    init(plans: Binding<[RenamePlan]>) {
        self._plans = plans
    }

    // MARK: - Body

    var body: some View {
        ZStack {

            List(selection: $selectedPlanID) {
                ForEach(plans) { plan in
                    RenameRowView(
                        plan: plan,
                        isSelected: selectedPlanID == plan.id,
                        onOpenEdit: {
                            openEditMode(for: plan)
                        }
                    )
                    .tag(plan.id)
                }
            }
            .focused($isListFocused)
            .onAppear {
                if selectedPlanID == nil,
                   let first = plans.first {
                    selectedPlanID = first.id
                }
                isListFocused = true
            }

            // 🔥 編集 Overlay
            if let plan = editingPlan {
                EditModeOverlayView(
                    viewModel: EditModeViewModel(
                        originalName: plan.item.original,
                        normalizedName: plan.item.normalized,
                        initialEditingText: plan.item.finalName
                    ),
                    onCommit: { result in
                        applyEditResult(result, to: plan)
                        closeOverlayAndRestoreFocus()
                    },
                    onCancel: {
                        closeOverlayAndRestoreFocus()
                    }
                )
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Edit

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

    // MARK: - Apply Edit

    private func applyEditResult(_ result: EditModeResult, to plan: RenamePlan) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else {
            return
        }

        // 🔥 設計に忠実に：finalName だけ更新
        let updated = plans[index].updatingFinalName(result.finalName)
        plans[index] = updated
    }
}
