//
//  LoginItemService.swift
//  URLRouter
//

import AppKit
import Combine
import Foundation
import ServiceManagement

@MainActor
final class LoginItemService: ObservableObject {
    static let shared = LoginItemService()

    @Published private(set) var status: SMAppService.Status
    @Published var errorMessage: ErrorMessage?

    private let service: SMAppService

    private init(service: SMAppService = .mainApp) {
        self.service = service
        self.status = service.status
    }

    var isEnabledInUI: Bool {
        status == .enabled || status == .requiresApproval
    }

    var canToggle: Bool {
        true
    }

    var statusText: String {
        switch status {
        case .enabled:
            return "Enabled"
        case .notRegistered:
            return "Off"
        case .requiresApproval:
            return "Needs Approval"
        case .notFound:
            return "Off"
        @unknown default:
            return "Unknown"
        }
    }

    var subtitle: String {
        switch status {
        case .enabled:
            return "URLRouter will start automatically when you log in."
        case .notRegistered:
            return "Start URLRouter automatically after you log in."
        case .requiresApproval:
            return "Finish enabling URLRouter in System Settings > General > Login Items."
        case .notFound:
            return "Start URLRouter automatically after you log in. If macOS rejects this build, move URLRouter to Applications and try again."
        @unknown default:
            return "The current login item status could not be determined."
        }
    }

    func refresh() {
        status = service.status
        if status != .requiresApproval {
            errorMessage = nil
        }
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
            refresh()
            if status == .requiresApproval {
                errorMessage = ErrorMessage(
                    "Login Item Needs Approval",
                    message: "macOS requires approval before URLRouter can launch at login. Open System Settings > General > Login Items and allow URLRouter."
                )
            }
        } catch {
            refresh()
            errorMessage = ErrorMessage(
                "Login Item Update Failed",
                message: "URLRouter could not update the login item setting. If you are running a development build, move URLRouter to Applications and try again.",
                debugDescription: error.localizedDescription
            )
        }
    }

    func openLoginItemsSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}
