//
//  URLRoutingService.swift
//  URLRouter
//

import AppKit
import Combine
import Foundation

final class URLRoutingService: ObservableObject {
    static let shared = URLRoutingService()

    @Published private(set) var latestResult: RouteResult = .empty
    @Published private(set) var defaultBrowserStatus: DefaultBrowserStatus
    @Published var defaultBrowserMessage: String?
    @Published var errorMessage: ErrorMessage?

    private let ruleStore: RuleStore
    private let settingsStore: SettingsStore
    private let browserScanner: BrowserScanner
    private let defaultBrowserService: DefaultBrowserService
    private let workspace: NSWorkspace

    private init(
        ruleStore: RuleStore = .shared,
        settingsStore: SettingsStore = .shared,
        browserScanner: BrowserScanner = .shared,
        defaultBrowserService: DefaultBrowserService = DefaultBrowserService(),
        workspace: NSWorkspace = .shared
    ) {
        self.ruleStore = ruleStore
        self.settingsStore = settingsStore
        self.browserScanner = browserScanner
        self.defaultBrowserService = defaultBrowserService
        self.workspace = workspace
        self.defaultBrowserStatus = defaultBrowserService.currentDefaultBrowser()
    }

    func route(_ url: URL) {
        latestResult = makeRouteResult(for: url)
    }

    func refreshDefaultBrowserStatus() {
        defaultBrowserStatus = defaultBrowserService.currentDefaultBrowser()
        defaultBrowserMessage = "Default handler status refreshed."
    }

    func refreshDefaultBrowserStatusSilently() {
        defaultBrowserStatus = defaultBrowserService.currentDefaultBrowser()
    }

    func setAsDefaultBrowser() {
        defaultBrowserMessage = "Setting URLRouter as the default web browser..."
        defaultBrowserService.setAsDefaultBrowser { [weak self] result in
            guard let self else { return }
            self.defaultBrowserStatus = result.status
            if result.isSuccess {
                self.defaultBrowserMessage = "URLRouter is now the HTTP/HTTPS default handler."
            } else {
                self.defaultBrowserMessage = self.defaultBrowserFailureMessage(for: result)
            }
        }
    }

    private func defaultBrowserFailureMessage(for result: DefaultBrowserSetResult) -> String {
        let errors = [result.httpErrorMessage, result.httpsErrorMessage]
            .compactMap { $0 }
            .joined(separator: " ")

        if errors.isEmpty {
            return "Could not set URLRouter as default handler. Current HTTP handler: \(defaultBrowserService.applicationName(for: result.status.httpHandlerBundleIdentifier)), HTTPS handler: \(defaultBrowserService.applicationName(for: result.status.httpsHandlerBundleIdentifier))."
        }

        return "Could not set URLRouter as default handler. \(errors)"
    }

    private func makeRouteResult(for url: URL) -> RouteResult {
        guard url.isFileURL || (isHTTPURL(url) && url.host?.isEmpty == false) else {
            return RouteResult(
                timestamp: Date(),
                originalURL: url.absoluteString,
                host: "-",
                matchedRuleName: "-",
                targetBrowserName: "-",
                targetBrowserBundleID: "-",
                status: .invalidURL,
                errorMessage: "Only http/https URLs with a host and file URLs are supported."
            )
        }

        let host = url.isFileURL ? "-" : (url.host?.lowercased() ?? "-")

        if settingsStore.settings.isRoutingPaused {
            return open(url, host: host, ruleName: "Routing Paused", browser: fallbackBrowser(), statusWhenOpened: .noMatchedRule)
        }

        if let matchedRule = ruleStore.sortedEnabledRules.first(where: {
            (!url.isFileURL || $0.matchType == .regex) && $0.matches(url, host: host)
        }) {
            let browser = browserScanner.browser(name: matchedRule.browserName, bundleID: matchedRule.browserBundleID)
            return open(url, host: host, ruleName: matchedRule.displayTitle, browser: browser, statusWhenOpened: .success)
        }

        return open(url, host: host, ruleName: "No matched rule", browser: fallbackBrowser(), statusWhenOpened: .noMatchedRule)
    }

    private func fallbackBrowser() -> BrowserInfo {
        browserScanner.browser(
            name: settingsStore.settings.fallbackBrowserName,
            bundleID: settingsStore.settings.fallbackBrowserBundleID
        )
    }

    private func open(
        _ url: URL,
        host: String,
        ruleName: String,
        browser: BrowserInfo,
        statusWhenOpened: RouteStatus
    ) -> RouteResult {
        if open(url, with: browser) {
            return routeResult(url: url, host: host, ruleName: ruleName, browser: browser, status: statusWhenOpened, error: nil)
        }

        let safari = safariBrowser()
        if browser.bundleID != safari.bundleID, open(url, with: safari) {
            return routeResult(
                url: url,
                host: host,
                ruleName: "\(ruleName) -> Safari fallback",
                browser: safari,
                status: .browserNotFound,
                error: "\(browser.name) is not installed or could not open the URL. Safari fallback was used."
            )
        }

        return routeResult(
            url: url,
            host: host,
            ruleName: ruleName,
            browser: browser,
            status: browser.isInstalled ? .openFailed : .browserNotFound,
            error: "\(browser.name) could not open the URL. Safari fallback is unavailable."
        )
    }

    private func open(_ url: URL, with browser: BrowserInfo) -> Bool {
        guard let appURL = workspace.urlForApplication(withBundleIdentifier: browser.bundleID) else {
            return false
        }

        workspace.open([url], withApplicationAt: appURL, configuration: NSWorkspace.OpenConfiguration())
        return true
    }

    private func routeResult(
        url: URL,
        host: String,
        ruleName: String,
        browser: BrowserInfo,
        status: RouteStatus,
        error: String?
    ) -> RouteResult {
        RouteResult(
            timestamp: Date(),
            originalURL: url.absoluteString,
            host: host,
            matchedRuleName: ruleName,
            targetBrowserName: browser.name,
            targetBrowserBundleID: browser.bundleID,
            status: status,
            errorMessage: error
        )
    }

    private func safariBrowser() -> BrowserInfo {
        browserScanner.browser(name: BrowserInfo.safariName, bundleID: BrowserInfo.safariBundleID)
    }

    private func isHTTPURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        return scheme == "http" || scheme == "https"
    }
}
