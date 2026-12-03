import Foundation

/// 一条 `clickboom://preset` 分享链接解析后的结果。
/// payload 已经过版本、字段范围与枚举校验，可以直接交给 PresetArchiveCodec.merge。
struct PresetDeepLink: Identifiable, Equatable {
    let preset: PresetSnapshot
    let sender: String?

    var id: UUID { preset.id }

    /// 导入确认页展示的「来自谁 / 名称 / 主要参数」摘要。
    var summaryText: String {
        var lines: [String] = []
        lines.append("来自：\(sender ?? "未署名")")
        lines.append("名称：\(preset.name)")
        let effectTitle = EffectStyle(rawValue: preset.effect)?.title ?? preset.effect
        lines.append(
            "效果：\(effectTitle) · \(preset.colorHex) · \(preset.count) 粒 · 大小 \(Self.number(preset.size)) · 半径 \(Self.number(preset.radius))"
        )
        lines.append(
            "动画：\(Self.number(preset.durationMs)) 毫秒 · 缩放 \(Self.number(preset.scale))×"
        )

        if preset.trailEnabled == true {
            var trail = "拖尾："
            if let style = preset.trailStyle, let title = TrailStyle(rawValue: style)?.title {
                trail += title
            } else {
                trail += "开"
            }
            if preset.trailFollowsColor == true {
                trail += " · 跟随主色"
            } else if let color = preset.trailColorHex {
                trail += " · \(color)"
            }
            if let width = preset.trailWidth { trail += " · 宽 \(Self.number(width))" }
            if let opacity = preset.trailOpacity { trail += " · 透明度 \(Self.percent(opacity))" }
            lines.append(trail)
        }

        if preset.spotlightEnabled == true {
            var spotlight = "聚光环：开"
            if let color = preset.spotlightColorHex { spotlight += " · \(color)" }
            if let size = preset.spotlightSize { spotlight += " · 直径 \(Self.number(size))" }
            if let opacity = preset.spotlightOpacity { spotlight += " · 透明度 \(Self.percent(opacity))" }
            lines.append(spotlight)
        }

        if preset.distinguishMouseButtons == true,
           preset.rightClickColorHex != nil || preset.middleClickColorHex != nil {
            var buttons = "鼠标按键分色"
            if let color = preset.rightClickColorHex { buttons += " · 右键 \(color)" }
            if let color = preset.middleClickColorHex { buttons += " · 中键 \(color)" }
            lines.append(buttons)
        }

        return lines.joined(separator: "\n")
    }

    private static func number(_ value: Double) -> String {
        if value == value.rounded() { return String(Int(value)) }
        return String(format: "%.1f", value)
    }

    private static func percent(_ value: Double) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}

/// 深链校验失败的原因；文案直接给用户看，不吞掉具体是哪一项不合法。
enum PresetDeepLinkError: LocalizedError, Equatable {
    case malformedURL
    case unsupportedScheme(String)
    case unsupportedHost(String)
    case urlTooLong(Int)
    case missingField(String)
    case unsupportedVersion(String)
    case invalidBase64
    case invalidJSON(String)
    case outOfRange(String)
    case invalidValue(String)

    var errorDescription: String? {
        switch self {
        case .malformedURL:
            return "链接格式不正确，无法解析"
        case .unsupportedScheme(let scheme):
            return "不是 ClickBoom 的分享链接（协议是 \(scheme)）"
        case .unsupportedHost(let host):
            return "分享链接缺少 preset 段（收到的是 \(host)）"
        case .urlTooLong(let length):
            return "分享链接有 \(length) 字节，超过 \(PresetDeepLinkCodec.maxURLLength / 1024) KB 上限"
        case .missingField(let field):
            return "分享链接缺少 \(field) 参数"
        case .unsupportedVersion(let version):
            return "分享链接版本 \(version) 暂不支持，当前是 v\(PresetDeepLinkCodec.currentVersion)"
        case .invalidBase64:
            return "预设数据不是合法的 base64url"
        case .invalidJSON(let detail):
            return "预设数据不是合法的预设 JSON：\(detail)"
        case .outOfRange(let detail):
            return "预设参数超出允许范围：\(detail)"
        case .invalidValue(let detail):
            return "预设参数不合法：\(detail)"
        }
    }
}

/// `clickboom://preset?id=…&name=…&from=…&v=1&data=…`
///
/// - `v` 是链接格式版本，与 `PresetArchive.currentSchemaVersion` 独立；
/// - `data` 是 base64url（无填充）编码的 `PresetSnapshot` JSON；
/// - 外部链接一律当不可信数据：限长、限版本、逐字段校验，失败就带原因拒绝；
/// - 不使用 `NSKeyedUnarchiver`，只走 `JSONDecoder`。
enum PresetDeepLinkCodec {
    static let scheme = "clickboom"
    static let host = "preset"
    static let currentVersion = 1
    static let maxURLLength = 8 * 1024
    static let maxNameLength = 80
    static let maxSenderLength = 40

    private static let payloadVersionKey = "v"
    private static let payloadIDKey = "id"
    private static let payloadNameKey = "name"
    private static let payloadSenderKey = "from"
    private static let payloadDataKey = "data"

    // MARK: - 生成

    /// 把一套参数编码成可分享的链接。编码前先按导入规则清洗，
    /// 保证「能分享出去的链接一定回得来」。
    static func encode(_ preset: PresetSnapshot, sender: String? = nil) throws -> URL {
        var snapshot = PresetArchiveCodec.sanitize(preset)
        snapshot.isFavorite = nil
        snapshot.lastUsedAt = nil

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        let payload = try encoder.encode(snapshot)

        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        var items: [URLQueryItem] = [
            URLQueryItem(name: payloadVersionKey, value: String(currentVersion)),
            URLQueryItem(name: payloadIDKey, value: snapshot.id.uuidString),
            URLQueryItem(name: payloadNameKey, value: snapshot.name),
            URLQueryItem(name: payloadDataKey, value: base64URL(payload))
        ]
        if let sender = sanitizedSender(sender) {
            items.insert(URLQueryItem(name: payloadSenderKey, value: sender), at: 3)
        }
        components.queryItems = items

        guard let url = components.url else {
            throw PresetDeepLinkError.malformedURL
        }
        let length = url.absoluteString.utf8.count
        guard length <= maxURLLength else {
            throw PresetDeepLinkError.urlTooLong(length)
        }
        return url
    }

    // MARK: - 解析

    static func decode(_ url: URL) throws -> PresetDeepLink {
        let length = url.absoluteString.utf8.count
        guard length <= maxURLLength else {
            throw PresetDeepLinkError.urlTooLong(length)
        }
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw PresetDeepLinkError.malformedURL
        }
        guard let scheme = components.scheme?.lowercased(), scheme == Self.scheme else {
            throw PresetDeepLinkError.unsupportedScheme(components.scheme ?? "空")
        }
        guard let host = components.host?.lowercased(), host == Self.host else {
            throw PresetDeepLinkError.unsupportedHost(components.host ?? "空")
        }

        var query: [String: String] = [:]
        for item in components.queryItems ?? [] {
            guard let value = item.value else { continue }
            if query[item.name] == nil { query[item.name] = value }
        }

        guard let rawVersion = query[payloadVersionKey]?.trimmingCharacters(in: .whitespaces),
              !rawVersion.isEmpty else {
            throw PresetDeepLinkError.missingField(payloadVersionKey)
        }
        guard let version = Int(rawVersion) else {
            throw PresetDeepLinkError.unsupportedVersion(rawVersion)
        }
        guard version == currentVersion else {
            throw PresetDeepLinkError.unsupportedVersion(rawVersion)
        }

        guard let rawID = query[payloadIDKey], !rawID.isEmpty else {
            throw PresetDeepLinkError.missingField(payloadIDKey)
        }
        guard let id = UUID(uuidString: rawID) else {
            throw PresetDeepLinkError.invalidValue("id 不是有效的 UUID")
        }

        guard let rawName = query[payloadNameKey] else {
            throw PresetDeepLinkError.missingField(payloadNameKey)
        }
        let name = String(
            rawName
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .prefix(maxNameLength)
        )
        guard !name.isEmpty else {
            throw PresetDeepLinkError.invalidValue("预设名称为空")
        }

        guard let token = query[payloadDataKey], !token.isEmpty else {
            throw PresetDeepLinkError.missingField(payloadDataKey)
        }
        guard let payload = data(fromBase64URL: token) else {
            throw PresetDeepLinkError.invalidBase64
        }

        var preset: PresetSnapshot
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            preset = try decoder.decode(PresetSnapshot.self, from: payload)
        } catch let DecodingError.keyNotFound(key, _) {
            throw PresetDeepLinkError.missingField(key.stringValue)
        } catch let DecodingError.typeMismatch(_, context) {
            let field = context.codingPath.last?.stringValue ?? "字段"
            throw PresetDeepLinkError.invalidValue("\(field) 类型不正确")
        } catch let DecodingError.valueNotFound(_, context) {
            let field = context.codingPath.last?.stringValue ?? "字段"
            throw PresetDeepLinkError.missingField(field)
        } catch {
            throw PresetDeepLinkError.invalidJSON("JSON 结构不完整或字段类型不符（可能被截断）")
        }

        guard preset.id == id else {
            throw PresetDeepLinkError.invalidValue("链接 id 与预设数据不一致")
        }
        // 外部链接不能顺手把预设标成收藏，也不能伪造「最近使用」。
        preset.isFavorite = nil
        preset.lastUsedAt = nil
        preset.name = name
        preset = try validated(preset)

        return PresetDeepLink(preset: preset, sender: sanitizedSender(query[payloadSenderKey]))
    }

    // MARK: - 字段校验

    /// 与 `PresetArchiveCodec.sanitize` 的兜底不同：分享链接是外部输入，
    /// 超范围直接拒绝并说明是哪一项，而不是悄悄夹到边界。
    static func validated(_ raw: PresetSnapshot) throws -> PresetSnapshot {
        var preset = raw

        guard EffectStyle(rawValue: preset.effect) != nil else {
            throw PresetDeepLinkError.invalidValue("effect = \(preset.effect)")
        }
        guard let color = normalizedHex(preset.colorHex) else {
            throw PresetDeepLinkError.invalidValue("colorHex = \(preset.colorHex)")
        }
        preset.colorHex = color

        try requireRange(3...20, preset.count, "count（粒子数）")
        try requireRange(1...30, preset.size, "size（大小）")
        try requireRange(5...100, preset.radius, "radius（半径）")
        try requireRange(100...2000, preset.durationMs, "durationMs（时长）")
        try requireRange(0.5...5, preset.scale, "scale（缩放）")

        guard preset.emoji.count <= 64 else {
            throw PresetDeepLinkError.outOfRange("emoji 超过 64 个字符")
        }
        if preset.emoji.isEmpty { preset.emoji = "✨" }

        if let style = preset.trailStyle {
            guard TrailStyle(rawValue: style) != nil else {
                throw PresetDeepLinkError.invalidValue("trailStyle = \(style)")
            }
        }
        if let trigger = preset.trailTriggerMode {
            guard TrailTriggerMode(rawValue: trigger) != nil else {
                throw PresetDeepLinkError.invalidValue("trailTriggerMode = \(trigger)")
            }
        }
        if let color = preset.trailColorHex {
            guard let value = normalizedHex(color) else {
                throw PresetDeepLinkError.invalidValue("trailColorHex = \(color)")
            }
            preset.trailColorHex = value
        }
        if let width = preset.trailWidth {
            try requireRange(2...30, width, "trailWidth（拖尾粗细）")
        }
        if let opacity = preset.trailOpacity {
            try requireRange(0.2...1, opacity, "trailOpacity（拖尾透明度）")
        }
        if let lifetime = preset.trailLifetimeMs {
            try requireRange(200...2000, lifetime, "trailLifetimeMs（拖尾停留）")
        }

        if let color = preset.spotlightColorHex {
            guard let value = normalizedHex(color) else {
                throw PresetDeepLinkError.invalidValue("spotlightColorHex = \(color)")
            }
            preset.spotlightColorHex = value
        }
        if let size = preset.spotlightSize {
            try requireRange(36...140, size, "spotlightSize（聚光环直径）")
        }
        if let opacity = preset.spotlightOpacity {
            try requireRange(0.15...1, opacity, "spotlightOpacity（聚光环透明度）")
        }

        if let color = preset.rightClickColorHex {
            guard let value = normalizedHex(color) else {
                throw PresetDeepLinkError.invalidValue("rightClickColorHex = \(color)")
            }
            preset.rightClickColorHex = value
        }
        if let color = preset.middleClickColorHex {
            guard let value = normalizedHex(color) else {
                throw PresetDeepLinkError.invalidValue("middleClickColorHex = \(color)")
            }
            preset.middleClickColorHex = value
        }

        return preset
    }

    private static func requireRange<T: Comparable>(
        _ range: ClosedRange<T>,
        _ value: T,
        _ field: String
    ) throws {
        guard range.contains(value) else {
            throw PresetDeepLinkError.outOfRange("\(field) = \(value)，允许 \(range.lowerBound)…\(range.upperBound)")
        }
    }

    /// `#RRGGBB`；不带 # 也接受，返回统一大写。
    static func normalizedHex(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let hex = value.hasPrefix("#") ? String(value.dropFirst()) : value
        guard hex.count == 6, hex.allSatisfy(\.isHexDigit) else { return nil }
        return "#\(hex.uppercased())"
    }

    static func sanitizedSender(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let scalars = raw.unicodeScalars.filter { !CharacterSet.controlCharacters.contains($0) }
        let cleaned = String(String.UnicodeScalarView(scalars))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        return String(cleaned.prefix(maxSenderLength))
    }

    // MARK: - base64url

    static func base64URL(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func data(fromBase64URL token: String) -> Data? {
        var value = token
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
            .replacingOccurrences(of: "=", with: "")
        guard !value.isEmpty else { return nil }
        let remainder = value.count % 4
        if remainder > 0 { value += String(repeating: "=", count: 4 - remainder) }
        return Data(base64Encoded: value)
    }
}

/// 导入确认 sheet 的状态：合法链接给摘要，非法链接给拒绝原因。
enum PresetDeepLinkPrompt: Identifiable {
    case ready(PresetDeepLink, note: String?)
    case rejected(String)

    var id: String {
        switch self {
        case .ready(let link, _): return "ready-\(link.preset.id.uuidString)"
        case .rejected(let reason): return "rejected-\(reason)"
        }
    }
}

/// AppDelegate 收到 URL 后统一走这里：解析、写待确认状态、把面板带出来。
enum PresetDeepLinkRouter {
    /// 纯解析：从一批 URL 里挑出第一条合法链接，或保留首个失败原因。
    /// 与 UI、单例状态解耦，方便单测；返回 nil 表示这批 URL 里没有 clickboom 链接。
    static func resolve(_ urls: [URL]) -> PresetDeepLinkPrompt? {
        guard !urls.isEmpty else { return nil }
        let candidates = urls.filter { $0.scheme?.lowercased() == PresetDeepLinkCodec.scheme }
        guard !candidates.isEmpty else { return nil }

        var first: PresetDeepLink?
        var failures: [PresetDeepLinkError] = []
        for url in candidates {
            do {
                let link = try PresetDeepLinkCodec.decode(url)
                if first == nil { first = link }
            } catch let error as PresetDeepLinkError {
                failures.append(error)
            } catch {
                failures.append(.invalidJSON("JSON 结构不完整或字段类型不符（可能被截断）"))
            }
        }

        if let first {
            return .ready(first, note: note(candidates: candidates.count, failures: failures.count))
        }
        return failures.first.map { .rejected($0.localizedDescription) }
    }

    /// 多条链接一起进来时才需要提示：说清只处理了第一条，以及跳过了几条坏链接。
    static func note(candidates: Int, failures: Int) -> String? {
        var parts: [String] = []
        if candidates > 1 {
            parts.append("一次收到 \(candidates) 条链接，只处理第一条。")
        }
        if failures > 0 {
            parts.append(failures == 1 ? "另有 1 条链接无法识别，已跳过。" : "另有 \(failures) 条链接无法识别，已跳过。")
        }
        return parts.isEmpty ? nil : parts.joined()
    }

    static func handle(_ urls: [URL]) {
        guard let prompt = resolve(urls) else { return }
        let appState = AppState.shared
        // 旧的导入 / 导出提示和待确认的 JSON 导入都会占用窗口的 sheet 位置，
        // 先把它们收掉，深链确认才能立刻出现，而不是等用户手动关掉提示。
        appState.presetTransferNotice = nil
        appState.pendingPresetImport = nil
        appState.presetImportPreview = ""
        appState.pendingPresetDeepLinkPrompt = prompt
        // 面板已经开着时 show() 是幂等的；关着时由它带出来。
        PanelPresenter.shared.show()
    }
}
