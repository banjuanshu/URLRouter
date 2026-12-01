//
//  DefaultBrowserService.swift
//  URLRouter
//  https://www.baidu.com
//  https://www.apple.com
//

import AppKit
import CoreServices
import Foundation

struct DefaultBrowserStatus: Equatable {
    let appBundleIdentifier: String
    let httpHandlerBundleIdentifier: String?
    let httpsHandlerBundleIdentifier: String?

    var isHTTPHandled: Bool { httpHandlerBundleIdentifier == appBundleIdentifier }
    var isHTTPSHandled: Bool { httpsHandlerBundleIdentifier == appBundleIdentifier }
    var isDefaultBrowser: Bool { isHTTPHandled && isHTTPSHandled }
}

struct DefaultBrowserSetResult {
    let status: DefaultBrowserStatus
    let httpStatus: OSStatus
    let httpsStatus: OSStatus
    let httpErrorMessage: String?
    let httpsErrorMessage: String?

    var isSuccess: Bool {
        httpStatus == noErr && httpsStatus == noErr && httpErrorMessage == nil && httpsErrorMessage == nil && status.isDefaultBrowser
    }
}

struct DefaultBrowserService {
    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func setAsDefaultBrowser(completion: @escaping (DefaultBrowserSetResult) -> Void) {
        guard let bundleIdentifier = bundle.bundleIdentifier else {
            completion(DefaultBrowserSetResult(
                status: currentDefaultBrowser(),
                httpStatus: kLSApplicationNotFoundErr,
                httpsStatus: kLSApplicationNotFoundErr,
                httpErrorMessage: "Could not read URLRouter bundle identifier.",
                httpsErrorMessage: "Could not read URLRouter bundle identifier."
            ))
            return
        }

        LSRegisterURL(bundle.bundleURL as CFURL, true)

        if #available(macOS 12.0, *) {
            setDefaultApplicationWithWorkspace(completion: completion)
        } else {
            let httpStatus = LSSetDefaultHandlerForURLScheme("http" as CFString, bundleIdentifier as CFString)
            let httpsStatus = LSSetDefaultHandlerForURLScheme("https" as CFString, bundleIdentifier as CFString)
            completion(DefaultBrowserSetResult(
                status: currentDefaultBrowser(),
                httpStatus: httpStatus,
                httpsStatus: httpsStatus,
                httpErrorMessage: nil,
                httpsErrorMessage: nil
            ))
        }
    }

    func currentDefaultBrowser() -> DefaultBrowserStatus {
        DefaultBrowserStatus(
            appBundleIdentifier: bundle.bundleIdentifier ?? "-",
            httpHandlerBundleIdentifier: defaultHandler(for: "http"),
            httpsHandlerBundleIdentifier: defaultHandler(for: "https")
        )
    }

    func applicationName(for bundleIdentifier: String?) -> String {
        guard let bundleIdentifier else { return "未设置" }
        guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) else {
            return bundleIdentifier
        }
        let bundle = Bundle(url: appURL)
        return bundle?.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ??
            bundle?.object(forInfoDictionaryKey: "CFBundleName") as? String ??
            appURL.deletingPathExtension().lastPathComponent
    }

    private func defaultHandler(for scheme: String) -> String? {
        LSCopyDefaultHandlerForURLScheme(scheme as CFString)?.takeRetainedValue() as String?
    }

    @available(macOS 12.0, *)
    private func setDefaultApplicationWithWorkspace(completion: @escaping (DefaultBrowserSetResult) -> Void) {
        let appURL = bundle.bundleURL
        let workspace = NSWorkspace.shared

        workspace.setDefaultApplication(at: appURL, toOpenURLsWithScheme: "http") { httpError in
            workspace.setDefaultApplication(at: appURL, toOpenURLsWithScheme: "https") { httpsError in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    completion(DefaultBrowserSetResult(
                        status: currentDefaultBrowser(),
                        httpStatus: httpError == nil ? noErr : OSStatus((httpError as NSError?)?.code ?? -1),
                        httpsStatus: httpsError == nil ? noErr : OSStatus((httpsError as NSError?)?.code ?? -1),
                        httpErrorMessage: httpError?.localizedDescription,
                        httpsErrorMessage: httpsError?.localizedDescription
                    ))
                }
            }
        }
    }
}
