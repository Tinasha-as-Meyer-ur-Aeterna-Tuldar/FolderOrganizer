// Views/Common/SpaceMarkerTextView.swift
//
// スペース（半角 / 全角）を可視化して表示する Text View
//

import SwiftUI

struct SpaceMarkerTextView: View {

    let text: String
    let fontSize: CGFloat

    private let spaceColor = Color.orange.opacity(0.45)

    var body: some View {
        Text(attributedString)
            .font(.system(size: fontSize, design: .monospaced))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var attributedString: AttributedString {
        var result = AttributedString()

        for ch in text {
            if ch == " " {
                var s = AttributedString("␣")
                s.foregroundColor = .red
                result.append(s)
            } else if ch == "　" {
                var s = AttributedString("□")
                s.foregroundColor = .red
                result.append(s)
            } else {
                result.append(AttributedString(String(ch)))
            }
        }

        return result
    }
}
