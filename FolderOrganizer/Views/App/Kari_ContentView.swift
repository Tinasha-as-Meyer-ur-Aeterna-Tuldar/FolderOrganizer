// FolderOrganizer/Views/App/ContentView.swift
//
// 動線確認用（暫定）
// - RenameListView のキーボード操作と Edit Overlay を確認するためのテスト画面
//

import SwiftUI

struct ContentView: View {

    var body: some View {
        RenameListView(plans: RenamePlan.samplePlans())
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ContentView()
}
