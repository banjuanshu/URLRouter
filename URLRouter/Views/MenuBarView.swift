//
//  MenuBarView.swift
//  URLRouter
//

import AppKit
import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject private var routingService: URLRoutingService
    @EnvironmentObject private var settingsStore: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            StatusBadge(
                text: settingsStore.settings.isRoutingPaused ? "Paused" : "Running",
                systemImage: settingsStore.settings.isRoutingPaused ? "pause.circle.fill" : "checkmark.circle.fill",
                color: settingsStore.settings.isRoutingPaused ? .orange : .green
            )

            Text(defaultHandlerSummary)
            Text("Host: \(short(routingService.latestResult.host))")
            Text("Browser: \(short(routingService.latestResult.targetBrowserName))")
            Text("Result: \(routingService.latestResult.status.rawValue)")

            Divider()

            Button("Open Settings") { openSettingsWindow() }
            Button("Recheck Default Handler") { routingService.refreshDefaultBrowserStatus() }
            Button(settingsStore.settings.isRoutingPaused ? "Resume Routing" : "Pause Routing") {
                settingsStore.update { $0.isRoutingPaused.toggle() }
            }

            Divider()

            Button("Quit") { NSApp.terminate(nil) }
        }
        .padding(.vertical, 4)
    }

    private var defaultHandlerSummary: String {
        let status = routingService.defaultBrowserStatus
        return "HTTP \(status.isHTTPHandled ? "✓" : "–")  HTTPS \(status.isHTTPSHandled ? "✓" : "–")"
    }

    private func openSettingsWindow() {
        SettingsWindowPresenter.shared.show()
    }

    private func short(_ text: String) -> String {
        text.count > 28 ? "\(text.prefix(25))..." : text
    }
}
