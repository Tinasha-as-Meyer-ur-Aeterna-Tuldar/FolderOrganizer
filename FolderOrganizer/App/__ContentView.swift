// App/__ContentView.swift
//
//  FolderOrganizer
//
//  旧検証用 ContentView（参照用に残す）
//  - 🔥 重要：このファイルは ContentView を定義しない（再定義エラー防止）
//  - 参照用の __ContentViewReference として残すだけ
//

import SwiftUI

struct __ContentViewReference: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("__ContentView.swift は参照用です")
                .font(.headline)

            Text("このファイルはビルド対象でもOKですが、ContentView は定義しません。")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
