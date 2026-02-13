// FolderOrganizer/Views/Shared/KeyboardExtension.swift
//
// SwiftUI View で macOS の keyDown を拾うユーティリティ。
// - NSEvent.addLocalMonitorForEvents で .keyDown を監視
// - handler が true を返したらイベントを握りつぶす（nil を返す）
// - isEnabled を false にすると monitor を外す
//
// 併せて Enter 編集開始通知の Notification.Name もここに集約
//

import SwiftUI
import AppKit

extension View {

    /// KeyDown を拾う（macOS）
    /// - Parameters:
    ///   - isEnabled: false のときは何もしない
    ///   - handler: keyDown を処理したら true（イベントを消す）、未処理なら false（イベントを流す）
    func onKeyDown(
        isEnabled: Bool = true,
        handler: @escaping (NSEvent) -> Bool
    ) -> some View {
        modifier(KeyDownMonitorModifier(isEnabled: isEnabled, handler: handler))
    }
}

private struct KeyDownMonitorModifier: ViewModifier {

    let isEnabled: Bool
    let handler: (NSEvent) -> Bool

    @State private var monitor: Any?

    func body(content: Content) -> some View {
        content
            .onAppear {
                installIfNeeded()
            }
            .onDisappear {
                removeMonitor()
            }
            // macOS 14 以降の onChange シグネチャ
            .onChange(of: isEnabled) { _, _ in
                if isEnabled {
                    installIfNeeded()
                } else {
                    removeMonitor()
                }
            }
    }

    private func installIfNeeded() {
        guard isEnabled else { return }
        guard monitor == nil else { return }

        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // handler が true → イベントを消す
            if handler(event) {
                return nil
            }
            return event
        }
    }

    private func removeMonitor() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
    }
}

// MARK: - Notification Name

extension Notification.Name {
    static let startEditingFromReturn =
        Notification.Name("startEditingFromReturn")
}
