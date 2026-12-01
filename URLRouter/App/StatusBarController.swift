//
//  StatusBarController.swift
//  URLRouter
//

import AppKit
import Combine
import SwiftUI

@MainActor
final class StatusBarController: NSObject {
    private enum Metrics {
        static let statusItemLength: CGFloat = 18
        static let statusIconSize: CGFloat = 18
    }

    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private var cancellables = Set<AnyCancellable>()

    override init() {
        super.init()
        configurePopover()
        observeMenuBarVisibility()
        updateMenuBarVisibility(SettingsStore.shared.settings.showMenuBarIcon)
    }

    private func configureStatusItem() {
        guard let button = statusItem?.button else { return }
        button.image = statusIcon()
        button.imagePosition = .imageOnly
        button.imageScaling = .scaleProportionallyUpOrDown
        button.toolTip = "URLRouter"
        button.target = self
        button.action = #selector(togglePopover(_:))
    }

    private func observeMenuBarVisibility() {
        SettingsStore.shared.$settings
            .map(\.showMenuBarIcon)
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] isVisible in
                self?.updateMenuBarVisibility(isVisible)
            }
            .store(in: &cancellables)
    }

    private func updateMenuBarVisibility(_ isVisible: Bool) {
        if isVisible {
            if statusItem == nil {
                statusItem = NSStatusBar.system.statusItem(withLength: Metrics.statusItemLength)
                configureStatusItem()
            }
        } else if let statusItem {
            if popover.isShown {
                popover.performClose(nil)
            }
            NSStatusBar.system.removeStatusItem(statusItem)
            self.statusItem = nil
        }
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 260, height: 230)
        popover.contentViewController = NSHostingController(
            rootView: MenuBarView()
                .environmentObject(URLRoutingService.shared)
                .environmentObject(RuleStore.shared)
                .environmentObject(SettingsStore.shared)
                .environmentObject(BrowserScanner.shared)
                .frame(width: 260)
                .padding(10)
        )
    }

    private func statusIcon() -> NSImage? {
        let configuration = NSImage.SymbolConfiguration(pointSize: Metrics.statusIconSize, weight: .semibold)
        let image = NSImage(systemSymbolName: "link.circle.fill", accessibilityDescription: "URLRouter")?
            .withSymbolConfiguration(configuration)
        image?.isTemplate = true
        image?.size = NSSize(width: Metrics.statusIconSize, height: Metrics.statusIconSize)
        return image
    }

    @objc private func togglePopover(_ sender: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .minY)
        }
    }
}

@MainActor
final class SettingsWindowPresenter: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowPresenter()

    private enum Metrics {
        static let defaultContentSize = NSSize(width: 1600, height: 1000)
        static let minimumContentSize = NSSize(width: 1100, height: 720)
    }

    private var window: NSWindow?

    private override init() {}

    var isSettingsWindowVisible: Bool {
        window?.isVisible == true
    }

    func show() {
        NSApp.setActivationPolicy(.regular)

        let settingsWindow = window ?? makeWindow()
        window = settingsWindow

        if !settingsWindow.isVisible {
            applyDefaultFrame(to: settingsWindow)
        }

        settingsWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeWindow() -> NSWindow {
        let view = SettingsRootView()
            .environmentObject(URLRoutingService.shared)
            .environmentObject(RuleStore.shared)
            .environmentObject(SettingsStore.shared)
            .environmentObject(BrowserScanner.shared)

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Metrics.defaultContentSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "URLRouter Settings"
        window.contentViewController = NSHostingController(rootView: view)
        window.contentMinSize = Metrics.minimumContentSize
        window.delegate = self
        window.isReleasedWhenClosed = false
        applyDefaultFrame(to: window)
        return window
    }

    private func applyDefaultFrame(to window: NSWindow) {
        window.setContentSize(Metrics.defaultContentSize)
        window.center()
    }

    func returnToBackgroundIfSettingsHidden() {
        guard !isSettingsWindowVisible else { return }
        NSApp.setActivationPolicy(.accessory)
        NSApp.hide(nil)
    }

    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async {
            self.returnToBackgroundIfSettingsHidden()
        }
    }
}
