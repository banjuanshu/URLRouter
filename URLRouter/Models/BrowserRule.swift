//
//  BrowserRule.swift
//  URLRouter
//

import Foundation

enum BrowserRuleMatchType: String, Codable, CaseIterable, Identifiable {
    case domain
    case domainSuffix
    case contains
    case regex

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .domain: return "Exact Domain"
        case .domainSuffix: return "Domain Suffix"
        case .contains: return "Contains"
        case .regex: return "Regex"
        }
    }
}

struct BrowserRule: Codable, Equatable, Identifiable {
    var id: UUID
    var name: String
    var matchType: BrowserRuleMatchType
    var pattern: String
    var browserBundleID: String
    var browserName: String
    var enabled: Bool
    var priority: Int
    var createdAt: Date
    var updatedAt: Date

    var displayTitle: String {
        "\(matchType.displayName): \(pattern)"
    }

    init(
        id: UUID = UUID(),
        name: String = "",
        matchType: BrowserRuleMatchType,
        pattern: String,
        browserBundleID: String,
        browserName: String,
        enabled: Bool = true,
        priority: Int,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.matchType = matchType
        self.pattern = pattern
        self.browserBundleID = browserBundleID
        self.browserName = browserName
        self.enabled = enabled
        self.priority = priority
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    func matches(_ url: URL, host rawHost: String) -> Bool {
        let host = rawHost.normalizedHost
        let normalizedPattern = pattern.normalizedHost

        switch matchType {
        case .domain:
            return host == normalizedPattern
        case .domainSuffix:
            if normalizedPattern == "localhost" || normalizedPattern == "127.0.0.1" {
                return host == normalizedPattern
            }
            return host == normalizedPattern || host.hasSuffix(".\(normalizedPattern)")
        case .contains:
            return host.contains(pattern.lowercased())
        case .regex:
            return url.absoluteString.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
        }
    }

    static func defaultRules() -> [BrowserRule] {
        [
            BrowserRule(matchType: .domainSuffix, pattern: "github.com", browserBundleID: BrowserInfo.chromeBundleID, browserName: BrowserInfo.chromeName, priority: 0),
            BrowserRule(matchType: .domainSuffix, pattern: "openai.com", browserBundleID: BrowserInfo.safariBundleID, browserName: BrowserInfo.safariName, priority: 1),
            BrowserRule(matchType: .domainSuffix, pattern: "apple.com", browserBundleID: BrowserInfo.safariBundleID, browserName: BrowserInfo.safariName, priority: 2),
            BrowserRule(matchType: .domain, pattern: "localhost", browserBundleID: BrowserInfo.chromeBundleID, browserName: BrowserInfo.chromeName, priority: 3),
            BrowserRule(matchType: .domain, pattern: "127.0.0.1", browserBundleID: BrowserInfo.chromeBundleID, browserName: BrowserInfo.chromeName, priority: 4)
        ]
    }
}

extension String {
    var normalizedHost: String {
        trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased()
    }
}
