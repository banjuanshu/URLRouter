//
//  SettingsStore.swift
//  URLRouter
//

import Combine
import Foundation

final class SettingsStore: ObservableObject {
    static let shared = SettingsStore()

    @Published private(set) var settings: AppSettings = .defaults
    @Published var errorMessage: ErrorMessage?

    let settingsFileURL: URL

    private let fileManager: FileManager
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        settingsFileURL = fileManager.urlRouterApplicationSupportDirectory.appendingPathComponent("settings.json")
        load()
    }

    func update(_ transform: (inout AppSettings) -> Void) {
        var updated = settings
        transform(&updated)
        settings = updated
        save()
    }

    func load() {
        guard fileManager.fileExists(atPath: settingsFileURL.path) else {
            settings = .defaults
            save()
            return
        }

        do {
            let loadedSettings = try decoder.decode(AppSettings.self, from: Data(contentsOf: settingsFileURL))
            settings = migratedSettingsIfNeeded(loadedSettings)
            errorMessage = nil
            if settings != loadedSettings {
                save()
            }
        } catch {
            settings = .defaults
            errorMessage = AppError.jsonDecodeFailed(settingsFileURL, error).userMessage
        }
    }

    func save() {
        do {
            _ = try fileManager.ensureURLRouterApplicationSupportDirectory()
            let data = try encoder.encode(settings)
            try data.write(to: settingsFileURL, options: .atomic)
            errorMessage = nil
        } catch let appError as AppError {
            errorMessage = appError.userMessage
        } catch {
            errorMessage = AppError.fileWriteFailed(settingsFileURL, error).userMessage
        }
    }

    private func migratedSettingsIfNeeded(_ loadedSettings: AppSettings) -> AppSettings {
        var migratedSettings = loadedSettings
        if migratedSettings.fallbackBrowserBundleID == BrowserInfo.safariBundleID,
           migratedSettings.fallbackBrowserName == BrowserInfo.safariName {
            migratedSettings.fallbackBrowserBundleID = BrowserInfo.chromeBundleID
            migratedSettings.fallbackBrowserName = BrowserInfo.chromeName
        }
        return migratedSettings
    }
}
