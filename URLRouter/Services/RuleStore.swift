//
//  RuleStore.swift
//  URLRouter
//

import Combine
import Foundation

struct RuleStoreData: Codable {
    var rules: [BrowserRule]
}

final class RuleStore: ObservableObject {
    static let shared = RuleStore()

    @Published private(set) var rules: [BrowserRule] = []
    @Published var errorMessage: ErrorMessage?

    let rulesFileURL: URL

    private let fileManager: FileManager
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        rulesFileURL = fileManager.urlRouterApplicationSupportDirectory.appendingPathComponent("rules.json")
        load()
    }

    var sortedRules: [BrowserRule] {
        rules.sorted { lhs, rhs in
            lhs.priority == rhs.priority ? lhs.createdAt < rhs.createdAt : lhs.priority < rhs.priority
        }
    }

    var sortedEnabledRules: [BrowserRule] {
        sortedRules.filter(\.enabled)
    }

    func load() {
        guard fileManager.fileExists(atPath: rulesFileURL.path) else {
            rules = BrowserRule.defaultRules()
            save()
            return
        }

        do {
            let data = try Data(contentsOf: rulesFileURL)
            let storedData = try decoder.decode(RuleStoreData.self, from: data)
            rules = normalized(storedData.rules)
            errorMessage = nil
        } catch {
            rules = []
            errorMessage = AppError.jsonDecodeFailed(rulesFileURL, error).userMessage
        }
    }

    func save() {
        do {
            _ = try fileManager.ensureURLRouterApplicationSupportDirectory()
            let data = try encoder.encode(RuleStoreData(rules: sortedRules))
            try data.write(to: rulesFileURL, options: .atomic)
            errorMessage = nil
        } catch let appError as AppError {
            errorMessage = appError.userMessage
        } catch {
            errorMessage = AppError.fileWriteFailed(rulesFileURL, error).userMessage
        }
    }

    func addRule(_ rule: BrowserRule) -> Bool {
        var newRule = rule
        newRule.priority = nextPriority()
        newRule.createdAt = Date()
        newRule.updatedAt = Date()
        rules.append(newRule)
        rules = normalized(rules)
        save()
        return errorMessage == nil
    }

    func updateRule(_ rule: BrowserRule) -> Bool {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else { return false }
        var updatedRule = rule
        updatedRule.updatedAt = Date()
        rules[index] = updatedRule
        rules = normalized(rules)
        save()
        return errorMessage == nil
    }

    func deleteRule(_ rule: BrowserRule) {
        rules.removeAll { $0.id == rule.id }
        rules = normalized(rules)
        save()
    }

    func setRule(_ rule: BrowserRule, enabled: Bool) {
        guard let index = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        rules[index].enabled = enabled
        rules[index].updatedAt = Date()
        rules = normalized(rules)
        save()
    }

    func moveRuleUp(_ rule: BrowserRule) {
        move(rule, offset: -1)
    }

    func moveRuleDown(_ rule: BrowserRule) {
        move(rule, offset: 1)
    }

    func resetDefaultRules() {
        rules = BrowserRule.defaultRules()
        save()
    }

    func replaceRules(_ newRules: [BrowserRule]) {
        rules = normalized(newRules)
        save()
    }

    private func move(_ rule: BrowserRule, offset: Int) {
        var orderedRules = sortedRules
        guard let index = orderedRules.firstIndex(where: { $0.id == rule.id }) else { return }
        let targetIndex = index + offset
        guard orderedRules.indices.contains(targetIndex) else { return }
        orderedRules.swapAt(index, targetIndex)
        rules = normalized(orderedRules)
        save()
    }

    private func normalized(_ sourceRules: [BrowserRule]) -> [BrowserRule] {
        sourceRules.sorted { lhs, rhs in
            lhs.priority == rhs.priority ? lhs.createdAt < rhs.createdAt : lhs.priority < rhs.priority
        }.enumerated().map { index, rule in
            var normalizedRule = rule
            normalizedRule.priority = index
            return normalizedRule
        }
    }

    private func nextPriority() -> Int {
        (rules.map(\.priority).max() ?? -1) + 1
    }
}
