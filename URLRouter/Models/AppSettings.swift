//
//  AppSettings.swift
//  URLRouter
//

import Foundation

enum SettingsTab: String, Codable, CaseIterable, Identifiable {
    case general
    case rules
    case browsers
    case advanced
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .general: return "General"
        case .rules: return "Rules"
        case .browsers: return "Browsers"
        case .advanced: return "Advanced"
        case .about: return "About"
        }
    }

    var symbolName: String {
        switch self {
        case .general: return "gearshape"
        case .rules: return "list.bullet.rectangle"
        case .browsers: return "safari"
        case .advanced: return "wrench.and.screwdriver"
        case .about: return "info.circle"
        }
    }
}

struct AppSettings: Codable, Equatable {
    var fallbackBrowserBundleID: String
    var fallbackBrowserName: String
    var isRoutingPaused: Bool
    var showMenuBarIcon: Bool
    var lastSelectedSettingsTab: SettingsTab

    static let defaults = AppSettings(
        fallbackBrowserBundleID: BrowserInfo.chromeBundleID,
        fallbackBrowserName: BrowserInfo.chromeName,
        isRoutingPaused: false,
        showMenuBarIcon: true,
        lastSelectedSettingsTab: .general
    )

    enum CodingKeys: String, CodingKey {
        case fallbackBrowserBundleID
        case fallbackBrowserName
        case isRoutingPaused
        case showMenuBarIcon
        case lastSelectedSettingsTab
    }

    init(
        fallbackBrowserBundleID: String,
        fallbackBrowserName: String,
        isRoutingPaused: Bool,
        showMenuBarIcon: Bool,
        lastSelectedSettingsTab: SettingsTab
    ) {
        self.fallbackBrowserBundleID = fallbackBrowserBundleID
        self.fallbackBrowserName = fallbackBrowserName
        self.isRoutingPaused = isRoutingPaused
        self.showMenuBarIcon = showMenuBarIcon
        self.lastSelectedSettingsTab = lastSelectedSettingsTab
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        fallbackBrowserBundleID = try container.decodeIfPresent(String.self, forKey: .fallbackBrowserBundleID) ?? Self.defaults.fallbackBrowserBundleID
        fallbackBrowserName = try container.decodeIfPresent(String.self, forKey: .fallbackBrowserName) ?? Self.defaults.fallbackBrowserName
        isRoutingPaused = try container.decodeIfPresent(Bool.self, forKey: .isRoutingPaused) ?? Self.defaults.isRoutingPaused
        showMenuBarIcon = try container.decodeIfPresent(Bool.self, forKey: .showMenuBarIcon) ?? Self.defaults.showMenuBarIcon
        lastSelectedSettingsTab = try container.decodeIfPresent(SettingsTab.self, forKey: .lastSelectedSettingsTab) ?? Self.defaults.lastSelectedSettingsTab
    }
}
