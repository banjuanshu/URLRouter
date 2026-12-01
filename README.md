# URLRouter

一款使用 SwiftUI 和 AppKit 编写的 macOS 链接路由工具。将 URLRouter 设为默认浏览器后，它会根据本地规则，把链接交给指定浏览器打开。

## 功能

- 支持精确域名、域名及其子域名、主机名包含文本、完整 URL 正则表达式四种匹配方式。
- 按优先级匹配，使用第一条启用且命中的规则。
- 未命中规则或暂停路由时，使用配置的回退浏览器；目标浏览器不可用时尝试 Safari。
- 检测 Safari、Chrome、Chrome Canary、Edge、Firefox、Arc 和 Brave 的安装状态。
- 提供菜单栏入口、登录时启动、规则 JSON 导入导出和最近一次路由结果。
- 支持接收本地文件 URL；文件 URL 仅参与正则规则匹配。

## 环境要求

- macOS 26.5 或更高版本（当前工程部署目标）。
- Xcode；本项目使用 Xcode 27.2 验证构建。
- 无第三方依赖。

## 从源码构建

```sh
git clone https://github.com/banjuanshu/URLRouter.git
cd URLRouter
open URLRouter.xcodeproj
```

在 Xcode 中选择 `URLRouter` Scheme 和 `My Mac`。本地运行可使用 `Sign to Run Locally`；需要开发者签名时，在 Signing & Capabilities 中选择自己的 Team，并按需修改 Bundle Identifier。

也可以使用命令行构建本地签名版本：

```sh
xcodebuild -project URLRouter.xcodeproj \
  -scheme URLRouter \
  -configuration Release \
  -destination 'platform=macOS' \
  -derivedDataPath build \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= build
```

产物位于 `build/Build/Products/Release/URLRouter.app`。本地签名构建不包含 Developer ID 公证；对外分发时需要自行完成签名和公证。

## 使用方法

1. 启动应用，点击菜单栏图标，选择 **Open Settings**。
2. 在 **General** 中选择回退浏览器，并点击 **Set as Default**，完成 macOS 的确认。
3. 在 **Rules** 中添加规则，选择匹配类型、匹配内容和目标浏览器。优先级靠前的规则先匹配。
4. 从其他应用打开网页链接，即可按规则分发。已经在浏览器内部打开的链接不一定经过系统默认浏览器处理。

示例：将 `github.com` 配置为 **Domain Suffix**，目标浏览器设为 Chrome；`github.com` 和它的子域名都会命中。

隐藏菜单栏图标后，可重新打开应用进入设置。暂停路由会把收到的链接交给回退浏览器。停止使用时，在 macOS 系统设置中改回其他默认浏览器。

## 本地数据与隐私

规则和设置分别保存在应用数据目录中的 `rules.json` 和 `settings.json`，可通过 **Advanced → Open Configuration Folder** 定位。沙盒与本地构建的实际数据路径可能不同，请以应用内显示路径为准。

URLRouter 不上传链接、规则或使用数据，不包含广告或分析 SDK。最近一次路由结果仅保存在内存中；打开链接时，完整 URL 会交给目标浏览器。导出的规则文件包含匹配条件，分享前请自行检查。

## 项目结构

```text
URLRouter/
  App/         应用入口、菜单栏和设置窗口
  Models/      规则、浏览器和路由结果
  Services/    路由、配置存储、浏览器检测和系统集成
  Views/       SwiftUI 设置界面
  Utilities/   应用信息、错误和本地目录工具
  Assets.xcassets/
URLRouter.xcodeproj/
```

问题和建议请提交到 [GitHub Issues](https://github.com/banjuanshu/URLRouter/issues)。

## 许可证

[MIT](LICENSE) © 2026 banjuanshu
