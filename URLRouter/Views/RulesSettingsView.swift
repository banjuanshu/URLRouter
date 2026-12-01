//
//  RulesSettingsView.swift
//  URLRouter
//

import SwiftUI

struct RulesSettingsView: View {
    @EnvironmentObject private var ruleStore: RuleStore
    @EnvironmentObject private var browserScanner: BrowserScanner
    @State private var searchText = ""
    @State private var editorRule: BrowserRule?
    @State private var isCreatingRule = false
    @State private var pendingDeleteRule: BrowserRule?

    var body: some View {
        SettingsPage(title: "Rules") {
            if let error = ruleStore.errorMessage {
                ErrorBanner(error: error)
            }

            HStack {
                TextField("Search rules", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 260)
                Spacer()
                Button {
                    isCreatingRule = true
                    editorRule = BrowserRule(matchType: .domainSuffix, pattern: "", browserBundleID: BrowserInfo.safariBundleID, browserName: BrowserInfo.safariName, priority: ruleStore.sortedRules.count)
                } label: {
                    Label("Add Rule", systemImage: "plus")
                }
            }

            GroupBox {
                if filteredRules.isEmpty {
                    EmptyStateView(systemImage: "list.bullet.rectangle", title: "No Rules", message: searchText.isEmpty ? "Add your first rule to route a domain to a browser." : "No rules match your search.")
                } else {
                    GeometryReader { proxy in
                        let widths = RuleColumn.widths(for: proxy.size.width)
                        VStack(spacing: 0) {
                            RuleHeader(widths: widths)
                            ForEach(filteredRules) { rule in
                                RuleRow(
                                    rule: rule,
                                    browser: browserScanner.browser(name: rule.browserName, bundleID: rule.browserBundleID),
                                    widths: widths,
                                    canMoveUp: rule.priority > 0,
                                    canMoveDown: rule.priority < ruleStore.sortedRules.count - 1,
                                    onToggle: { ruleStore.setRule(rule, enabled: $0) },
                                    onEdit: {
                                        isCreatingRule = false
                                        editorRule = rule
                                    },
                                    onDelete: { pendingDeleteRule = rule },
                                    onMoveUp: { ruleStore.moveRuleUp(rule) },
                                    onMoveDown: { ruleStore.moveRuleDown(rule) }
                                )
                                Divider()
                            }
                        }
                        .frame(width: proxy.size.width, alignment: .leading)
                    }
                    .frame(minHeight: RuleColumn.tableHeight(for: filteredRules.count))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("Rules are matched from top to bottom by priority. The first matching rule wins.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .sheet(item: $editorRule) { rule in
            RuleEditorView(rule: rule, isNewRule: isCreatingRule, browsers: browserScanner.browsers) { savedRule in
                isCreatingRule ? ruleStore.addRule(savedRule) : ruleStore.updateRule(savedRule)
            }
        }
        .alert("Delete Rule?", isPresented: deleteAlertBinding, presenting: pendingDeleteRule) { rule in
            Button("Delete", role: .destructive) { ruleStore.deleteRule(rule) }
            Button("Cancel", role: .cancel) {}
        } message: { rule in
            Text("This will remove “\(rule.displayTitle)” from URLRouter.")
        }
    }

    private var filteredRules: [BrowserRule] {
        let rules = ruleStore.sortedRules
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return rules }
        return rules.filter {
            $0.pattern.localizedCaseInsensitiveContains(searchText) ||
                $0.matchType.displayName.localizedCaseInsensitiveContains(searchText) ||
                $0.browserName.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(get: { pendingDeleteRule != nil }, set: { if !$0 { pendingDeleteRule = nil } })
    }
}

private enum RuleColumn {
    static let enabled: CGFloat = 36
    static let type: CGFloat = 118
    static let pattern: CGFloat = 300
    static let browser: CGFloat = 160
    static let installed: CGFloat = 90
    static let priority: CGFloat = 70
    static let updated: CGFloat = 105
    static let actions: CGFloat = 118
    static let spacing: CGFloat = 12
    static let horizontalPadding: CGFloat = 20
    static let headerHeight: CGFloat = 33
    static let rowHeight: CGFloat = 39

    struct Widths {
        let pattern: CGFloat
        let browser: CGFloat
    }

    static func widths(for totalWidth: CGFloat) -> Widths {
        let fixedWidth = enabled + type + installed + priority + updated + actions + (spacing * 7) + horizontalPadding
        let flexibleWidth = max(totalWidth - fixedWidth, pattern + browser)
        return Widths(
            pattern: flexibleWidth * 0.64,
            browser: flexibleWidth * 0.36
        )
    }

    static func tableHeight(for rowCount: Int) -> CGFloat {
        headerHeight + (CGFloat(rowCount) * rowHeight)
    }
}

private struct RuleHeader: View {
    let widths: RuleColumn.Widths

    var body: some View {
        HStack(spacing: RuleColumn.spacing) {
            Text("On").frame(width: RuleColumn.enabled, alignment: .leading)
            Text("Type").frame(width: RuleColumn.type, alignment: .leading)
            Text("Pattern").frame(width: widths.pattern, alignment: .leading)
            Text("Browser").frame(width: widths.browser, alignment: .leading)
            Text("Installed").frame(width: RuleColumn.installed, alignment: .leading)
            Text("Priority").frame(width: RuleColumn.priority, alignment: .leading)
            Text("Updated").frame(width: RuleColumn.updated, alignment: .leading)
            Text("Actions").frame(width: RuleColumn.actions, alignment: .trailing)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}

private struct RuleRow: View {
    let rule: BrowserRule
    let browser: BrowserInfo
    let widths: RuleColumn.Widths
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onToggle: (Bool) -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void

    var body: some View {
        HStack(spacing: RuleColumn.spacing) {
            Toggle("", isOn: Binding(get: { rule.enabled }, set: onToggle))
                .labelsHidden()
                .frame(width: RuleColumn.enabled, alignment: .leading)
            Text(rule.matchType.displayName).frame(width: RuleColumn.type, alignment: .leading)
            Text(rule.pattern).font(.system(.body, design: .monospaced)).lineLimit(1).truncationMode(.middle).frame(width: widths.pattern, alignment: .leading)
            Text(rule.browserName).lineLimit(1).truncationMode(.tail).frame(width: widths.browser, alignment: .leading)
            StatusBadge(text: browser.isInstalled ? "Yes" : "No", systemImage: browser.isInstalled ? "checkmark.circle.fill" : "minus.circle", color: browser.isInstalled ? .green : .secondary)
                .frame(width: RuleColumn.installed, alignment: .leading)
            Text("\(rule.priority)").font(.system(.body, design: .monospaced)).frame(width: RuleColumn.priority, alignment: .leading)
            Text(rule.updatedAt, style: .date).frame(width: RuleColumn.updated, alignment: .leading)
            HStack(spacing: 6) {
                Button(action: onMoveUp) { Image(systemName: "chevron.up") }.disabled(!canMoveUp)
                Button(action: onMoveDown) { Image(systemName: "chevron.down") }.disabled(!canMoveDown)
                Button(action: onEdit) { Image(systemName: "pencil") }
                Button(role: .destructive, action: onDelete) { Image(systemName: "trash") }
            }
            .buttonStyle(.borderless)
            .frame(width: RuleColumn.actions, alignment: .trailing)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
    }
}
