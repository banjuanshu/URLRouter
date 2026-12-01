//
//  AppDelegate.swift
//  URLRouter
//  https://www.baidu.com
//  https://www.apple.com
//

import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let routingService = URLRoutingService.shared
    private var statusBarController: StatusBarController?

    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusBarController = StatusBarController()
        observeWorkspacePowerEvents()
        routingService.refreshDefaultBrowserStatusSilently()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        routingService.refreshDefaultBrowserStatusSilently()
        SettingsWindowPresenter.shared.returnToBackgroundIfSettingsHidden()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        SettingsWindowPresenter.shared.show()
        return false
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            routingService.route(url)
        }
        SettingsWindowPresenter.shared.returnToBackgroundIfSettingsHidden()
    }

    private func observeWorkspacePowerEvents() {
        let notificationCenter = NSWorkspace.shared.notificationCenter
        notificationCenter.addObserver(self, selector: #selector(handleSystemResume), name: NSWorkspace.didWakeNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(handleSystemResume), name: NSWorkspace.screensDidWakeNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(handleSystemResume), name: NSWorkspace.sessionDidBecomeActiveNotification, object: nil)
    }

    @objc private func handleSystemResume() {
        routingService.refreshDefaultBrowserStatusSilently()
        SettingsWindowPresenter.shared.returnToBackgroundIfSettingsHidden()
    }
}
