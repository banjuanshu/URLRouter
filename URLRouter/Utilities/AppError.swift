//
//  AppError.swift
//  URLRouter
//

import Foundation

struct ErrorMessage: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let message: String
    let debugDescription: String?

    init(_ title: String, message: String, debugDescription: String? = nil) {
        self.title = title
        self.message = message
        self.debugDescription = debugDescription
    }
}

enum AppError: LocalizedError {
    case invalidURL
    case invalidRule(String)
    case browserNotFound(String)
    case openFailed(String)
    case fileReadFailed(URL, Error)
    case fileWriteFailed(URL, Error)
    case directoryCreationFailed(URL, Error)
    case jsonDecodeFailed(URL, Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL 无效或缺少 host"
        case .invalidRule(let message):
            return message
        case .browserNotFound(let name):
            return "找不到浏览器：\(name)"
        case .openFailed(let name):
            return "无法使用 \(name) 打开 URL"
        case .fileReadFailed:
            return "读取配置文件失败"
        case .fileWriteFailed:
            return "保存配置文件失败"
        case .directoryCreationFailed:
            return "创建配置目录失败"
        case .jsonDecodeFailed:
            return "配置文件格式损坏"
        }
    }

    var userMessage: ErrorMessage {
        switch self {
        case .fileReadFailed(let url, let error),
             .fileWriteFailed(let url, let error),
             .directoryCreationFailed(let url, let error),
             .jsonDecodeFailed(let url, let error):
            return ErrorMessage(
                errorDescription ?? "操作失败",
                message: "请在 Advanced 页面查看配置路径，必要时重置默认配置。",
                debugDescription: "\(url.path): \(error.localizedDescription)"
            )
        default:
            return ErrorMessage(
                errorDescription ?? "操作失败",
                message: "操作没有完成，请检查设置后重试。"
            )
        }
    }
}
