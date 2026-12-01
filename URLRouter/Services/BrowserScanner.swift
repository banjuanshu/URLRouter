//
//  BrowserScanner.swift
//  URLRouter
//

import AppKit
import Combine
import Foundation

final class BrowserScanner: ObservableObject {
    static let shared = BrowserScanner()

    @Published private(set) var browsers: [BrowserInfo] = []

    private let workspace: NSWorkspace

    init(workspace: NSWorkspace = .shared) {
        self.workspace = workspace
        rescan()
    }

    func rescan() {
        browsers = BrowserInfo.knownBrowsers.map { browser in
            let appURL = workspace.urlForApplication(withBundleIdentifier: browser.bundleID)
            return BrowserInfo(
                name: browser.name,
                bundleID: browser.bundleID,
                appURL: appURL,
                isInstalled: appURL != nil
            )
        }
    }

    func browser(name: String, bundleID: String) -> BrowserInfo {
        browsers.first(where: { $0.bundleID == bundleID }) ??
            BrowserInfo(name: name, bundleID: bundleID, appURL: workspace.urlForApplication(withBundleIdentifier: bundleID), isInstalled: workspace.urlForApplication(withBundleIdentifier: bundleID) != nil)
    }
}
