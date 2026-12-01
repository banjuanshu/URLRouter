//
//  RuleEditorView.swift
//  URLRouter
//

import SwiftUI

struct RuleEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var rule: BrowserRule
    @State private var saveError: ErrorMessage?

    let isNewRule: Bool
    let browsers: [BrowserInfo]
    let onSave: (BrowserRule) -> Bool

    init(rule: BrowserRule, isNewRule: Bool, browsers: [BrowserInfo], onSave: @escaping (BrowserRule) -> Bool) {
        _rule = State(initialValue: rule)
        self.isNewRule = isNewRule
        self.browsers = browsers
        self.onSave = onSave
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(isNewRule ? "Add Rule" : "Edit Rule")
                .font(.headline)

            Form {
                Picker("Match Type", selection: $rule.matchType) {
                    ForEach(BrowserRuleMatchType.allCases) { Text($0.displayName).tag($0) }
                }
                TextField("Pattern", text: $rule.pattern)
                Picker("Browser", selection: $rule.browserBundleID) {
                    ForEach(browsers) { browser in
                        Text("\(browser.name) - \(browser.isInstalled ? "Installed" : "Not Installed")").tag(browser.bundleID)
                    }
                }
                Toggle("Enabled", isOn: $rule.enabled)
            }
            .formStyle(.grouped)

            if let validationMessage {
                Text(validationMessage)
                    .font(.callout)
                    .foregroundStyle(.orange)
            }

            HStack {
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Save") { save() }
                    .keyboardShortcut(.defaultAction)
                    .disabled(validationMessage != nil)
            }
        }
        .padding(20)
        .frame(width: 480)
        .onChange(of: rule.browserBundleID) { _, bundleID in
            if let browser = browsers.first(where: { $0.bundleID == bundleID }) {
                rule.browserName = browser.name
            }
        }
        .alert(item: $saveError) { error in
            Alert(title: Text(error.title), message: Text(error.message), dismissButton: .default(Text("OK")))
        }
    }

    private var validationMessage: String? {
        BrowserRuleValidator.validate(rule)
    }

    private func save() {
        var savedRule = rule
        savedRule.name = ""
        savedRule.pattern = savedRule.pattern.trimmingCharacters(in: .whitespacesAndNewlines)
        if let browser = browsers.first(where: { $0.bundleID == savedRule.browserBundleID }) {
            savedRule.browserName = browser.name
        }

        if onSave(savedRule) {
            dismiss()
        } else {
            saveError = ErrorMessage("Save Failed", message: "The rule could not be saved. Check storage permissions and try again.")
        }
    }
}

enum BrowserRuleValidator {
    static func validate(_ rule: BrowserRule) -> String? {
        let pattern = rule.pattern.trimmingCharacters(in: .whitespacesAndNewlines)

        if pattern.isEmpty { return "Pattern is required." }
        if rule.browserBundleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Browser Bundle ID is required." }

        switch rule.matchType {
        case .domain, .domainSuffix:
            return isValidDomainPattern(pattern) ? nil : "Enter a valid domain. localhost and 127.0.0.1 are allowed."
        case .regex:
            do {
                _ = try NSRegularExpression(pattern: pattern)
                return nil
            } catch {
                return "Invalid regular expression."
            }
        case .contains:
            return nil
        }
    }

    private static func isValidDomainPattern(_ pattern: String) -> Bool {
        let normalizedPattern = pattern.trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased()
        if normalizedPattern == "localhost" || normalizedPattern == "127.0.0.1" { return true }
        let labels = normalizedPattern.split(separator: ".")
        guard labels.count >= 2 else { return false }
        return labels.allSatisfy { label in
            let value = String(label)
            guard !value.isEmpty, value.count <= 63 else { return false }
            guard value.first?.isLetter == true || value.first?.isNumber == true else { return false }
            guard value.last?.isLetter == true || value.last?.isNumber == true else { return false }
            return value.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" }
        }
    }
}
