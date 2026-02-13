// FolderOrganizer/Views/Rename/RenameListView.swift
//
// Rename 一覧（選択 / ダブルクリック編集 / Enter で編集開始）
// - List(selection:) を使用
// - Finder 風に「List がフォーカスの時だけ」Enter で編集開始
// - overlay を閉じたら必ず List にフォーカスを戻す
//

import SwiftUI

struct RenameListView: View {

    // MARK: - Inputs

    @Binding private var plans: [RenamePlan]

    // MARK: - Selection / Focus

    @State private var selectedPlanID: RenamePlan.ID?
    @FocusState private var isListFocused: Bool

    // MARK: - Edit Overlay

    @State private var editingPlan: RenamePlan?

    // MARK: - Init

    init(plans: Binding<[RenamePlan]>) {
        self._plans = plans
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            listContent

            if let editingPlan {
                EditModeOverlayView(
                    viewModel: EditModeViewModel(
                        originalName: editingPlan.item.original,
                        normalizedName: editingPlan.item.finalName,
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
        // ✅ 初期選択＋初期フォーカス（Finder風）
        .onAppear {
            if selectedPlanID == nil {
                selectedPlanID = plans.first?.id
            }

            DispatchQueue.main.async {
                isListFocused = true
            }
        }
        // ✅ overlay が閉じたら必ず List に戻す
        .onChange(of: editingPlan) { _, newValue in
            if newValue == nil {
                DispatchQueue.main.async {
                    isListFocused = true
                }
            }
        }
        // ✅ Enter 編集開始（方式A：keyDown監視）
        .onKeyDown(isEnabled: editingPlan == nil && isListFocused) { event in
            return handleKeyDown(event)
        }
        // ✅ Enter 編集開始（方式B：保険の keyboardShortcut）
        // overlay 中は存在させない（＝編集確定 Enter を奪わない）
        .overlay(alignment: .topLeading) {
            if editingPlan == nil {
                Button("") {
                    // List がフォーカスの時だけ反応
                    guard isListFocused else { return }
                    startEditingFromSelection()
                }
                .keyboardShortcut(.return, modifiers: [])
                .buttonStyle(.plain)
                .frame(width: 0, height: 0)
                .opacity(0.0001)
                .accessibilityHidden(true)
            }
        }
        // ✅ もし Notification 方式を使いたい場合の受け口（残してOK）
        .onReceive(NotificationCenter.default.publisher(for: .startEditingFromReturn)) { _ in
            guard editingPlan == nil else { return }
            startEditingFromSelection()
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

                // ✅ クリックで選択が安定しない環境対策（List(selection:) が死ぬ環境がある）
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedPlanID = plan.id
                }

                // ✅ ダブルクリックで編集（先に選択を確定）
                .simultaneousGesture(
                    TapGesture(count: 2).onEnded {
                        selectedPlanID = plan.id
                        openEditMode(for: plan)
                    }
                )
            }
        }
        // ✅ Finder 風：List 自体にフォーカスを当てる（超重要）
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

    // MARK: - Edit Control

    private func startEditingFromSelection() {
        guard editingPlan == nil else { return }
        guard let id = selectedPlanID else { return }
        guard let plan = plans.first(where: { $0.id == id }) else { return }
        openEditMode(for: plan)
    }

    private func openEditMode(for plan: RenamePlan) {
        editingPlan = plan
        // List 側の Enter を止める（overlay に Enter を渡す）
        isListFocused = false
    }

    private func closeOverlayAndRestoreFocus() {
        editingPlan = nil
        DispatchQueue.main.async {
            isListFocused = true
        }
    }

    // MARK: - Apply Edit Result

    private func applyEditResult(_ result: EditModeResult, to plan: RenamePlan) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else {
            return
        }
        plans[index] = plan.updatingFinalName(result.finalName)
    }
}
