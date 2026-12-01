//
//  SettingsRootView.swift
//  URLRouter
//

import SwiftUI

struct SettingsRootView: View {
    @EnvironmentObject private var settingsStore: SettingsStore

    var body: some View {
        NavigationSplitView {
            List(selection: selectedTabBinding) {
                ForEach(SettingsTab.allCases) { tab in
                    Label(tab.title, systemImage: tab.symbolName)
                        .tag(tab)
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 300, ideal: 380, max: 460)
        } detail: {
            detailView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.background)
        }
        .frame(minWidth: 1100, minHeight: 720)
    }

    @ViewBuilder
    private var detailView: some View {
        switch settingsStore.settings.lastSelectedSettingsTab {
        case .general:
            GeneralSettingsView()
        case .rules:
            RulesSettingsView()
        case .browsers:
            BrowsersSettingsView()
        case .advanced:
            AdvancedSettingsView()
        case .about:
            AboutView()
        }
    }

    private var selectedTabBinding: Binding<SettingsTab?> {
        Binding(
            get: { settingsStore.settings.lastSelectedSettingsTab },
            set: { tab in
                guard let tab else { return }
                settingsStore.update { $0.lastSelectedSettingsTab = tab }
            }
        )
    }
}
