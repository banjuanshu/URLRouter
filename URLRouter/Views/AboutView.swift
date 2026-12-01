//
//  AboutView.swift
//  URLRouter
//

import SwiftUI

struct AboutView: View {
    var body: some View {
        SettingsPage(title: "About") {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 16) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(AppInfo.displayName)
                            .font(.title.weight(.semibold))
                        Text("Version \(AppInfo.version) (\(AppInfo.build))")
                            .foregroundStyle(.secondary)
                    }
                }

                SettingsSection("Overview") {
                    Text("URLRouter routes HTTP and HTTPS links to the browser you choose based on local rules.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                SettingsSection("Privacy") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("All rules and settings are stored locally on this Mac.")
                        Text("URLRouter does not upload URLs, collect analytics, use advertising SDKs, or track users.")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                SettingsSection("Copyright") {
                    Text("Copyright © 2026 banjuanshu. Licensed under the MIT License.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}
