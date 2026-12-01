//
//  AdvancedSettingsView.swift
//  URLRouter
//

import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct AdvancedSettingsView: View {
    @EnvironmentObject private var ruleStore: RuleStore
    @EnvironmentObject private var settingsStore: SettingsStore
    @State private var alertMessage: ErrorMessage?

    var body: some View {
        SettingsPage(title: "Advanced") {
            if let error = ruleStore.errorMessage {
                ErrorBanner(error: error)
            }
            if let error = settingsStore.errorMessage {
                ErrorBanner(error: error)
            }

            SettingsSection("Configuration", subtitle: "Rules and app preferences are saved locally on this Mac.") {
                LazyVGrid(columns: actionColumns, alignment: .leading, spacing: 12) {
                    AdvancedActionCard(
                        title: "Open Folder",
                        subtitle: "View local configuration files in Finder.",
                        systemImage: "folder",
                        actionTitle: "Open"
                    ) {
                        openConfigurationFolder()
                    }

                    AdvancedActionCard(
                        title: "Export Rules",
                        subtitle: "Save a copy of your routing rules as JSON.",
                        systemImage: "square.and.arrow.up",
                        actionTitle: "Export"
                    ) {
                        exportRules()
                    }

                    AdvancedActionCard(
                        title: "Import Rules",
                        subtitle: "Replace current rules from a JSON file.",
                        systemImage: "square.and.arrow.down",
                        actionTitle: "Import"
                    ) {
                        importRules()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            SettingsSection("Maintenance", subtitle: "Use these actions when rules become invalid or you want to start over.") {
                HStack(alignment: .center, spacing: 14) {
                    Image(systemName: "arrow.counterclockwise.circle")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(.orange)
                        .frame(width: 34)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Reset default rules")
                            .font(.body.weight(.medium))
                        Text("Restore the built-in routing rules. Existing custom rules will be replaced.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 16)

                    Button("Reset", role: .destructive) {
                        ruleStore.resetDefaultRules()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            SettingsSection("App Information") {
                VStack(alignment: .leading, spacing: 10) {
                    InfoRow(title: "Version", value: AppInfo.version)
                    InfoRow(title: "Build", value: AppInfo.build)
                    InfoRow(title: "Sandbox", value: "Enabled in target build settings")
                }
            }
        }
        .alert(item: $alertMessage) { error in
            Alert(title: Text(error.title), message: Text(error.message), dismissButton: .default(Text("OK")))
        }
    }

    private var actionColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 240), spacing: 12, alignment: .top)]
    }

    private func openConfigurationFolder() {
        NSWorkspace.shared.open(ruleStore.rulesFileURL.deletingLastPathComponent())
    }

    private func exportRules() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "rules.json"
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try JSONEncoder.prettyURLRouter.encode(RuleStoreData(rules: ruleStore.sortedRules))
            try data.write(to: url, options: .atomic)
        } catch {
            alertMessage = ErrorMessage("Export Failed", message: "Rules could not be exported.", debugDescription: error.localizedDescription)
        }
    }

    private func importRules() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try Data(contentsOf: url)
            let imported = try JSONDecoder.isoURLRouter.decode(RuleStoreData.self, from: data)
            ruleStore.replaceRules(imported.rules)
        } catch {
            alertMessage = ErrorMessage("Import Failed", message: "The selected JSON file could not be imported.", debugDescription: error.localizedDescription)
        }
    }
}

private struct AdvancedActionCard: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 28, height: 28)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.weight(.medium))
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 0)

            Button(actionTitle, action: action)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 134, alignment: .leading)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
    }
}

extension JSONEncoder {
    static var prettyURLRouter: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

extension JSONDecoder {
    static var isoURLRouter: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
