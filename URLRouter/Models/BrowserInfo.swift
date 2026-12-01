//
//  BrowserInfo.swift
//  URLRouter
//

import Foundation

struct BrowserInfo: Codable, Equatable, Identifiable {
    let name: String
    let bundleID: String
    let appURL: URL?
    let isInstalled: Bool

    var id: String { bundleID }
    var displayPath: String { appURL?.path ?? "-" }
}

extension BrowserInfo {
    static let knownBrowsers: [(name: String, bundleID: String)] = [
        ("Safari", "com.apple.Safari"),
        ("Google Chrome", "com.google.Chrome"),
        ("Google Chrome Canary", "com.google.Chrome.canary"),
        ("Microsoft Edge", "com.microsoft.edgemac"),
        ("Firefox", "org.mozilla.firefox"),
        ("Arc", "company.thebrowser.Browser"),
        ("Brave", "com.brave.Browser")
    ]

    static let safariBundleID = "com.apple.Safari"
    static let safariName = "Safari"
    static let chromeBundleID = "com.google.Chrome"
    static let chromeName = "Google Chrome"
    static let chromeCanaryBundleID = "com.google.Chrome.canary"
    static let chromeCanaryName = "Google Chrome Canary"
}
