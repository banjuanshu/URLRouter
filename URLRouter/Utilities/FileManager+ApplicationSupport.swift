//
//  FileManager+ApplicationSupport.swift
//  URLRouter
//

import Foundation

extension FileManager {
    var urlRouterApplicationSupportDirectory: URL {
        urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("URLRouter", isDirectory: true)
    }

    func ensureURLRouterApplicationSupportDirectory() throws -> URL {
        let directoryURL = urlRouterApplicationSupportDirectory
        do {
            try createDirectory(at: directoryURL, withIntermediateDirectories: true)
            return directoryURL
        } catch {
            throw AppError.directoryCreationFailed(directoryURL, error)
        }
    }
}
