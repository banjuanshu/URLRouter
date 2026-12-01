//
//  RouteResult.swift
//  URLRouter
//

import Foundation

enum RouteStatus: String, Codable {
    case success
    case noMatchedRule
    case browserNotFound
    case invalidURL
    case openFailed
}

struct RouteResult: Codable, Equatable {
    let timestamp: Date
    let originalURL: String
    let host: String
    let matchedRuleName: String
    let targetBrowserName: String
    let targetBrowserBundleID: String
    let status: RouteStatus
    let errorMessage: String?

    static let empty = RouteResult(
        timestamp: Date(),
        originalURL: "-",
        host: "-",
        matchedRuleName: "-",
        targetBrowserName: "-",
        targetBrowserBundleID: "-",
        status: .success,
        errorMessage: "等待接收外部 URL"
    )
}
