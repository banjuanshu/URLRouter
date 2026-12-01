//
//  GeneralSettingsView.swift
//  URLRouter
//

import SwiftUI
import ServiceManagement

struct GeneralSettingsView: View {
    @EnvironmentObject private var routingService: URLRoutingService
    @EnvironmentObject private var settingsStore: SettingsStore
    @EnvironmentObject private var browserScanner: BrowserScanner
    @StateObject private var loginItemService = LoginItemService.shared
    private let defaultBrowserService = DefaultBrowserService()

    var body: some View {
        SettingsPage(title: "General") {
            GeneralOverviewCard(
                isDefaultBrowser: routingService.defaultBrowserStatus.isDefaultBrowser,
                isRoutingPaused: settingsStore.settings.isRoutingPaused,
                fallbackBrowserName: settingsStore.settings.fallbackBrowserName,
                onSetDefault: { routingService.setAsDefaultBrowser() },
                onRefresh: { routingService.refreshDefaultBrowserStatus() }
            )

            SettingsSection("Default Handler", subtitle: "URLRouter must handle both schemes before links from other apps can be routed.") {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        HandlerStatusCard(
                            title: "HTTP",
                            handlerName: handlerText(routingService.defaultBrowserStatus.httpHandlerBundleIdentifier),
                            isActive: routingService.defaultBrowserStatus.isHTTPHandled
                        )
                        HandlerStatusCard(
                            title: "HTTPS",
                            handlerName: handlerText(routingService.defaultBrowserStatus.httpsHandlerBundleIdentifier),
                            isActive: routingService.defaultBrowserStatus.isHTTPSHandled
                        )
                    }

                    if let message = routingService.defaultBrowserMessage {
                        InlineNotice(message: message, systemImage: "info.circle", tint: .secondary)
                    } else if !routingService.defaultBrowserStatus.isDefaultBrowser {
                        InlineNotice(message: "Set URLRouter as the default handler to route links automatically.", systemImage: "exclamationmark.triangle.fill", tint: .orange)
                    }
                }
            }

            SettingsSection("Routing Behavior", subtitle: "Choose how URLRouter behaves after receiving a link.") {
                VStack(alignment: .leading, spacing: 16) {
                    SettingsControlRow(
                        title: "Default browser",
                        subtitle: "Used when no enabled rule matches the URL.",
                        systemImage: "safari"
                    ) {
                        Picker("", selection: fallbackBrowserBinding) {
                            ForEach(browserScanner.browsers) { browser in
                                Text("\(browser.name) - \(browser.isInstalled ? "Installed" : "Not Installed")")
                                    .tag(browser.bundleID)
                            }
                        }
                        .labelsHidden()
                        .frame(maxWidth: 360, alignment: .trailing)
                    }

                    Divider()

                    SettingsControlRow(
                        title: "Menu bar icon",
                        subtitle: "Hide the icon without stopping background routing.",
                        systemImage: "menubar.rectangle"
                    ) {
                        Toggle("", isOn: showMenuBarIconBinding)
                            .labelsHidden()
                    }

                    Divider()

                    SettingsControlRow(
                        title: "Pause routing",
                        subtitle: "Received links will open with the default browser above.",
                        systemImage: "pause.circle"
                    ) {
                        Toggle("", isOn: pauseRoutingBinding)
                            .labelsHidden()
                    }

                    Divider()

                    SettingsControlRow(
                        title: "Open at login",
                        subtitle: loginItemService.subtitle,
                        systemImage: "power"
                    ) {
                        HStack(spacing: 10) {
                            StatusBadge(
                                text: loginItemService.statusText,
                                systemImage: loginItemStatusIcon,
                                color: loginItemStatusColor
                            )

                            Toggle("", isOn: loginItemBinding)
                                .labelsHidden()
                                .disabled(!loginItemService.canToggle)
                        }
                    }

                    if loginItemService.status == .requiresApproval {
                        InlineNotice(
                            message: "macOS is waiting for approval. Open System Settings > General > Login Items and allow URLRouter.",
                            systemImage: "exclamationmark.triangle.fill",
                            tint: .orange
                        )

                        Button {
                            loginItemService.openLoginItemsSettings()
                        } label: {
                            Label("Open Login Items Settings", systemImage: "gear")
                        }
                    } else if loginItemService.status == .notFound {
                        InlineNotice(
                            message: "If the switch does not stay on, run URLRouter from the Applications folder and try again.",
                            systemImage: "info.circle",
                            tint: .secondary
                        )
                    } else if let error = loginItemService.errorMessage {
                        InlineNotice(message: error.message, systemImage: "exclamationmark.triangle.fill", tint: .orange)
                    }
                }
            }

            SettingsSection("Latest Route Result") {
                RouteResultSummaryView(result: routingService.latestResult)
            }
        }
        .onAppear {
            loginItemService.refresh()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            loginItemService.refresh()
        }
    }

    private var pauseRoutingBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.isRoutingPaused },
            set: { value in settingsStore.update { $0.isRoutingPaused = value } }
        )
    }

    private var showMenuBarIconBinding: Binding<Bool> {
        Binding(
            get: { settingsStore.settings.showMenuBarIcon },
            set: { value in settingsStore.update { $0.showMenuBarIcon = value } }
        )
    }

    private var fallbackBrowserBinding: Binding<String> {
        Binding(
            get: { settingsStore.settings.fallbackBrowserBundleID },
            set: { bundleID in
                let browser = browserScanner.browsers.first(where: { $0.bundleID == bundleID }) ??
                    BrowserInfo(name: bundleID, bundleID: bundleID, appURL: nil, isInstalled: false)
                settingsStore.update {
                    $0.fallbackBrowserBundleID = browser.bundleID
                    $0.fallbackBrowserName = browser.name
                }
            }
        )
    }

    private var loginItemBinding: Binding<Bool> {
        Binding(
            get: { loginItemService.isEnabledInUI },
            set: { value in loginItemService.setEnabled(value) }
        )
    }

    private var loginItemStatusIcon: String {
        switch loginItemService.status {
        case .enabled:
            return "checkmark.circle.fill"
        case .requiresApproval:
            return "exclamationmark.triangle.fill"
        case .notFound:
            return "circle"
        case .notRegistered:
            return "circle"
        @unknown default:
            return "questionmark.circle"
        }
    }

    private var loginItemStatusColor: Color {
        switch loginItemService.status {
        case .enabled:
            return .green
        case .requiresApproval:
            return .orange
        case .notFound:
            return .secondary
        case .notRegistered:
            return .secondary
        @unknown default:
            return .secondary
        }
    }

    private func handlerText(_ bundleID: String?) -> String {
        defaultBrowserService.applicationName(for: bundleID)
    }
}

private struct GeneralOverviewCard: View {
    let isDefaultBrowser: Bool
    let isRoutingPaused: Bool
    let fallbackBrowserName: String
    let onSetDefault: () -> Void
    let onRefresh: () -> Void

    var body: some View {
        GroupBox {
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(statusColor.opacity(0.16))
                    Image(systemName: statusIcon)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(statusColor)
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 8) {
                        Text(statusTitle)
                            .font(.title3.weight(.semibold))
                        StatusBadge(text: isRoutingPaused ? "Paused" : "Running", systemImage: isRoutingPaused ? "pause.circle.fill" : "checkmark.circle.fill", color: isRoutingPaused ? .orange : .green)
                    }

                    Text("Unmatched links open with \(fallbackBrowserName). Rules continue to apply while routing is running.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 16)

                HStack(spacing: 8) {
                    Button("Refresh", action: onRefresh)
                    Button("Set as Default", action: onSetDefault)
                        .buttonStyle(.borderedProminent)
                        .disabled(isDefaultBrowser)
                }
            }
            .padding(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusTitle: String {
        isDefaultBrowser ? "Ready to route links" : "Default handler is not active"
    }

    private var statusIcon: String {
        isDefaultBrowser ? "point.3.connected.trianglepath.dotted" : "exclamationmark.triangle.fill"
    }

    private var statusColor: Color {
        isDefaultBrowser ? .accentColor : .orange
    }
}

private struct HandlerStatusCard: View {
    let title: String
    let handlerName: String
    let isActive: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(title, systemImage: isActive ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(isActive ? .green : .orange)
                Spacer()
                Text(isActive ? "Active" : "Needs Setup")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(isActive ? .green : .orange)
            }

            Text(handlerName)
                .font(.body)
                .lineLimit(1)
                .truncationMode(.middle)
                .textSelection(.enabled)

            Text(isActive ? "Handled by URLRouter" : "Currently handled by another app")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct SettingsControlRow<Accessory: View>: View {
    let title: String
    let subtitle: String
    let systemImage: String
    @ViewBuilder let accessory: Accessory

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.body)
                Text(subtitle)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 16)
            accessory
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct InlineNotice: View {
    let message: String
    let systemImage: String
    let tint: Color

    var body: some View {
        Label(message, systemImage: systemImage)
            .font(.callout)
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct RouteResultSummaryView: View {
    let result: RouteResult

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                StatusBadge(text: result.status.rawValue, systemImage: statusIcon, color: statusColor)
                Text(result.timestamp, style: .date)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Text(result.timestamp, style: .time)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                Spacer()
            }

            Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 18, verticalSpacing: 10) {
                GridRow {
                    SummaryValue(title: "Host", value: result.host, monospaced: true)
                    SummaryValue(title: "Target Browser", value: result.targetBrowserName)
                }
                GridRow {
                    SummaryValue(title: "Matched Rule", value: result.matchedRuleName)
                    SummaryValue(title: "URL", value: result.originalURL, monospaced: true)
                }
            }

            if let errorMessage = result.errorMessage {
                InlineNotice(message: errorMessage, systemImage: "info.circle", tint: .secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statusIcon: String {
        switch result.status {
        case .success: return "checkmark.circle.fill"
        case .noMatchedRule: return "arrow.turn.down.right"
        case .browserNotFound, .invalidURL, .openFailed: return "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch result.status {
        case .success: return .green
        case .noMatchedRule: return .blue
        case .browserNotFound, .invalidURL, .openFailed: return .orange
        }
    }
}

private struct SummaryValue: View {
    let title: String
    let value: String
    var monospaced = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(monospaced ? .system(.body, design: .monospaced) : .body)
                .lineLimit(1)
                .truncationMode(.middle)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RouteResultView: View {
    let result: RouteResult

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatusBadge(text: result.status.rawValue, systemImage: statusIcon, color: statusColor)
                Text(result.timestamp, style: .time)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            InfoRow(title: "URL", value: result.originalURL, monospaced: true)
            InfoRow(title: "Host", value: result.host, monospaced: true)
            InfoRow(title: "Matched Rule", value: result.matchedRuleName)
            InfoRow(title: "Target Browser", value: result.targetBrowserName)
            if let errorMessage = result.errorMessage {
                Text(errorMessage)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var statusIcon: String {
        switch result.status {
        case .success: return "checkmark.circle.fill"
        case .noMatchedRule: return "arrow.turn.down.right"
        case .browserNotFound, .invalidURL, .openFailed: return "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch result.status {
        case .success: return .green
        case .noMatchedRule: return .blue
        case .browserNotFound, .invalidURL, .openFailed: return .orange
        }
    }
}

struct SettingsPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(title)
                    .font(.largeTitle.weight(.semibold))
                    .padding(.bottom, 2)
                content
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
