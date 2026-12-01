//
//  URLRouterApp.swift
//  URLRouter
//

import AppKit
import SwiftUI

@main
struct URLRouterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    private let routingService = URLRoutingService.shared
    private let ruleStore = RuleStore.shared
    private let settingsStore = SettingsStore.shared
    private let browserScanner = BrowserScanner.shared

    var body: some Scene {
        Settings {
            EmptyView()
        }
        .commands {
            CommandGroup(replacing: .appSettings) {}
        }
    }
}
