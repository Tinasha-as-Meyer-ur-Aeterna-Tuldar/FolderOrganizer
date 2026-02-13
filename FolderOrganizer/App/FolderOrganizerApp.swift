// FolderOrganizer/FolderOrganizerApp.swift
//
// App エントリポイント
// - Enter の keyboardShortcut を App 全体に割り当てるのは危険（編集確定を奪う）
// - Enter 編集開始は RenameListView 側で「List がフォーカスの時だけ」拾う
//

import SwiftUI

@main
struct FolderOrganizerApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
