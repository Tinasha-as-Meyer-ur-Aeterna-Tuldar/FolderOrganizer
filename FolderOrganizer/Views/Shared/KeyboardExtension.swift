// FolderOrganizer/Infrastructure/Keyboard/KeyboardExtension.swift
//
// macOS 専用：SwiftUI View に KeyDown を渡す
// - NSEvent.addLocalMonitorForEvents で確実に拾う
// - Overlay 表示中は isEnabled=false で無効化できる
//

import SwiftUI
import AppKit

extension View {

    /// macOS 専用：KeyDown を受け取る
    func onKeyDown(
        isEnabled: Bool = true,
        handler: @escaping (NSEvent) -> Void
    ) -> some View {
        modifier(KeyDownModifier(isEnabled: isEnabled, handler: handler))
    }
}

private struct KeyDownModifier: ViewModifier {

    let isEnabled: Bool
    let handler: (NSEvent) -> Void

    @State private var monitor: Any?

    func body(content: Content) -> some View {
        content
            .onAppear {
                guard monitor == nil else { return }
                monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { event in
                    guard isEnabled else { return event }
                    handler(event)
                    return event
                }
            }
            .onDisappear {
                if let monitor {
                    NSEvent.removeMonitor(monitor)
                    self.monitor = nil
                }
            }
    }
}
