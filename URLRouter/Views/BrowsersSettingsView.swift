//
//  BrowsersSettingsView.swift
//  URLRouter
//

import SwiftUI

struct BrowsersSettingsView: View {
    @EnvironmentObject private var browserScanner: BrowserScanner

    var body: some View {
        SettingsPage(title: "Browsers") {
            HStack {
                Text("Known Browsers")
                    .font(.headline)
                Spacer()
                Button {
                    browserScanner.rescan()
                } label: {
                    Label("Rescan", systemImage: "arrow.clockwise")
                }
            }

            GroupBox {
                GeometryReader { proxy in
                    let widths = BrowserColumn.widths(for: proxy.size.width)
                    VStack(spacing: 0) {
                        BrowserHeader(widths: widths)
                        ForEach(browserScanner.browsers) { browser in
                            BrowserRow(browser: browser, widths: widths)
                            Divider()
                        }
                    }
                    .frame(width: proxy.size.width, alignment: .leading)
                }
                .frame(minHeight: BrowserColumn.tableHeight(for: browserScanner.browsers.count))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private enum BrowserColumn {
    static let browserBase: CGFloat = 240
    static let status: CGFloat = 110
    static let spacing: CGFloat = 12
    static let horizontalPadding: CGFloat = 20
    static let headerHeight: CGFloat = 33
    static let rowHeight: CGFloat = 41

    struct Widths {
        let browser: CGFloat
        let bundleID: CGFloat
    }

    static func widths(for totalWidth: CGFloat) -> Widths {
        let availableWidth = max(totalWidth - status - (spacing * 2) - horizontalPadding, browserBase + 260)
        return Widths(
            browser: max(browserBase, availableWidth * 0.38),
            bundleID: max(260, availableWidth * 0.62)
        )
    }

    static func tableHeight(for rowCount: Int) -> CGFloat {
        headerHeight + (CGFloat(rowCount) * rowHeight)
    }
}

private struct BrowserHeader: View {
    let widths: BrowserColumn.Widths

    var body: some View {
        HStack(spacing: BrowserColumn.spacing) {
            Text("Browser").frame(width: widths.browser, alignment: .leading)
            Text("Status").frame(width: BrowserColumn.status, alignment: .leading)
            Text("Bundle ID").frame(width: widths.bundleID, alignment: .leading)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}

private struct BrowserRow: View {
    let browser: BrowserInfo
    let widths: BrowserColumn.Widths

    var body: some View {
        HStack(spacing: BrowserColumn.spacing) {
            Label(browser.name, systemImage: "app")
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(width: widths.browser, alignment: .leading)
            StatusBadge(text: browser.isInstalled ? "Installed" : "Missing", systemImage: browser.isInstalled ? "checkmark.circle.fill" : "minus.circle", color: browser.isInstalled ? .green : .secondary)
                .frame(width: BrowserColumn.status, alignment: .leading)
            Text(browser.bundleID)
                .font(.system(.body, design: .monospaced))
                .lineLimit(1)
                .truncationMode(.middle)
                .textSelection(.enabled)
                .frame(width: widths.bundleID, alignment: .leading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
    }
}
