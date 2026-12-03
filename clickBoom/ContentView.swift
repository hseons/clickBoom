import SwiftUI
import Combine
import CoreGraphics
import ServiceManagement
import Carbon
import UniformTypeIdentifiers
import os

// MARK: - 点击效果样式
enum EffectStyle: String, CaseIterable, Identifiable {
    case spark
    case ripple
    case burst
    case confetti
    case emoji
    case wave
    case starflare
    case pixel
    case hearts
    case firework
    case bolt

    var id: String { rawValue }

    var title: String {
        switch self {
        case .spark: return "火花"
        case .ripple: return "圆环"
        case .burst: return "光线"
        case .confetti: return "彩纸"
        case .emoji: return "表情"
        case .wave: return "水波"
        case .starflare: return "星芒"
        case .pixel: return "像素"
        case .hearts: return "爱心"
        case .firework: return "烟花"
        case .bolt: return "闪电"
        }
    }

    var icon: String {
        switch self {
        case .spark: return "sparkles"
        case .ripple: return "circle.dotted"
        case .burst: return "line.3.horizontal"
        case .confetti: return "square.grid.2x2"
        case .emoji: return "face.smiling"
        case .wave: return "water.waves"
        case .starflare: return "sparkle"
        case .pixel: return "square.grid.3x3.fill"
        case .hearts: return "heart.fill"
        case .firework: return "fireworks"
        case .bolt: return "bolt.fill"
        }
    }

    /// 一句话说明，帮助用户在视觉网格里快速挑选
    var subtitle: String {
        switch self {
        case .spark: return "短线条四散"
        case .ripple: return "圆弧向外展开"
        case .burst: return "细光线快速划过"
        case .confetti: return "彩纸轻轻飘落"
        case .emoji: return "弹出随机表情"
        case .wave: return "三圈涟漪扩散"
        case .starflare: return "镜头星芒高光"
        case .pixel: return "8-bit 方块飞散"
        case .hearts: return "爱心错峰上浮"
        case .firework: return "拖尾焰火炸开"
        case .bolt: return "锯齿电弧闪现"
        }
    }
}

enum TrailStyle: String, CaseIterable, Identifiable {
    case classic
    case brush
    case neon
    case comet
    case ribbon
    case stardust

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "光带"
        case .brush: return "毛笔"
        case .neon: return "霓虹"
        case .comet: return "彗星"
        case .ribbon: return "丝带"
        case .stardust: return "星尘"
        }
    }

    var icon: String {
        switch self {
        case .classic: return "scribble.variable"
        case .brush: return "paintbrush.pointed"
        case .neon: return "lightbulb.led"
        case .comet: return "sparkle"
        case .ribbon: return "wind"
        case .stardust: return "sparkles"
        }
    }

    var subtitle: String {
        switch self {
        case .classic: return "柔和渐隐的光带"
        case .brush: return "随快慢变粗细的笔锋"
        case .neon: return "高亮的霓虹灯管"
        case .comet: return "拖着星火的彗星"
        case .ribbon: return "半透明的宽丝带"
        case .stardust: return "散落的星尘光点"
        }
    }
}

enum TrailTriggerMode: String, CaseIterable, Identifiable {
    case always
    case dragging
    case optionKey
    case commandKey

    var id: String { rawValue }

    var title: String {
        switch self {
        case .always: return "始终跟随"
        case .dragging: return "仅拖动时"
        case .optionKey: return "按住 Option"
        case .commandKey: return "按住 Command"
        }
    }
}

enum MouseButtonKind: String {
    case left
    case right
    case middle
}

enum ScenePreset: String, CaseIterable, Identifiable {
    case tutorial
    case recording
    case live
    case minimal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tutorial: return "教程"
        case .recording: return "录屏"
        case .live: return "直播"
        case .minimal: return "极简"
        }
    }

    var icon: String {
        switch self {
        case .tutorial: return "graduationcap.fill"
        case .recording: return "record.circle"
        case .live: return "dot.radiowaves.left.and.right"
        case .minimal: return "circle"
        }
    }
}

enum EffectPreset: String, CaseIterable, Identifiable {
    case standard
    case blue
    case ring
    case confetti
    case cyber
    case fireworks

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: return "默认"
        case .blue: return "蓝光"
        case .ring: return "圆环"
        case .confetti: return "彩纸"
        case .cyber: return "赛博"
        case .fireworks: return "烟花"
        }
    }

    var icon: String {
        switch self {
        case .standard: return "sparkles"
        case .blue: return "circle.fill"
        case .ring: return "circle.dotted"
        case .confetti: return "square.grid.2x2"
        case .cyber: return "bolt.fill"
        case .fireworks: return "fireworks"
        }
    }

    var settings: Settings {
        switch self {
        case .standard:
            return Settings(effect: .spark, color: "#FFFFFF", count: 6, size: 6, radius: 12, durationMs: 280, scale: 0.85)
        case .blue:
            return Settings(effect: .burst, color: "#66E8FF", count: 7, size: 7, radius: 18, durationMs: 360, scale: 0.9)
        case .ring:
            return Settings(effect: .ripple, color: "#63F2CE", count: 6, size: 7, radius: 24, durationMs: 480, scale: 0.85)
        case .confetti:
            return Settings(effect: .confetti, color: "#FF77C8", count: 7, size: 6, radius: 20, durationMs: 520, scale: 0.9)
        case .cyber:
            return Settings(effect: .bolt, color: "#5BE7FF", count: 6, size: 6, radius: 34, durationMs: 420, scale: 1.0)
        case .fireworks:
            return Settings(effect: .firework, color: "#FFB45E", count: 11, size: 5, radius: 46, durationMs: 760, scale: 1.0)
        }
    }

    struct Settings {
        let effect: EffectStyle
        let color: String
        let count: Int
        let size: Double
        let radius: Double
        let durationMs: Double
        let scale: Double
    }
}

// MARK: - 自定义预设
/// 用户保存的一整套外观参数，Codable 后直接存进 UserDefaults。
struct PresetSnapshot: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var effect: String
    var colorHex: String
    var count: Int
    var size: Double
    var radius: Double
    var durationMs: Double
    var scale: Double
    var emoji: String
    // 拖尾参数是 1.1.8 才加入的：全部可选，旧预设解码时缺字段也不会失败。
    var trailEnabled: Bool? = nil
    var trailStyle: String? = nil
    var trailColorHex: String? = nil
    var trailFollowsColor: Bool? = nil
    var trailWidth: Double? = nil
    var trailOpacity: Double? = nil
    var trailLifetimeMs: Double? = nil
    // 1.2 演示增强参数保持可选，旧预设仍可正常解码。
    var trailTriggerMode: String? = nil
    var spotlightEnabled: Bool? = nil
    var spotlightColorHex: String? = nil
    var spotlightSize: Double? = nil
    var spotlightOpacity: Double? = nil
    var distinguishMouseButtons: Bool? = nil
    var rightClickColorHex: String? = nil
    var middleClickColorHex: String? = nil
    // 1.6 管理元数据保持可选，继续兼容 schema v1。
    var isFavorite: Bool? = nil
    var lastUsedAt: Date? = nil
}

struct PresetArchive: Codable {
    static let currentSchemaVersion = 1

    var schemaVersion: Int
    var exportedAt: Date
    var presets: [PresetSnapshot]
}

struct PresetImportSummary {
    let added: Int
    let updated: Int
    let renamed: Int

    var total: Int { added + updated }
}

enum PresetArchiveError: LocalizedError {
    case unsupportedSchema(Int)
    case emptyArchive
    case fileTooLarge

    var errorDescription: String? {
        switch self {
        case .unsupportedSchema(let version):
            return "预设文件版本 \(version) 暂不受支持"
        case .emptyArchive:
            return "预设文件里没有可导入的预设"
        case .fileTooLarge:
            return "预设文件超过 5 MB，已停止导入"
        }
    }
}

// MARK: - 1. 全局状态管理 (AppState)
/// 设置统一用 @Published 保存，再手动写回 UserDefaults。
/// 这样面板、菜单栏和覆盖层读的是同一份状态，改完立刻同步，不会各显示各的。
class AppState: NSObject, ObservableObject {
    static let shared = AppState()

    private enum Key {
        static let isEnabled = "isEnabled"
        static let effectColorHex = "sparkColorHex"
        static let particleSize = "sparkSize"
        static let particleRadius = "sparkRadius"
        static let particleCount = "sparkCount"
        static let durationMs = "duration"
        static let scale = "extraScale"
        static let effectStyleRaw = "effectStyle"
        static let randomEffectEnabled = "randomEffectEnabled"
        static let trailEnabled = "trailEnabled"
        static let trailStyleRaw = "trailStyle"
        static let trailColorHex = "trailColorHex"
        static let trailFollowsColor = "trailFollowsColor"
        static let trailWidth = "trailWidth"
        static let trailOpacity = "trailOpacity"
        static let trailLifetimeMs = "trailLifetime"
        static let trailTriggerModeRaw = "trailTriggerMode"
        static let spotlightEnabled = "spotlightEnabled"
        static let spotlightColorHex = "spotlightColorHex"
        static let spotlightSize = "spotlightSize"
        static let spotlightOpacity = "spotlightOpacity"
        static let distinguishMouseButtons = "distinguishMouseButtons"
        static let rightClickColorHex = "rightClickColorHex"
        static let middleClickColorHex = "middleClickColorHex"
        static let comboBoostEnabled = "comboBoostEnabled"
        static let customEmoji = "customEmoji"
        static let clickTriggerMode = "clickTriggerMode"
        static let rightClickEnabled = "rightClickEnabled"
        static let hotkeyEnabled = "hotkeyEnabled"
        static let hotKeySpec = "hotKeySpec"
        static let excludedApps = "excludedApps"
        static let autoSilenceInFullScreen = "autoSilenceInFullScreen"
        static let quietHoursEnabled = "quietHoursEnabled"
        static let quietHoursStart = "quietHoursStart"
        static let quietHoursEnd = "quietHoursEnd"
        static let quietHoursWeekdays = "quietHoursWeekdays"
        static let quietHoursSkipUntil = "quietHoursSkipUntil"
        static let savedPresets = "savedPresets"
        static let presetImportRecovery = "presetImportRecovery"
        static let appRules = "appRules"
        static let clickSoundEnabled = "clickSoundEnabled"
        static let clickSoundStyleRaw = "clickSoundStyle"
        static let clickSoundVolume = "clickSoundVolume"
        static let keystrokeHUDEnabled = "keystrokeHUDEnabled"
        static let keystrokeHUDSize = "keystrokeHUDSize"
        static let keystrokeHUDPlacement = "keystrokeHUDPlacement"
        static let keystrokeHUDLineCount = "keystrokeHUDLineCount"
        static let keystrokeHUDShowShortcutsOnly = "keystrokeHUDShowShortcutsOnly"
        static let presentationHotKeySpec = "presentationHotKeySpec"
        static let presentationHotkeyEnabled = "presentationHotkeyEnabled"
        static let annotationHotKeySpec = "annotationHotKeySpec"
        static let annotationHotkeyEnabled = "annotationHotkeyEnabled"
        static let annotationAutoEraseEnabled = "annotationAutoEraseEnabled"
        static let annotationAutoEraseSeconds = "annotationAutoEraseSeconds"
        static let magnifierHotKeySpec = "magnifierHotKeySpec"
        static let magnifierHotkeyEnabled = "magnifierHotkeyEnabled"
        static let magnifierZoom = "magnifierZoom"
    }

    private let defaults: UserDefaults

    @Published var isEnabled: Bool = true {
        didSet { defaults.set(isEnabled, forKey: Key.isEnabled) }
    }
    @Published var effectColorHex: String = "#FFFFFF" {
        didSet { defaults.set(effectColorHex, forKey: Key.effectColorHex) }
    }
    @Published var particleSize: Double = 10.0 {
        didSet { defaults.set(particleSize, forKey: Key.particleSize) }
    }
    @Published var particleRadius: Double = 15.0 {
        didSet { defaults.set(particleRadius, forKey: Key.particleRadius) }
    }
    @Published var particleCount: Int = 8 {
        didSet { defaults.set(particleCount, forKey: Key.particleCount) }
    }
    @Published var durationMs: Double = 400.0 {
        didSet { defaults.set(durationMs, forKey: Key.durationMs) }
    }
    @Published var scale: Double = 1.0 {
        didSet { defaults.set(scale, forKey: Key.scale) }
    }
    @Published var effectStyleRaw: String = EffectStyle.spark.rawValue {
        didSet { defaults.set(effectStyleRaw, forKey: Key.effectStyleRaw) }
    }
    @Published var randomEffectEnabled: Bool = false {
        didSet { defaults.set(randomEffectEnabled, forKey: Key.randomEffectEnabled) }
    }
    /// 拖尾是独立开关：打开后无论选哪种点击效果，移动鼠标都会留下光带
    @Published var trailEnabled: Bool = false {
        didSet { defaults.set(trailEnabled, forKey: Key.trailEnabled) }
    }
    /// 拖尾样式：光带 / 毛笔 / 霓虹 / 彗星 / 丝带 / 星尘
    @Published var trailStyleRaw: String = TrailStyle.classic.rawValue {
        didSet { defaults.set(trailStyleRaw, forKey: Key.trailStyleRaw) }
    }
    @Published var trailColorHex: String = "#FFFFFF" {
        didSet { defaults.set(trailColorHex, forKey: Key.trailColorHex) }
    }
    /// 默认跟随点击效果的颜色，关掉后使用拖尾自己的颜色
    @Published var trailFollowsColor: Bool = true {
        didSet { defaults.set(trailFollowsColor, forKey: Key.trailFollowsColor) }
    }
    /// 拖尾基准宽度（点）；实际绘制时再乘样式系数和全局缩放
    @Published var trailWidth: Double = 10.0 {
        didSet { defaults.set(trailWidth, forKey: Key.trailWidth) }
    }
    @Published var trailOpacity: Double = 1.0 {
        didSet { defaults.set(trailOpacity, forKey: Key.trailOpacity) }
    }
    /// 拖尾停留时长（毫秒），与点击效果的 durationMs 解耦
    @Published var trailLifetimeMs: Double = 400.0 {
        didSet { defaults.set(trailLifetimeMs, forKey: Key.trailLifetimeMs) }
    }
    @Published var trailTriggerModeRaw: String = TrailTriggerMode.always.rawValue {
        didSet { defaults.set(trailTriggerModeRaw, forKey: Key.trailTriggerModeRaw) }
    }
    @Published var spotlightEnabled: Bool = false {
        didSet { defaults.set(spotlightEnabled, forKey: Key.spotlightEnabled) }
    }
    @Published var spotlightColorHex: String = "#66E8FF" {
        didSet { defaults.set(spotlightColorHex, forKey: Key.spotlightColorHex) }
    }
    @Published var spotlightSize: Double = 72.0 {
        didSet { defaults.set(spotlightSize, forKey: Key.spotlightSize) }
    }
    @Published var spotlightOpacity: Double = 0.58 {
        didSet { defaults.set(spotlightOpacity, forKey: Key.spotlightOpacity) }
    }
    @Published var distinguishMouseButtons: Bool = false {
        didSet { defaults.set(distinguishMouseButtons, forKey: Key.distinguishMouseButtons) }
    }
    @Published var rightClickColorHex: String = "#FF9F43" {
        didSet { defaults.set(rightClickColorHex, forKey: Key.rightClickColorHex) }
    }
    @Published var middleClickColorHex: String = "#B48CFF" {
        didSet { defaults.set(middleClickColorHex, forKey: Key.middleClickColorHex) }
    }
    @Published var comboBoostEnabled: Bool = false {
        didSet { defaults.set(comboBoostEnabled, forKey: Key.comboBoostEnabled) }
    }
    @Published var customEmoji: String = "✨" {
        didSet { defaults.set(customEmoji, forKey: Key.customEmoji) }
    }
    @Published var clickTriggerMode: ClickTriggerMode = .singleClick {
        didSet { defaults.set(clickTriggerMode.rawValue, forKey: Key.clickTriggerMode) }
    }
    @Published var rightClickEnabled: Bool = true {
        didSet { defaults.set(rightClickEnabled, forKey: Key.rightClickEnabled) }
    }
    @Published var hotkeyEnabled: Bool = true {
        didSet { defaults.set(hotkeyEnabled, forKey: Key.hotkeyEnabled) }
    }
    /// 开关特效的全局快捷键组合，默认 ⌃⌥B
    @Published var hotKeySpec: HotKeySpec = .default {
        didSet { defaults.set(hotKeySpec.storageValue, forKey: Key.hotKeySpec) }
    }
    /// 在这些 App 里静默：不播放点击特效和拖尾（录屏、会议、全屏游戏等）
    @Published var excludedApps: [ExcludedApp] = [] {
        didSet {
            guard let data = try? JSONEncoder().encode(excludedApps) else { return }
            defaults.set(data, forKey: Key.excludedApps)
        }
    }
    /// 前台 App 全屏时自动暂停特效：看电影、演示、录屏时不用手动收起来
    @Published var autoSilenceInFullScreen: Bool = true {
        didSet { defaults.set(autoSilenceInFullScreen, forKey: Key.autoSilenceInFullScreen) }
    }
    /// 免打扰时段：在固定的起止分钟之间自动暂停，跨零点同样支持
    @Published var quietHoursEnabled: Bool = false {
        didSet { defaults.set(quietHoursEnabled, forKey: Key.quietHoursEnabled) }
    }
    @Published var quietHoursStartMinutes: Int = QuietHours.defaultStartMinutes {
        didSet { defaults.set(quietHoursStartMinutes, forKey: Key.quietHoursStart) }
    }
    @Published var quietHoursEndMinutes: Int = QuietHours.defaultEndMinutes {
        didSet { defaults.set(quietHoursEndMinutes, forKey: Key.quietHoursEnd) }
    }
    /// 免打扰生效的日子：位掩码，bit 0 = 周一 … bit 6 = 周日
    @Published var quietHoursWeekdayMask: Int = QuietHours.everyDayMask {
        didSet { defaults.set(quietHoursWeekdayMask, forKey: Key.quietHoursWeekdays) }
    }
    /// 「本次跳过」：临时放行到下一个边界，不改免打扰规则本身
    @Published var quietHoursSkipUntil: Date? {
        didSet {
            if let quietHoursSkipUntil {
                defaults.set(quietHoursSkipUntil, forKey: Key.quietHoursSkipUntil)
            } else {
                defaults.removeObject(forKey: Key.quietHoursSkipUntil)
            }
        }
    }
    @Published var savedPresets: [PresetSnapshot] = [] {
        didSet {
            guard let data = try? JSONEncoder().encode(savedPresets) else { return }
            defaults.set(data, forKey: Key.savedPresets)
        }
    }

    /// 按应用规则（1.12）：静默 / 套用某个预设 / 关拖尾 / 键盘 HUD 是否显示。
    /// 规则是权威数据，excludedApps 由它派生，保证旧逻辑和旧备份继续可用。
    @Published var appRules: [AppRule] = [] {
        didSet {
            guard let data = try? JSONEncoder().encode(appRules) else { return }
            defaults.set(data, forKey: Key.appRules)
            syncExcludedAppsFromRules()
        }
    }
    /// 点击音效：走系统输出，系统录屏默认不收录（需要虚拟声卡）。
    @Published var clickSoundEnabled: Bool = false {
        didSet { defaults.set(clickSoundEnabled, forKey: Key.clickSoundEnabled) }
    }
    @Published var clickSoundStyleRaw: String = ClickSoundStyle.click.rawValue {
        didSet { defaults.set(clickSoundStyleRaw, forKey: Key.clickSoundStyleRaw) }
    }
    @Published var clickSoundVolume: Double = ClickSoundLogic.defaultVolume {
        didSet { defaults.set(clickSoundVolume, forKey: Key.clickSoundVolume) }
    }
    /// 键盘与快捷键 HUD（1.12）
    @Published var keystrokeHUDEnabled: Bool = false {
        didSet { defaults.set(keystrokeHUDEnabled, forKey: Key.keystrokeHUDEnabled) }
    }
    @Published var keystrokeHUDSizeRaw: Int = KeystrokeHUDSize.medium.rawValue {
        didSet { defaults.set(keystrokeHUDSizeRaw, forKey: Key.keystrokeHUDSize) }
    }
    @Published var keystrokeHUDPlacementRaw: String = KeystrokeHUDPlacement.bottomCenter.rawValue {
        didSet { defaults.set(keystrokeHUDPlacementRaw, forKey: Key.keystrokeHUDPlacement) }
    }
    @Published var keystrokeHUDLineCount: Int = 2 {
        didSet { defaults.set(keystrokeHUDLineCount, forKey: Key.keystrokeHUDLineCount) }
    }
    @Published var keystrokeHUDShowShortcutsOnly: Bool = false {
        didSet { defaults.set(keystrokeHUDShowShortcutsOnly, forKey: Key.keystrokeHUDShowShortcutsOnly) }
    }
    /// 演示模式快捷键，默认 ⌃⌥P
    @Published var presentationHotKeySpec: HotKeySpec = .presentationDefault {
        didSet { defaults.set(presentationHotKeySpec.storageValue, forKey: Key.presentationHotKeySpec) }
    }
    @Published var presentationHotkeyEnabled: Bool = true {
        didSet { defaults.set(presentationHotkeyEnabled, forKey: Key.presentationHotkeyEnabled) }
    }
    /// 屏幕标注快捷键，默认 ⌃⌥D
    @Published var annotationHotKeySpec: HotKeySpec = .annotationDefault {
        didSet { defaults.set(annotationHotKeySpec.storageValue, forKey: Key.annotationHotKeySpec) }
    }
    @Published var annotationHotkeyEnabled: Bool = true {
        didSet { defaults.set(annotationHotkeyEnabled, forKey: Key.annotationHotkeyEnabled) }
    }
    /// 标注自动擦除：默认 3 秒，可关闭；秒数限制在 1–10。
    @Published var annotationAutoEraseEnabled: Bool = true {
        didSet { defaults.set(annotationAutoEraseEnabled, forKey: Key.annotationAutoEraseEnabled) }
    }
    @Published var annotationAutoEraseSeconds: Double = AnnotationAutoErase.defaultSeconds {
        didSet {
            let clamped = AnnotationAutoErase.clamped(annotationAutoEraseSeconds)
            if clamped != annotationAutoEraseSeconds {
                annotationAutoEraseSeconds = clamped
                return
            }
            defaults.set(clamped, forKey: Key.annotationAutoEraseSeconds)
        }
    }
    @Published var magnifierHotKeySpec: HotKeySpec = .magnifierDefault {
        didSet { defaults.set(magnifierHotKeySpec.storageValue, forKey: Key.magnifierHotKeySpec) }
    }
    @Published var magnifierHotkeyEnabled: Bool = true {
        didSet { defaults.set(magnifierHotkeyEnabled, forKey: Key.magnifierHotkeyEnabled) }
    }
    @Published var magnifierZoom: Int = 2 {
        didSet {
            if ![2, 4, 6].contains(magnifierZoom) { magnifierZoom = 2; return }
            defaults.set(magnifierZoom, forKey: Key.magnifierZoom)
        }
    }

    @Published private var presetImportRecovery: PresetImportRecovery?

    @Published var comboCount: Int = 0

    /// 演示模式（1.12）：临时跳过全屏静默与免打扰，退出后原样恢复。不写入 UserDefaults。
    @Published private(set) var isPresentationMode = false
    private var presentationSnapshot: PresentationSnapshot?
    /// 屏幕标注（1.13）：标注期间暂停点击特效与键盘 HUD。不写入 UserDefaults。
    @Published private(set) var isAnnotating = false
    /// 预设分享深链（1.13）：待确认的分享链接或拒绝原因，面板出现时用 sheet 展示。不写入 UserDefaults。
    @Published var pendingPresetDeepLinkPrompt: PresetDeepLinkPrompt?
    /// 预设导入 / 导出的结果提示。放在这里而不是视图里，深链接入时才能先把它收掉，
    /// 否则 alert 与深链 sheet 抢同一个窗口，sheet 要等 alert 手动关闭才现身。
    @Published var presetTransferNotice: String?
    /// JSON 导入的待确认数据与预览文案；同上，深链到来时要能主动清掉。
    @Published var pendingPresetImport: Data?
    @Published var presetImportPreview = ""
    /// 当前前台应用被规则要求关拖尾；由 RuntimeController 维护，不持久化。
    var trailSuppressedForCurrentApp = false

    /// 暂停状态的剩余时间；由暂停计时器刷新，用来驱动菜单栏和面板上的倒计时
    @Published private(set) var pauseUntil: Date?
    @Published private(set) var pauseRemaining: TimeInterval = 0
    private var pauseTimer: Timer?

    override convenience init() {
        self.init(defaults: .standard)
    }

    init(defaults: UserDefaults) {
        self.defaults = defaults
        super.init()

        let d = defaults

        if let value = d.object(forKey: Key.isEnabled) as? Bool { isEnabled = value }
        if let value = d.string(forKey: Key.effectColorHex) { effectColorHex = value }
        if let value = d.object(forKey: Key.particleSize) as? NSNumber { particleSize = value.doubleValue }
        if let value = d.object(forKey: Key.particleRadius) as? NSNumber { particleRadius = value.doubleValue }
        if let value = d.object(forKey: Key.particleCount) as? NSNumber { particleCount = value.intValue }
        if let value = d.object(forKey: Key.durationMs) as? NSNumber { durationMs = value.doubleValue }
        if let value = d.object(forKey: Key.scale) as? NSNumber { scale = value.doubleValue }
        if let value = d.string(forKey: Key.effectStyleRaw),
           EffectStyle(rawValue: value) != nil {
            effectStyleRaw = value
        }
        if let value = d.object(forKey: Key.randomEffectEnabled) as? Bool { randomEffectEnabled = value }
        if let value = d.object(forKey: Key.trailEnabled) as? Bool { trailEnabled = value }
        if let value = d.string(forKey: Key.trailStyleRaw),
           TrailStyle(rawValue: value) != nil {
            trailStyleRaw = value
        }
        if let value = d.string(forKey: Key.trailColorHex) { trailColorHex = value }
        if let value = d.object(forKey: Key.trailFollowsColor) as? Bool { trailFollowsColor = value }
        if let value = d.object(forKey: Key.trailWidth) as? NSNumber { trailWidth = value.doubleValue }
        if let value = d.object(forKey: Key.trailOpacity) as? NSNumber { trailOpacity = value.doubleValue }
        if let value = d.object(forKey: Key.trailLifetimeMs) as? NSNumber { trailLifetimeMs = value.doubleValue }
        if let value = d.string(forKey: Key.trailTriggerModeRaw),
           TrailTriggerMode(rawValue: value) != nil {
            trailTriggerModeRaw = value
        }
        if let value = d.object(forKey: Key.spotlightEnabled) as? Bool { spotlightEnabled = value }
        if let value = d.string(forKey: Key.spotlightColorHex) { spotlightColorHex = value }
        if let value = d.object(forKey: Key.spotlightSize) as? NSNumber { spotlightSize = value.doubleValue }
        if let value = d.object(forKey: Key.spotlightOpacity) as? NSNumber { spotlightOpacity = value.doubleValue }
        if let value = d.object(forKey: Key.distinguishMouseButtons) as? Bool { distinguishMouseButtons = value }
        if let value = d.string(forKey: Key.rightClickColorHex) { rightClickColorHex = value }
        if let value = d.string(forKey: Key.middleClickColorHex) { middleClickColorHex = value }
        if let value = d.object(forKey: Key.comboBoostEnabled) as? Bool { comboBoostEnabled = value }
        if let value = d.string(forKey: Key.customEmoji) { customEmoji = value }
        if let rawValue = d.string(forKey: Key.clickTriggerMode), let mode = ClickTriggerMode(rawValue: rawValue) {
            clickTriggerMode = mode
        }
        if let value = d.object(forKey: Key.rightClickEnabled) as? Bool { rightClickEnabled = value }
        if let value = d.object(forKey: Key.hotkeyEnabled) as? Bool { hotkeyEnabled = value }
        if let value = HotKeySpec(storageValue: d.string(forKey: Key.hotKeySpec)) {
            hotKeySpec = value
        }
        if let data = d.data(forKey: Key.excludedApps),
           let decoded = try? JSONDecoder().decode([ExcludedApp].self, from: data) {
            excludedApps = decoded
        }
        if let data = d.data(forKey: Key.appRules),
           let decoded = try? JSONDecoder().decode([AppRule].self, from: data) {
            appRules = decoded
        }
        // 1.11 及更早只存了排除列表：首次升级时把它转成「整应用静默」规则。
        if appRules.isEmpty, !excludedApps.isEmpty {
            appRules = AppRuleLogic.rules(from: excludedApps)
        }
        if let value = d.object(forKey: Key.clickSoundEnabled) as? Bool { clickSoundEnabled = value }
        if let value = d.string(forKey: Key.clickSoundStyleRaw), ClickSoundStyle(rawValue: value) != nil {
            clickSoundStyleRaw = value
        }
        if let value = d.object(forKey: Key.clickSoundVolume) as? NSNumber {
            clickSoundVolume = min(max(value.doubleValue, 0), 1)
        }
        if let value = d.object(forKey: Key.keystrokeHUDEnabled) as? Bool { keystrokeHUDEnabled = value }
        if let value = d.object(forKey: Key.keystrokeHUDSize) as? NSNumber {
            keystrokeHUDSizeRaw = min(max(value.intValue, 0), 2)
        }
        if let value = d.string(forKey: Key.keystrokeHUDPlacement), KeystrokeHUDPlacement(rawValue: value) != nil {
            keystrokeHUDPlacementRaw = value
        }
        if let value = d.object(forKey: Key.keystrokeHUDLineCount) as? NSNumber {
            keystrokeHUDLineCount = min(max(value.intValue, 1), 3)
        }
        if let value = d.object(forKey: Key.keystrokeHUDShowShortcutsOnly) as? Bool {
            keystrokeHUDShowShortcutsOnly = value
        }
        if let value = HotKeySpec(storageValue: d.string(forKey: Key.presentationHotKeySpec)) {
            presentationHotKeySpec = value
        }
        if let value = d.object(forKey: Key.presentationHotkeyEnabled) as? Bool {
            presentationHotkeyEnabled = value
        }
        if let value = HotKeySpec(storageValue: d.string(forKey: Key.annotationHotKeySpec)) {
            annotationHotKeySpec = value
        }
        if let value = d.object(forKey: Key.annotationHotkeyEnabled) as? Bool {
            annotationHotkeyEnabled = value
        }
        if let value = d.object(forKey: Key.annotationAutoEraseEnabled) as? Bool {
            annotationAutoEraseEnabled = value
        }
        if let value = d.object(forKey: Key.annotationAutoEraseSeconds) as? NSNumber {
            annotationAutoEraseSeconds = AnnotationAutoErase.clamped(value.doubleValue)
        }
        if let value = HotKeySpec(storageValue: d.string(forKey: Key.magnifierHotKeySpec)) {
            magnifierHotKeySpec = value
        }
        if let value = d.object(forKey: Key.magnifierHotkeyEnabled) as? Bool {
            magnifierHotkeyEnabled = value
        }
        if let value = d.object(forKey: Key.magnifierZoom) as? NSNumber, [2, 4, 6].contains(value.intValue) {
            magnifierZoom = value.intValue
        }
        if let value = d.object(forKey: Key.autoSilenceInFullScreen) as? Bool {
            autoSilenceInFullScreen = value
        }
        if let value = d.object(forKey: Key.quietHoursEnabled) as? Bool {
            quietHoursEnabled = value
        }
        if let value = d.object(forKey: Key.quietHoursStart) as? NSNumber {
            quietHoursStartMinutes = value.intValue
        }
        if let value = d.object(forKey: Key.quietHoursEnd) as? NSNumber {
            quietHoursEndMinutes = value.intValue
        }
        if let value = d.object(forKey: Key.quietHoursWeekdays) as? NSNumber {
            quietHoursWeekdayMask = value.intValue & QuietHours.everyDayMask
        }
        if let value = d.object(forKey: Key.quietHoursSkipUntil) as? Date {
            quietHoursSkipUntil = value
        }
        if let data = d.data(forKey: Key.savedPresets),
           let decoded = try? JSONDecoder().decode([PresetSnapshot].self, from: data) {
            savedPresets = decoded
        }
        if let data = d.data(forKey: Key.presetImportRecovery) {
            presetImportRecovery = try? JSONDecoder().decode(PresetImportRecovery.self, from: data)
        }
    }

    var effectStyle: Binding<EffectStyle> {
        Binding(
            get: { EffectStyle(rawValue: self.effectStyleRaw) ?? .spark },
            set: { self.effectStyleRaw = $0.rawValue }
        )
    }

    var trailStyle: Binding<TrailStyle> {
        Binding(
            get: { TrailStyle(rawValue: self.trailStyleRaw) ?? .classic },
            set: { self.trailStyleRaw = $0.rawValue }
        )
    }

    var trailTriggerMode: TrailTriggerMode {
        TrailTriggerMode(rawValue: trailTriggerModeRaw) ?? .always
    }

    var clickSoundStyle: ClickSoundStyle {
        ClickSoundStyle(rawValue: clickSoundStyleRaw) ?? .click
    }

    var keystrokeHUDSize: KeystrokeHUDSize {
        KeystrokeHUDSize(rawValue: keystrokeHUDSizeRaw) ?? .medium
    }
    var keystrokeHUDPlacement: KeystrokeHUDPlacement {
        KeystrokeHUDPlacement(rawValue: keystrokeHUDPlacementRaw) ?? .bottomCenter
    }

    /// 拖尾是否真正生效：全局开关打开，且当前应用规则没有把它关掉。
    var isTrailActive: Bool {
        trailEnabled && !trailSuppressedForCurrentApp
    }

    var trailColor: Color {
        let hex = trailFollowsColor ? effectColorHex : trailColorHex
        return Color(hex: hex) ?? .white
    }

    var trailColorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: self.trailColorHex) ?? .white },
            set: { self.trailColorHex = $0.toHex() ?? "#FFFFFF" }
        )
    }

    var effectColor: Binding<Color> {
        Binding(
            get: { Color(hex: self.effectColorHex) ?? .white },
            set: { self.effectColorHex = $0.toHex() ?? "#FFFFFF" }
        )
    }

    var spotlightColorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: self.spotlightColorHex) ?? .cyan },
            set: { self.spotlightColorHex = $0.toHex() ?? "#66E8FF" }
        )
    }

    var rightClickColorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: self.rightClickColorHex) ?? .orange },
            set: { self.rightClickColorHex = $0.toHex() ?? "#FF9F43" }
        )
    }

    var middleClickColorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: self.middleClickColorHex) ?? .purple },
            set: { self.middleClickColorHex = $0.toHex() ?? "#B48CFF" }
        )
    }

    func effectColor(for button: MouseButtonKind) -> Color {
        guard distinguishMouseButtons else { return Color(hex: effectColorHex) ?? .white }
        switch button {
        case .left: return Color(hex: effectColorHex) ?? .white
        case .right: return Color(hex: rightClickColorHex) ?? .orange
        case .middle: return Color(hex: middleClickColorHex) ?? .purple
        }
    }

    var emojiChoices: [String] {
        let choices = customEmoji
            .map(String.init)
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        return choices.isEmpty ? ["✨"] : choices
    }

    var isPaused: Bool {
        guard let pauseUntil else { return false }
        return pauseUntil > Date()
    }

    /// 暂停剩余时间的人类可读描述，面板和菜单栏共用
    var pauseRemainingText: String {
        let seconds = Int(max(0, pauseRemaining).rounded(.up))
        if seconds >= 60 {
            let minutes = Int((Double(seconds) / 60.0).rounded(.up))
            return "约 \(minutes) 分钟后恢复"
        }
        return "约 \(max(1, seconds)) 秒后恢复"
    }

    func toggleEnabled() {
        // 暂停期间按快捷键视为「立刻恢复」，避免图标和实际状态互相打架
        if isPaused {
            resume()
            isEnabled = true
            return
        }
        isEnabled.toggle()
    }

    func pause(minutes: Int) {
        let seconds = TimeInterval(max(1, minutes) * 60)
        pauseUntil = Date().addingTimeInterval(seconds)
        pauseRemaining = seconds
        startPauseTimer()
    }

    func resume() {
        pauseUntil = nil
        pauseRemaining = 0
        pauseTimer?.invalidate()
        pauseTimer = nil
    }

    private func startPauseTimer() {
        pauseTimer?.invalidate()
        let timer = Timer(
            timeInterval: 15,
            target: self,
            selector: #selector(pauseTick),
            userInfo: nil,
            repeats: true
        )
        RunLoop.main.add(timer, forMode: .common)
        pauseTimer = timer
    }

    @objc private func pauseTick() {
        guard let pauseUntil else {
            resume()
            return
        }
        let remaining = pauseUntil.timeIntervalSinceNow
        if remaining <= 0 {
            resume()
        } else {
            pauseRemaining = remaining
        }
    }

    func apply(_ preset: EffectPreset) {
        let settings = preset.settings
        effectStyleRaw = settings.effect.rawValue
        effectColorHex = settings.color
        particleCount = settings.count
        particleSize = settings.size
        particleRadius = settings.radius
        durationMs = settings.durationMs
        scale = settings.scale
        randomEffectEnabled = false
        comboBoostEnabled = false
        comboCount = 0
    }

    func apply(_ preset: PresetSnapshot) {
        if let index = savedPresets.firstIndex(where: { $0.id == preset.id }) {
            savedPresets[index].lastUsedAt = Date()
        }
        if EffectStyle(rawValue: preset.effect) != nil {
            effectStyleRaw = preset.effect
        }
        effectColorHex = preset.colorHex
        particleCount = preset.count
        particleSize = preset.size
        particleRadius = preset.radius
        durationMs = preset.durationMs
        scale = preset.scale
        customEmoji = preset.emoji
        if let enabled = preset.trailEnabled { trailEnabled = enabled }
        if let style = preset.trailStyle, TrailStyle(rawValue: style) != nil { trailStyleRaw = style }
        if let color = preset.trailColorHex { trailColorHex = color }
        if let follows = preset.trailFollowsColor { trailFollowsColor = follows }
        if let width = preset.trailWidth { trailWidth = width }
        if let opacity = preset.trailOpacity { trailOpacity = opacity }
        if let lifetime = preset.trailLifetimeMs { trailLifetimeMs = lifetime }
        if let trigger = preset.trailTriggerMode, TrailTriggerMode(rawValue: trigger) != nil {
            trailTriggerModeRaw = trigger
        }
        if let enabled = preset.spotlightEnabled { spotlightEnabled = enabled }
        if let color = preset.spotlightColorHex { spotlightColorHex = color }
        if let size = preset.spotlightSize { spotlightSize = size }
        if let opacity = preset.spotlightOpacity { spotlightOpacity = opacity }
        if let distinguish = preset.distinguishMouseButtons { distinguishMouseButtons = distinguish }
        if let color = preset.rightClickColorHex { rightClickColorHex = color }
        if let color = preset.middleClickColorHex { middleClickColorHex = color }
        randomEffectEnabled = false
        comboCount = 0
    }

    func apply(_ scene: ScenePreset) {
        randomEffectEnabled = false
        comboBoostEnabled = false
        comboCount = 0
        spotlightEnabled = true
        distinguishMouseButtons = true
        rightClickEnabled = true
        rightClickColorHex = "#FF9F43"
        middleClickColorHex = "#B48CFF"

        switch scene {
        case .tutorial:
            effectStyleRaw = EffectStyle.ripple.rawValue
            effectColorHex = "#42A5FF"
            particleCount = 7
            particleSize = 7
            particleRadius = 28
            durationMs = 520
            scale = 0.9
            spotlightColorHex = "#FFD166"
            spotlightSize = 82
            spotlightOpacity = 0.62
            trailEnabled = false
            trailTriggerModeRaw = TrailTriggerMode.dragging.rawValue
        case .recording:
            effectStyleRaw = EffectStyle.spark.rawValue
            effectColorHex = "#FFFFFF"
            particleCount = 6
            particleSize = 6
            particleRadius = 18
            durationMs = 360
            scale = 0.85
            spotlightColorHex = "#66E8FF"
            spotlightSize = 68
            spotlightOpacity = 0.45
            trailEnabled = false
            trailTriggerModeRaw = TrailTriggerMode.dragging.rawValue
        case .live:
            effectStyleRaw = EffectStyle.burst.rawValue
            effectColorHex = "#66E8FF"
            particleCount = 9
            particleSize = 8
            particleRadius = 38
            durationMs = 560
            scale = 1.0
            spotlightColorHex = "#FF77C8"
            spotlightSize = 78
            spotlightOpacity = 0.52
            trailEnabled = true
            trailStyleRaw = TrailStyle.neon.rawValue
            trailFollowsColor = true
            trailWidth = 9
            trailOpacity = 0.72
            trailLifetimeMs = 560
            trailTriggerModeRaw = TrailTriggerMode.always.rawValue
        case .minimal:
            effectStyleRaw = EffectStyle.ripple.rawValue
            effectColorHex = "#FFFFFF"
            particleCount = 4
            particleSize = 5
            particleRadius = 20
            durationMs = 360
            scale = 0.8
            spotlightColorHex = "#FFFFFF"
            spotlightSize = 58
            spotlightOpacity = 0.34
            trailEnabled = false
            trailTriggerModeRaw = TrailTriggerMode.dragging.rawValue
        }
    }

    @discardableResult
    func saveCurrentPreset(named rawName: String) -> String {
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = name.isEmpty ? "我的预设 \(savedPresets.count + 1)" : name
        var snapshot = PresetSnapshot(
            name: finalName,
            effect: effectStyleRaw,
            colorHex: effectColorHex,
            count: particleCount,
            size: particleSize,
            radius: particleRadius,
            durationMs: durationMs,
            scale: scale,
            emoji: customEmoji,
            trailEnabled: trailEnabled,
            trailStyle: trailStyleRaw,
            trailColorHex: trailColorHex,
            trailFollowsColor: trailFollowsColor,
            trailWidth: trailWidth,
            trailOpacity: trailOpacity,
            trailLifetimeMs: trailLifetimeMs,
            trailTriggerMode: trailTriggerModeRaw,
            spotlightEnabled: spotlightEnabled,
            spotlightColorHex: spotlightColorHex,
            spotlightSize: spotlightSize,
            spotlightOpacity: spotlightOpacity,
            distinguishMouseButtons: distinguishMouseButtons,
            rightClickColorHex: rightClickColorHex,
            middleClickColorHex: middleClickColorHex
        )
        if let index = savedPresets.firstIndex(where: { $0.name == finalName }) {
            snapshot.id = savedPresets[index].id
            snapshot.isFavorite = savedPresets[index].isFavorite
            snapshot.lastUsedAt = savedPresets[index].lastUsedAt
            savedPresets[index] = snapshot
        } else {
            savedPresets.append(snapshot)
        }
        return finalName
    }

    func deletePreset(_ preset: PresetSnapshot) {
        savedPresets.removeAll { $0.id == preset.id }
    }

    func exportPresetArchive() throws -> Data {
        try PresetArchiveCodec.encode(savedPresets)
    }

    @discardableResult
    func importPresetArchive(from data: Data) throws -> PresetImportSummary {
        try applyImportedPresets(PresetArchiveCodec.decode(data))
    }

    /// 分享深链只带一个预设，但合并、同名副本与撤销备份仍走同一套逻辑。
    @discardableResult
    func importPresetDeepLink(_ link: PresetDeepLink) throws -> PresetImportSummary {
        try applyImportedPresets([link.preset])
    }

    @discardableResult
    private func applyImportedPresets(_ incoming: [PresetSnapshot]) throws -> PresetImportSummary {
        let result = PresetArchiveCodec.merge(incoming, into: savedPresets)
        let recovery = PresetImportRecovery(previous: savedPresets, imported: result.presets)
        let recoveryData = try JSONEncoder().encode(recovery)
        defaults.set(recoveryData, forKey: Key.presetImportRecovery)
        presetImportRecovery = recovery
        savedPresets = result.presets
        return result.summary
    }

    var quickAccessPresets: [PresetSnapshot] {
        PresetLibraryLogic.quickAccess(savedPresets)
    }

    func renamePreset(_ id: UUID, to name: String) {
        savedPresets = PresetLibraryLogic.renamed(savedPresets, id: id, name: name)
    }

    func duplicatePreset(_ id: UUID) {
        savedPresets = PresetLibraryLogic.duplicating(savedPresets, id: id)
    }

    func togglePresetFavorite(_ id: UUID) {
        guard let index = savedPresets.firstIndex(where: { $0.id == id }) else { return }
        savedPresets[index].isFavorite = savedPresets[index].isFavorite != true
    }

    func movePreset(_ id: UUID, before targetID: UUID) {
        savedPresets = PresetLibraryLogic.moving(savedPresets, id: id, before: targetID)
    }

    var canUndoPresetImport: Bool {
        presetImportRecovery?.canRestore(over: savedPresets) == true
    }

    func undoPresetImport() {
        guard let recovery = presetImportRecovery, recovery.canRestore(over: savedPresets) else { return }
        savedPresets = recovery.previous
        presetImportRecovery = nil
        defaults.removeObject(forKey: Key.presetImportRecovery)
    }

    /// 加入应用排除列表；返回是否真的加入了（自己或重复项会被忽略）。
    @discardableResult
    func addExcludedApp(_ app: ExcludedApp) -> Bool {
        let updated = AppExclusionLogic.adding(app, to: excludedApps)
        guard updated != excludedApps else { return false }
        excludedApps = updated
        return true
    }

    func removeExcludedApp(_ app: ExcludedApp) {
        excludedApps = AppExclusionLogic.removing(app, from: excludedApps)
    }

    /// 规则是权威数据，排除列表只是它的派生视图——旧逻辑、旧备份和导入都继续读 excludedApps。
    private func syncExcludedAppsFromRules() {
        let derived = AppRuleLogic.exclusions(from: appRules)
        if derived != excludedApps {
            excludedApps = derived
        }
    }

    /// 加入（或覆盖）一条 App 规则；返回是否真的发生了变化。
    @discardableResult
    func addAppRule(_ rule: AppRule) -> Bool {
        let updated = AppRuleLogic.adding(rule, to: appRules)
        guard updated != appRules else { return false }
        appRules = updated
        return true
    }

    func removeAppRule(bundleID: String) {
        appRules = AppRuleLogic.removing(bundleID: bundleID, from: appRules)
    }

    func updateAppRule(_ rule: AppRule) {
        appRules = AppRuleLogic.updating(rule, in: appRules)
    }

    func appRule(for bundleID: String?) -> AppRule? {
        AppRuleLogic.resolving(bundleID: bundleID, in: appRules)
    }

    /// 标注控制器进入 / 退出时调用；只改内存状态，不写 UserDefaults。
    func setAnnotating(_ value: Bool) {
        guard isAnnotating != value else { return }
        isAnnotating = value
    }

    /// 演示模式：进入时把会被改动的设置拍个快照，退出时逐项还原。
    func togglePresentationMode() {
        if isPresentationMode {
            exitPresentationMode()
        } else {
            enterPresentationMode()
        }
    }

    func enterPresentationMode() {
        guard !isPresentationMode else { return }
        presentationSnapshot = PresentationSnapshot(
            autoSilenceInFullScreen: autoSilenceInFullScreen,
            quietHoursEnabled: quietHoursEnabled,
            quietHoursStartMinutes: quietHoursStartMinutes,
            quietHoursEndMinutes: quietHoursEndMinutes,
            quietHoursWeekdayMask: quietHoursWeekdayMask,
            spotlightEnabled: spotlightEnabled,
            keystrokeHUDEnabled: keystrokeHUDEnabled
        )
        isPresentationMode = true
        autoSilenceInFullScreen = false
        quietHoursEnabled = false
        spotlightEnabled = true
        keystrokeHUDEnabled = true
    }

    func exitPresentationMode() {
        guard isPresentationMode else { return }
        isPresentationMode = false
        if let snapshot = presentationSnapshot {
            autoSilenceInFullScreen = snapshot.autoSilenceInFullScreen
            quietHoursEnabled = snapshot.quietHoursEnabled
            quietHoursStartMinutes = snapshot.quietHoursStartMinutes
            quietHoursEndMinutes = snapshot.quietHoursEndMinutes
            quietHoursWeekdayMask = snapshot.quietHoursWeekdayMask
            spotlightEnabled = snapshot.spotlightEnabled
            keystrokeHUDEnabled = snapshot.keystrokeHUDEnabled
        }
        presentationSnapshot = nil
    }

    /// 当前生效的免打扰规则；面板、诊断和运行时都读这一份。
    var quietHours: QuietHours {
        QuietHours(
            isEnabled: quietHoursEnabled,
            startMinutes: quietHoursStartMinutes,
            endMinutes: quietHoursEndMinutes,
            weekdayMask: quietHoursWeekdayMask
        )
    }

    /// 「本次跳过」只在时段生效、且没有尚未到期的跳过时可点。
    @discardableResult
    func skipQuietHoursOnce(at date: Date = Date()) -> Bool {
        guard quietHours.isActive(at: date) else { return false }
        if let until = quietHoursSkipUntil, until > date { return false }
        guard let boundary = quietHours.nextBoundary(after: date) else { return false }
        quietHoursSkipUntil = boundary
        return true
    }

    /// 跳过是否仍然有效：时段结束、到期或规则被改过都不算。
    func isQuietHoursSkipped(at date: Date = Date()) -> Bool {
        guard let until = quietHoursSkipUntil else { return false }
        return date < until && quietHours.isActive(at: date)
    }

    /// 规则一改，旧的跳过截止时间就没有意义了，直接作废。
    func clearQuietHoursSkip() {
        if quietHoursSkipUntil != nil { quietHoursSkipUntil = nil }
    }

    /// 到点后清掉过期的跳过记录，避免下次启动还带着旧的放行时间。
    func clearExpiredQuietHoursSkip(at date: Date = Date()) {
        if let until = quietHoursSkipUntil, until <= date { quietHoursSkipUntil = nil }
    }

    /// 导出设置备份：快捷键 + 排除列表 + 全屏静默 + 免打扰时段
    func settingsBackup() -> SettingsBackup {
        SettingsBackup(
            hotKeySpec: hotKeySpec.storageValue,
            hotKeyEnabled: hotkeyEnabled,
            autoSilenceInFullScreen: autoSilenceInFullScreen,
            excludedApps: excludedApps,
            quietHoursEnabled: quietHoursEnabled,
            quietHoursStartMinutes: quietHoursStartMinutes,
            quietHoursEndMinutes: quietHoursEndMinutes,
            quietHoursWeekdays: quietHoursWeekdayMask,
            appRules: appRules,
            presentationHotKeySpec: presentationHotKeySpec.storageValue,
            presentationHotkeyEnabled: presentationHotkeyEnabled,
            clickSoundEnabled: clickSoundEnabled,
            clickSoundStyle: clickSoundStyleRaw,
            clickSoundVolume: clickSoundVolume,
            keystrokeHUDEnabled: keystrokeHUDEnabled,
            keystrokeHUDSize: keystrokeHUDSizeRaw,
            keystrokeHUDPlacement: keystrokeHUDPlacementRaw,
            keystrokeHUDLineCount: keystrokeHUDLineCount,
            keystrokeHUDShowShortcutsOnly: keystrokeHUDShowShortcutsOnly,
            annotationHotKeySpec: annotationHotKeySpec.storageValue,
            annotationHotkeyEnabled: annotationHotkeyEnabled,
            annotationAutoEraseEnabled: annotationAutoEraseEnabled,
            annotationAutoEraseSeconds: annotationAutoEraseSeconds,
            magnifierHotKeySpec: magnifierHotKeySpec.storageValue,
            magnifierHotkeyEnabled: magnifierHotkeyEnabled,
            magnifierZoom: magnifierZoom
        )
    }

    /// 导入设置备份；非法快捷键组合会保留当前值，不会把快捷键弄失效。
    func applySettingsBackup(_ backup: SettingsBackup) {
        if let spec = HotKeySpec(storageValue: backup.hotKeySpec), spec.isValid {
            hotKeySpec = spec
        }
        hotkeyEnabled = backup.hotKeyEnabled
        autoSilenceInFullScreen = backup.autoSilenceInFullScreen
        let mergedQuietHours = backup.applyingQuietHours(to: quietHours)
        quietHoursEnabled = mergedQuietHours.isEnabled
        quietHoursStartMinutes = mergedQuietHours.startMinutes
        quietHoursEndMinutes = mergedQuietHours.endMinutes
        quietHoursWeekdayMask = mergedQuietHours.weekdayMask
        clearQuietHoursSkip()
        // 规则优先：v2 备份带 appRules；只有旧备份才退回排除列表。
        appRules = SettingsBackupLogic.rules(from: backup)
        if let spec = HotKeySpec(storageValue: backup.presentationHotKeySpec ?? ""), spec.isValid {
            presentationHotKeySpec = spec
        }
        if let enabled = backup.presentationHotkeyEnabled {
            presentationHotkeyEnabled = enabled
        }
        if let spec = HotKeySpec(storageValue: backup.annotationHotKeySpec ?? ""), spec.isValid {
            annotationHotKeySpec = spec
        }
        if let enabled = backup.annotationHotkeyEnabled {
            annotationHotkeyEnabled = enabled
        }
        if let enabled = backup.annotationAutoEraseEnabled {
            annotationAutoEraseEnabled = enabled
        }
        if let seconds = backup.annotationAutoEraseSeconds {
            annotationAutoEraseSeconds = AnnotationAutoErase.clamped(seconds)
        }
        if let spec = HotKeySpec(storageValue: backup.magnifierHotKeySpec ?? ""), spec.isValid {
            magnifierHotKeySpec = spec
        }
        if let enabled = backup.magnifierHotkeyEnabled { magnifierHotkeyEnabled = enabled }
        if let zoom = backup.magnifierZoom, [2, 4, 6].contains(zoom) { magnifierZoom = zoom }
        if let enabled = backup.clickSoundEnabled { clickSoundEnabled = enabled }
        if let style = backup.clickSoundStyle, ClickSoundStyle(rawValue: style) != nil {
            clickSoundStyleRaw = style
        }
        if let volume = backup.clickSoundVolume {
            clickSoundVolume = min(max(volume, 0), 1)
        }
        if let enabled = backup.keystrokeHUDEnabled { keystrokeHUDEnabled = enabled }
        if let size = backup.keystrokeHUDSize {
            keystrokeHUDSizeRaw = min(max(size, 0), 2)
        }
        if let placement = backup.keystrokeHUDPlacement,
           KeystrokeHUDPlacement(rawValue: placement) != nil {
            keystrokeHUDPlacementRaw = placement
        }
        if let lines = backup.keystrokeHUDLineCount {
            keystrokeHUDLineCount = min(max(lines, 1), 3)
        }
        if let shortcutsOnly = backup.keystrokeHUDShowShortcutsOnly {
            keystrokeHUDShowShortcutsOnly = shortcutsOnly
        }
        HotKeyManager.shared.sync()
    }

    /// 恢复默认值：只重置效果参数和选项，不动「启用」开关和已保存的预设。
    func resetToDefaults() {
        effectColorHex = "#FFFFFF"
        particleSize = 10
        particleRadius = 15
        particleCount = 8
        durationMs = 400
        scale = 1.0
        effectStyleRaw = EffectStyle.spark.rawValue
        randomEffectEnabled = false
        trailEnabled = false
        trailStyleRaw = TrailStyle.classic.rawValue
        trailColorHex = "#FFFFFF"
        trailFollowsColor = true
        trailWidth = 10
        trailOpacity = 1.0
        trailLifetimeMs = 400
        trailTriggerModeRaw = TrailTriggerMode.always.rawValue
        spotlightEnabled = false
        spotlightColorHex = "#66E8FF"
        spotlightSize = 72
        spotlightOpacity = 0.58
        distinguishMouseButtons = false
        rightClickColorHex = "#FF9F43"
        middleClickColorHex = "#B48CFF"
        comboBoostEnabled = false
        customEmoji = "✨"
        clickTriggerMode = .singleClick
        rightClickEnabled = true
        hotKeySpec = .default
        presentationHotKeySpec = .presentationDefault
        annotationHotKeySpec = .annotationDefault
        annotationHotkeyEnabled = true
        annotationAutoEraseEnabled = true
        annotationAutoEraseSeconds = AnnotationAutoErase.defaultSeconds
        magnifierHotKeySpec = .magnifierDefault
        magnifierHotkeyEnabled = true
        magnifierZoom = 2
        keystrokeHUDPlacementRaw = KeystrokeHUDPlacement.bottomCenter.rawValue
        appRules = []
        excludedApps = []
        autoSilenceInFullScreen = true
        quietHoursEnabled = false
        quietHoursStartMinutes = QuietHours.defaultStartMinutes
        quietHoursEndMinutes = QuietHours.defaultEndMinutes
        quietHoursWeekdayMask = QuietHours.everyDayMask
        clearQuietHoursSkip()
        comboCount = 0
        HotKeyManager.shared.sync()
    }
}

// MARK: - 全局快捷键
/// Carbon 的 RegisterEventHotKey 不需要额外权限，用来给「开关特效」绑一个全局快捷键。
/// 组合本身存在 AppState 里，这里只负责按当前组合注册 / 注销。
@MainActor
final class HotKeyManager: ObservableObject {
    static let shared = HotKeyManager()

    /// 只为「开关特效」保留的兼容字段；多槽位统一看 isRegistered(_:)。
    @Published private(set) var isRegistered = false

    private var hotKeyRefs: [HotKeySlot: EventHotKeyRef] = [:]
    private var handlerRef: EventHandlerRef?
    private var registeredSlots: Set<HotKeySlot> = []

    var spec: HotKeySpec {
        AppState.shared.hotKeySpec
    }

    var label: String {
        spec.label
    }

    func spec(for slot: HotKeySlot) -> HotKeySpec {
        switch slot {
        case .toggle: return AppState.shared.hotKeySpec
        case .presentation: return AppState.shared.presentationHotKeySpec
        case .annotation: return AppState.shared.annotationHotKeySpec
        case .magnifier: return AppState.shared.magnifierHotKeySpec
        }
    }

    func isEnabled(_ slot: HotKeySlot) -> Bool {
        switch slot {
        case .toggle: return AppState.shared.hotkeyEnabled
        case .presentation: return AppState.shared.presentationHotkeyEnabled
        case .annotation: return AppState.shared.annotationHotkeyEnabled
        case .magnifier: return AppState.shared.magnifierHotkeyEnabled
        }
    }

    func isRegistered(_ slot: HotKeySlot) -> Bool {
        registeredSlots.contains(slot)
    }

    func sync() {
        // 重新注册会丢掉正在按住的旧快捷键的 release 事件，先收起镜片。
        MagnifierController.shared.hide()
        unregister()
        guard HotKeySlot.allCases.contains(where: { isEnabled($0) }) else { return }
        installHandlerIfNeeded()
        for slot in HotKeySlot.allCases where isEnabled(slot) {
            registerSlot(slot, spec: spec(for: slot))
        }
    }

    /// 录制完成或恢复默认时调用：保存组合并立即按新组合注册。
    func apply(_ spec: HotKeySpec, for slot: HotKeySlot = .toggle) {
        guard spec.isValid else { return }
        store(spec, for: slot)
        sync()
    }

    /// 录制完成时用：先探测组合能否注册成功，成功才保存。
    /// 失败时恢复原组合并返回 false，避免用户选到被占用的组合后快捷键彻底失效。
    @discardableResult
    func applyProbed(_ spec: HotKeySpec, for slot: HotKeySlot = .toggle) -> Bool {
        guard spec.isValid else { return false }
        let previous = self.spec(for: slot)

        unregister(slot)
        installHandlerIfNeeded()
        if registerSlot(slot, spec: spec) {
            store(spec, for: slot)
            return true
        }

        // 被占用：保留原组合，重新注册回去
        store(previous, for: slot)
        sync()
        return false
    }

    private func store(_ spec: HotKeySpec, for slot: HotKeySlot) {
        switch slot {
        case .toggle:
            AppState.shared.hotKeySpec = spec
            AppState.shared.hotkeyEnabled = true
        case .presentation:
            AppState.shared.presentationHotKeySpec = spec
            AppState.shared.presentationHotkeyEnabled = true
        case .annotation:
            AppState.shared.annotationHotKeySpec = spec
            AppState.shared.annotationHotkeyEnabled = true
        case .magnifier:
            AppState.shared.magnifierHotKeySpec = spec
            AppState.shared.magnifierHotkeyEnabled = true
        }
    }

    @discardableResult
    private func registerSlot(_ slot: HotKeySlot, spec: HotKeySpec) -> Bool {
        guard let ref = register(spec, slot: slot) else {
            registeredSlots.remove(slot)
            if slot == .toggle { isRegistered = false }
            return false
        }
        hotKeyRefs[slot] = ref
        registeredSlots.insert(slot)
        if slot == .toggle { isRegistered = true }
        return true
    }

    /// 只尝试注册，不改任何状态；冲突时返回 nil。
    private func register(_ spec: HotKeySpec, slot: HotKeySlot) -> EventHotKeyRef? {
        var ref: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: OSType(0x434C_4B42), id: slot.rawValue)
        let status = RegisterEventHotKey(
            spec.keyCode,
            spec.modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &ref
        )
        return status == noErr ? ref : nil
    }

    func resetToDefault(for slot: HotKeySlot = .toggle) {
        switch slot {
        case .toggle: apply(.default, for: slot)
        case .presentation: apply(.presentationDefault, for: slot)
        case .annotation: apply(.annotationDefault, for: slot)
        case .magnifier: apply(.magnifierDefault, for: slot)
        }
    }

    func unregister(_ slot: HotKeySlot) {
        if let ref = hotKeyRefs.removeValue(forKey: slot) {
            UnregisterEventHotKey(ref)
        }
        registeredSlots.remove(slot)
        if slot == .toggle { isRegistered = false }
    }

    func unregister() {
        for ref in hotKeyRefs.values {
            UnregisterEventHotKey(ref)
        }
        hotKeyRefs.removeAll()
        registeredSlots.removeAll()
        isRegistered = false
    }

    private func installHandlerIfNeeded() {
        guard handlerRef == nil else { return }
        var eventTypes = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)),
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyReleased))
        ]
        InstallEventHandler(
            GetApplicationEventTarget(),
            clickBoomHotKeyHandler,
            eventTypes.count,
            &eventTypes,
            nil,
            &handlerRef
        )
    }
}

nonisolated private func clickBoomHotKeyHandler(
    _ callRef: EventHandlerCallRef?,
    _ event: EventRef?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    var hotKeyID = EventHotKeyID()
    if let event {
        GetEventParameter(
            event,
            EventParamName(kEventParamDirectObject),
            EventParamType(typeEventHotKeyID),
            nil,
            MemoryLayout<EventHotKeyID>.size,
            nil,
            &hotKeyID
        )
    }
    guard let slot = HotKeySlot(rawValue: hotKeyID.id) else { return OSStatus(eventNotHandledErr) }
    let isReleased = event.map { GetEventKind($0) == UInt32(kEventHotKeyReleased) } ?? false
    Task { @MainActor in
        if slot == .magnifier {
            if isReleased { MagnifierController.shared.hide() }
            else { MagnifierController.shared.show() }
            return
        }
        guard !isReleased else { return }
        switch slot {
        case .toggle: AppState.shared.toggleEnabled()
        case .presentation: AppState.shared.togglePresentationMode()
        case .annotation: AnnotationController.shared.toggle()
        case .magnifier: break
        }
    }
    return noErr
}

// MARK: - 应用信息
enum AppInfo {
    static var shortVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.14.0"
    }

    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "31"
    }

    static var version: String {
        "\(shortVersion) (\(buildNumber))"
    }
}

// MARK: - 检查更新
@MainActor
final class UpdateChecker: ObservableObject {
    enum Status: Equatable {
        case idle
        case checking
        case latest
        case available(version: String, downloadURL: URL?, pageURL: URL?)
        case failed(String)
    }

    static let shared = UpdateChecker()

    @Published private(set) var status: Status = .idle

    /// 菜单栏小红点用；随 status 的 @Published 一起刷新
    var hasUpdate: Bool {
        if case .available = status { return true }
        return false
    }

    private let latestURL = URL(string: "https://api.github.com/repos/hseons/clickBoom/releases/latest")!
    private let lastCheckKey = "lastUpdateCheckAt"

    /// 启动时调用：距上次检查超过 interval 才真正请求，避免每次打开都打 GitHub。
    func checkIfDue(interval: TimeInterval = 24 * 60 * 60) {
        let last = UserDefaults.standard.double(forKey: lastCheckKey)
        let now = Date().timeIntervalSince1970
        guard last <= 0 || now - last >= interval else { return }
        check()
    }

    func check() {
        guard status != .checking else { return }
        status = .checking

        var request = URLRequest(url: latestURL)
        request.timeoutInterval = 15
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("ClickBoom/\(AppInfo.shortVersion)", forHTTPHeaderField: "User-Agent")
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            let httpResponse = response as? HTTPURLResponse
            let result: Status
            if let error {
                result = .failed(error.localizedDescription)
            } else if let httpResponse,
                      !(200..<300).contains(httpResponse.statusCode) {
                if httpResponse.statusCode == 429 || httpResponse.statusCode == 403 {
                    result = .failed("GitHub 请求频率受限，请稍后再试")
                } else {
                    result = .failed("服务器返回 HTTP \(httpResponse.statusCode)")
                }
            } else if let data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let tag = json["tag_name"] as? String {
                let remote = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
                let page = (json["html_url"] as? String).flatMap(URL.init(string:))
                let download = (json["assets"] as? [[String: Any]])?
                    .first { asset in
                        (asset["name"] as? String)?.lowercased().hasSuffix(".dmg") == true
                    }
                    .flatMap { asset in
                        (asset["browser_download_url"] as? String).flatMap(URL.init(string:))
                    }
                result = Self.isNewer(remote, than: AppInfo.shortVersion)
                    ? .available(version: remote, downloadURL: download, pageURL: page)
                    : .latest
            } else {
                result = .failed("无法解析服务器响应")
            }
            DispatchQueue.main.async {
                guard let self else { return }
                self.status = result
                if case .failed = result { return }
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: self.lastCheckKey)
            }
        }.resume()
    }

    func openDownload() {
        if case let .available(_, downloadURL, pageURL) = status {
            NSWorkspace.shared.open(downloadURL ?? pageURL ?? latestReleasesURL)
        } else {
            NSWorkspace.shared.open(latestReleasesURL)
        }
    }

    private let latestReleasesURL = URL(string: "https://github.com/hseons/clickBoom/releases")!

    /// 逐段比较版本号，缺位补 0
    nonisolated static func isNewer(_ remote: String, than local: String) -> Bool {
        AppVersionComparator.isNewer(remote, than: local)
    }
}

// MARK: - 开机自启
@MainActor
final class LaunchAtLogin: ObservableObject {
    static let shared = LaunchAtLogin()

    @Published private(set) var isEnabled = false
    @Published private(set) var requiresApproval = false
    @Published private(set) var message: String?

    init() { refresh() }

    func refresh() {
        let status = SMAppService.mainApp.status
        isEnabled = status == .enabled
        requiresApproval = status == .requiresApproval
    }

    func setEnabled(_ enabled: Bool) {
        message = nil
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            message = "设置失败：\(error.localizedDescription)\n请先把 ClickBoom 拖进「应用程序」再试。"
        }
        refresh()
        if requiresApproval {
            message = "已登记，还需要在「系统设置 → 通用 → 登录项」里允许。"
        }
    }

    func openLoginItemsSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}

// MARK: - 输入监控权限
@MainActor
final class InputPermission: ObservableObject {
    static let shared = InputPermission()

    @Published private(set) var isGranted: Bool
    private let checkAccess: () -> Bool

    /// 授权状态真正翻转时发一次，键盘 HUD 与诊断据此刷新。
    static let didChangeNotification = Notification.Name("clickBoom.inputPermissionDidChange")
    private var activationObserver: NSObjectProtocol?

    init(checkAccess: @escaping () -> Bool = { CGPreflightListenEventAccess() }) {
        self.checkAccess = checkAccess
        isGranted = checkAccess()
        // 用户从系统设置切回来时立刻复查，不必手动点刷新。
        activationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in self?.refresh() }
        }
    }

    deinit {
        if let activationObserver {
            NotificationCenter.default.removeObserver(activationObserver)
        }
    }

    func refresh() {
        let granted = checkAccess()
        guard granted != isGranted else { return }
        isGranted = granted
        NotificationCenter.default.post(name: Self.didChangeNotification, object: nil)
    }

    func request() {
        _ = CGRequestListenEventAccess()
        refresh()
    }

    func openSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }

    /// 输入监控授权后系统要求重启进程才生效；这里帮用户重开一次。
    func relaunch() {
        let bundle = Bundle.main.bundleURL
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        process.arguments = ["-n", bundle.path]
        do {
            try process.run()
        } catch {
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            NSApp.terminate(nil)
        }
    }
}

// MARK: - 系统无障碍设置
/// 跟随「减弱动态效果」：打开时把旋转、摇摆这类大幅位移收起来，动画更克制。
@MainActor
final class AccessibilitySettings: ObservableObject {
    static let shared = AccessibilitySettings()

    @Published private(set) var reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion

    private init() {
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,
            object: nil,
            queue: .main
        ) { _ in
            MainActor.assumeIsolated {
                AccessibilitySettings.shared.refresh()
            }
        }
    }

    func refresh() {
        reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    }
}

// MARK: - 2. 程序入口
@main
struct ClickBoomApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Window("ClickBoom", id: "control-panel") {
            ControlPanelView()
                .frame(minWidth: 400, idealWidth: 440, minHeight: 660, idealHeight: 820)
                .background(VisualEffectBlur(material: .hudWindow, blendingMode: .behindWindow))
        }
        .windowStyle(.hiddenTitleBar) // 隐藏原生丑陋的标题栏
        .windowResizability(.contentMinSize) // 允许自由拖拽改变大小
        .defaultSize(width: 440, height: 820)
        // 常驻菜单栏的工具不该在每次启动（尤其是开机自启）时弹一个面板出来。
        // 首次启动仍会由 AppDelegate 主动打开一次，之后从菜单栏或 Dock 图标进入。
        .defaultLaunchBehavior(.suppressed)
        // 同时关掉窗口状态恢复：否则「退出时面板还开着」会让下次启动（含登录启动）又被系统带出来。
        .restorationBehavior(.disabled)

        MenuBarExtra {
            MenuBarQuickPanel()
        } label: {
            MenuBarLabel()
        }
        .menuBarExtraStyle(.window)
    }
}

// MARK: - 从 AppDelegate 打开控制面板
/// SwiftUI 的 openWindow 只能在视图里取到，这里借菜单栏图标把它捕获下来，
/// 好让「点 Dock 图标」「首次启动」这类 AppDelegate 场景也能打开面板。
@MainActor
final class PanelPresenter {
    static let shared = PanelPresenter()

    private var openAction: ((String) -> Void)?

    func bind(_ action: @escaping (String) -> Void) {
        openAction = action
    }

    /// 面板动作还没绑定时（启动瞬间）自动重试几次。
    func show(retries: Int = 8) {
        if let openAction {
            openAction("control-panel")
            return
        }
        guard retries > 0 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.show(retries: retries - 1)
        }
    }
}

/// 菜单栏图标：反映开关状态，并在出现时把 openWindow 交给 PanelPresenter。
struct MenuBarLabel: View {
    @Environment(\.openWindow) private var openWindow
    @ObservedObject private var runtime = RuntimeController.shared
    @ObservedObject private var update = UpdateChecker.shared

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: runtime.status.icon)
                // 关闭时把图标调暗，一眼能看出当前没生效
                .opacity(runtime.status == .disabled ? 0.35 : 1)
                .accessibilityLabel(Text("ClickBoom，\(runtime.status.title)"))
                .help(runtime.status.title)

            if update.hasUpdate {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 5, height: 5)
                    .offset(x: 3, y: -2)
            }
        }
        .onAppear {
            PanelPresenter.shared.bind { id in
                openWindow(id: id)
            }
        }
    }
}

// MARK: - 菜单栏快速控制面板
struct MenuBarQuickPanel: View {
    @Environment(\.openWindow) private var openWindow
    @StateObject private var appState = AppState.shared
    @StateObject private var annotation = AnnotationController.shared
    @StateObject private var loginItem = LaunchAtLogin.shared
    @StateObject private var update = UpdateChecker.shared
    @StateObject private var hotkey = HotKeyManager.shared
    @StateObject private var frontmostAppTracker = FrontmostAppTracker.shared

    private var particleCount: Binding<Double> {
        Binding(
            get: { Double(appState.particleCount) },
            set: { appState.particleCount = Int($0) }
        )
    }

    /// MenuBarExtra 的窗口需要明确高度；只给 maxHeight 时偶尔会把弹窗压成一条空白横条。
    private var panelHeight: CGFloat {
        let availableHeight = NSScreen.main?.visibleFrame.height ?? 900
        return max(320, min(760, availableHeight - 80))
    }

    var body: some View {
        ScrollView {
            panelContent
        }
        .frame(width: 360, height: panelHeight)
        .scrollIndicators(.visible)
        .environment(\.locale, Locale(identifier: "zh-Hans"))
        .onAppear { frontmostAppTracker.refreshFromFrontmost() }
    }

    private var panelContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: appState.isPaused ? "pause.circle.fill" : "sparkles")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(appState.isPaused ? Color.orange : Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text("ClickBoom")
                        .font(.system(size: 14, weight: .semibold))
                    Text("鼠标点击特效")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Toggle("启用", isOn: $appState.isEnabled)
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .help("开启或关闭点击特效")
            }

            RuntimeStatusView()

            Divider()

            HStack(spacing: 8) {
                Button {
                    if let point = OverlayGeometry.mousePoint() {
                        EffectEngine.shared.preview(at: point)
                    }
                } label: {
                    Label("预览", systemImage: "play.circle")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Menu {
                    Button("暂停 15 分钟") { appState.pause(minutes: 15) }
                    Button("暂停 30 分钟") { appState.pause(minutes: 30) }
                    Button("暂停 60 分钟") { appState.pause(minutes: 60) }
                    if appState.isPaused {
                        Divider()
                        Button("立即恢复") { appState.resume() }
                    }
                } label: {
                    Label("暂停", systemImage: "pause.circle")
                        .font(.system(size: 11, weight: .medium))
                }
                .menuStyle(.borderlessButton)
                .fixedSize()

                Spacer()
            }

            HStack(spacing: 8) {
                Button {
                    appState.togglePresentationMode()
                } label: {
                    Label(appState.isPresentationMode ? "退出演示" : "演示模式",
                          systemImage: appState.isPresentationMode ? "person.wave.2.fill" : "person.wave.2")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .tint(appState.isPresentationMode ? Color.orange : Color.accentColor)
                .help("临时跳过全屏静默与免打扰，并打开键盘 HUD；退出后恢复原设置")

                Button {
                    annotation.toggle()
                } label: {
                    Label(annotation.isPinned ? "继续绘制" : (annotation.isActive ? "退出标注" : "屏幕标注"),
                          systemImage: annotation.isActive ? "pencil.tip.crop.circle.fill" : "pencil.tip.crop.circle")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .tint(annotation.isActive ? Color.orange : Color.accentColor)
                .help("在屏幕上绘制；F 固定标注并操作原 App，快捷键可回来继续绘制")

                Toggle(isOn: $appState.keystrokeHUDEnabled) {
                    Label("键盘 HUD", systemImage: "keyboard")
                        .font(.system(size: 11))
                }
                .toggleStyle(.switch)
                .controlSize(.mini)
                .help("在屏幕底部显示按下的按键与快捷键")

                Spacer()
            }

            Menu {
                ForEach(EffectPreset.allCases) { preset in
                    Button {
                        appState.apply(preset)
                    } label: {
                        Label(preset.title, systemImage: preset.icon)
                    }
                }
            } label: {
                Label("预设", systemImage: "slider.horizontal.3")
            }

            Menu {
                Toggle("鼠标聚光环", isOn: $appState.spotlightEnabled)
                Toggle("区分左 / 右 / 中键", isOn: $appState.distinguishMouseButtons)
                Divider()
                ForEach(ScenePreset.allCases) { scene in
                    Button {
                        appState.apply(scene)
                    } label: {
                        Label(scene.title, systemImage: scene.icon)
                    }
                }
            } label: {
                Label("演示增强", systemImage: "display")
            }

            if !appState.savedPresets.isEmpty {
                Menu {
                    ForEach(appState.quickAccessPresets) { preset in
                        Button {
                            appState.apply(preset)
                        } label: {
                            Label(preset.name, systemImage: preset.isFavorite == true ? "star.fill" : "clock")
                        }
                    }
                    Divider()
                    Button("管理全部预设…") { PanelPresenter.shared.show() }
                } label: {
                    Label("收藏与最近", systemImage: "bookmark.fill")
                }
            }

            Picker("效果", selection: appState.effectStyle) {
                ForEach(EffectStyle.allCases) { effect in
                    Label(effect.title, systemImage: effect.icon)
                        .tag(effect)
                }
            }

            TextField("自定义 Emoji", text: $appState.customEmoji)
                .textFieldStyle(.roundedBorder)
                .help("输入一个或多个 Emoji，点击时会随机弹出")

            ColorPicker("效果颜色", selection: appState.effectColor, supportsOpacity: false)

            QuickSlider(
                label: "粒子数量",
                value: particleCount,
                range: 3...20,
                step: 1,
                format: "%.0f"
            )
            QuickSlider(
                label: "粒子大小",
                value: $appState.particleSize,
                range: 1...30,
                step: 1,
                format: "%.0f 像素"
            )
            QuickSlider(
                label: "动画时长",
                value: $appState.durationMs,
                range: 100...2000,
                step: 50,
                format: "%.0f 毫秒"
            )
            QuickSlider(
                label: "扩散半径",
                value: $appState.particleRadius,
                range: 5...100,
                step: 5,
                format: "%.0f 像素"
            )
            QuickSlider(
                label: "缩放比例",
                value: $appState.scale,
                range: 0.5...5.0,
                step: 0.1,
                format: "%.1f 倍"
            )

            Toggle("随机样式", isOn: $appState.randomEffectEnabled)
            Toggle("滑动拖尾", isOn: $appState.trailEnabled)
            if appState.trailEnabled {
                Picker("触发方式", selection: $appState.trailTriggerModeRaw) {
                    ForEach(TrailTriggerMode.allCases) { mode in
                        Text(mode.title).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.menu)
                Picker("拖尾样式", selection: $appState.trailStyleRaw) {
                    ForEach(TrailStyle.allCases) { style in
                        Text(style.title).tag(style.rawValue)
                    }
                }
                .pickerStyle(.menu)
            }
            Toggle("连续点击放大", isOn: $appState.comboBoostEnabled)
            if appState.comboBoostEnabled, appState.comboCount > 1 {
                Label("连击 ×\(appState.comboCount)", systemImage: "flame.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.orange)
            }
            Toggle("全局快捷键", isOn: Binding(
                get: { appState.hotkeyEnabled },
                set: { newValue in
                    appState.hotkeyEnabled = newValue
                    HotKeyManager.shared.sync()
                }
            ))
            HStack(spacing: 8) {
                Text("开关特效的快捷键")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Spacer()
                HotKeyRecorderButton(compact: true)
            }
            if appState.hotkeyEnabled, !hotkey.isRegistered {
                Text("快捷键没注册上，可能被其他 App 占用了。")
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
            }

            if let app = frontmostAppTracker.lastActiveApp {
                let isExcluded = AppExclusionLogic.isExcluded(
                    bundleID: app.bundleID,
                    in: appState.excludedApps
                )
                Button {
                    if isExcluded {
                        appState.removeExcludedApp(app)
                    } else {
                        appState.addExcludedApp(app)
                    }
                } label: {
                    Label(
                        isExcluded ? "取消在「\(app.name)」中静默" : "在「\(app.name)」中静默",
                        systemImage: isExcluded ? "eye" : "eye.slash"
                    )
                    .font(.system(size: 11))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .help("在排除列表里增删这个 App，录屏、开会时就不会冒出特效")
            }

            Divider()

            Button {
                openWindow(id: "control-panel")
            } label: {
                Label("打开完整控制面板", systemImage: "slider.horizontal.3")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            Link(destination: URL(string: "https://github.com/hseons/clickBoom")!) {
                Label("GitHub 开源地址", systemImage: "chevron.left.forwardslash.chevron.right")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Divider()

            Toggle("开机自启", isOn: Binding(
                get: { loginItem.isEnabled },
                set: { loginItem.setEnabled($0) }
            ))
            .toggleStyle(.switch)
            .controlSize(.small)

            if let message = loginItem.message {
                Text(message)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else if loginItem.requiresApproval {
                Button("去「登录项」允许") { loginItem.openLoginItemsSettings() }
                    .buttonStyle(.link)
                    .font(.system(size: 10))
            }

            Divider()

            HStack(spacing: 8) {
                Button {
                    UpdateChecker.shared.check()
                } label: {
                    Label("检查更新", systemImage: "arrow.triangle.2.circlepath")
                        .font(.system(size: 11))
                }
                .buttonStyle(.plain)
                .disabled(update.status == .checking)

                Spacer()

                if case let .available(version, _, _) = update.status {
                    Button {
                        update.openDownload()
                    } label: {
                        Label("下载 \(version)", systemImage: "arrow.down.circle.fill")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .buttonStyle(.link)
                } else {
                    Text(updateStatusText)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }

                Text("v\(AppInfo.version)")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(.tertiary)
            }

            Divider()

            Button(role: .destructive) {
                NSApp.terminate(nil)
            } label: {
                Label("退出 ClickBoom", systemImage: "power")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
    }

    private var updateStatusText: String {
        switch update.status {
        case .idle: return ""
        case .checking: return "检查中…"
        case .latest: return "已是最新"
        case .available(let version, _, _): return "有新版本 \(version)"
        case .failed: return "检查失败"
        }
    }
}

struct QuickSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let format: String

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(String(format: format, value))
                    .monospacedDigit()
            }
            .font(.system(size: 11))

            Slider(value: $value, in: range, step: step)
                .controlSize(.small)
        }
    }
}

// MARK: - 3. 控制面板视图 (Modern UI)
struct ControlPanelView: View {
    @StateObject var appState = AppState.shared
    @StateObject private var annotation = AnnotationController.shared
    @StateObject private var magnifier = MagnifierController.shared
    @StateObject private var keystrokeHUD = KeystrokeHUDController.shared
    @StateObject private var loginItem = LaunchAtLogin.shared
    @StateObject private var permission = InputPermission.shared
    @StateObject private var update = UpdateChecker.shared
    @StateObject private var hotkey = HotKeyManager.shared
    @State private var showDiagnostics = false
    @State private var showResetConfirm = false
    @State private var showSavePreset = false
    @State private var presetName = ""
    @State private var presetSearchText = ""
    @State private var favoritePresetsOnly = false
    @State private var renamingPreset: PresetSnapshot?
    @State private var renamedPresetName = ""
    @State private var selectableApps: [ExcludedApp] = []
    @State private var exclusionSearchText = ""
    @State private var settingsBackupMessage: String?

    private var permissionStateText: String {
        if keystrokeHUD.needsRelaunch { return "已授权，待重启" }
        return permission.isGranted ? "已开启" : "未开启"
    }

    private let quickColors = ["#FFFFFF", "#66E8FF", "#63F2CE", "#FF77C8", "#FFB45E", "#B48CFF"]
    private let quickEmojis = ["✨", "🔥", "💖", "🎉", "⚡", "💫", "🌸", "🫧"]

    /// Emoji 快选：点一下加入，再点一下移除
    private func toggleEmoji(_ emoji: String) {
        if appState.customEmoji.contains(emoji) {
            appState.customEmoji = appState.customEmoji.replacingOccurrences(of: emoji, with: "")
        } else {
            appState.customEmoji += emoji
        }
        if appState.customEmoji.isEmpty {
            appState.customEmoji = "✨"
        }
    }

    /// 在鼠标当前位置放一次效果，方便调参时立即看到结果
    private func previewEffect() {
        guard let point = OverlayGeometry.mousePoint() else { return }
        EffectEngine.shared.preview(at: point)
    }

    /// 重新读取当前运行中的 App，供「应用排除」菜单使用
    private func refreshSelectableApps() {
        selectableApps = AppExclusionLogic.selectableRunningApps(excluding: appState.excludedApps)
    }

    /// 按搜索词过滤已排除的 App（名称和 bundle id 都能搜）
    private var filteredExcludedApps: [ExcludedApp] {
        filterApps(appState.excludedApps)
    }

    /// 按搜索词过滤可添加的 App
    private var filteredSelectableApps: [ExcludedApp] {
        filterApps(selectableApps)
    }

    private func filterApps(_ apps: [ExcludedApp]) -> [ExcludedApp] {
        let keyword = exclusionSearchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        guard !keyword.isEmpty else { return apps }
        return apps.filter {
            $0.name.lowercased().contains(keyword) || $0.bundleID.lowercased().contains(keyword)
        }
    }

    private func previewTrail() {
        guard let point = OverlayGeometry.mousePoint() else { return }
        EffectEngine.shared.previewTrailOnly(at: point)
    }

    private func importPresets() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.prompt = "导入"
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            let accessing = url.startAccessingSecurityScopedResource()
            defer {
                if accessing { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try Data(contentsOf: url)
                let incoming = try PresetArchiveCodec.decode(data)
                let summary = PresetArchiveCodec.merge(incoming, into: appState.savedPresets).summary
                appState.presetImportPreview = "新增 \(summary.added) 个，更新 \(summary.updated) 个，同名改名 \(summary.renamed) 个。\n导入前自动备份现有预设，之后可撤销。"
                if incoming.count > PresetArchiveCodec.maxPresetsPerImport {
                    appState.presetImportPreview += "\n本文件有 \(incoming.count) 个预设，本次仅导入前 \(PresetArchiveCodec.maxPresetsPerImport) 个。"
                }
                appState.pendingPresetImport = data
            } catch {
                appState.presetTransferNotice = "导入失败：\(error.localizedDescription)"
            }
        }
    }

    /// 把一个预设编码成 clickboom://preset 链接放进剪贴板。
    /// 链接自身带导出时间无关的完整参数，对方点开就能看到摘要并导入。
    private func sharePreset(_ preset: PresetSnapshot) {
        let sender = PresetDeepLinkCodec.sanitizedSender(NSFullUserName())
        do {
            let url = try PresetDeepLinkCodec.encode(preset, sender: sender)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(url.absoluteString, forType: .string)
            appState.presetTransferNotice = "已复制「\(preset.name)」的分享链接（\(url.absoluteString.utf8.count) 字节）。发给对方点开即可导入。"
        } catch {
            appState.presetTransferNotice = "生成分享链接失败：\(error.localizedDescription)"
        }
    }

    private func exportPresets() {
        guard !appState.savedPresets.isEmpty else {
            appState.presetTransferNotice = "当前还没有自定义预设可以导出。"
            return
        }
        do {
            let data = try appState.exportPresetArchive()
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.json]
            panel.canCreateDirectories = true
            panel.nameFieldStringValue = "ClickBoom-Presets.json"
            panel.prompt = "导出"
            panel.begin { response in
                guard response == .OK, let url = panel.url else { return }
                let accessing = url.startAccessingSecurityScopedResource()
                defer {
                    if accessing { url.stopAccessingSecurityScopedResource() }
                }
                do {
                    try data.write(to: url, options: .atomic)
                    appState.presetTransferNotice = "已导出 \(appState.savedPresets.count) 个预设。"
                } catch {
                    appState.presetTransferNotice = "导出失败：\(error.localizedDescription)"
                }
            }
        } catch {
            appState.presetTransferNotice = "导出失败：\(error.localizedDescription)"
        }
    }
    
    // MARK: - 设置备份（快捷键 + 排除列表）

    private func exportSettingsBackup() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = "ClickBoom-Settings.json"
        panel.prompt = "导出"
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            let accessing = url.startAccessingSecurityScopedResource()
            defer {
                if accessing { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try SettingsBackupLogic.encode(appState.settingsBackup())
                try data.write(to: url, options: .atomic)
                settingsBackupMessage = "已导出设置备份。"
            } catch {
                settingsBackupMessage = "导出失败：\(error.localizedDescription)"
            }
        }
    }

    private func importSettingsBackup() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.prompt = "导入"
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            let accessing = url.startAccessingSecurityScopedResource()
            defer {
                if accessing { url.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try Data(contentsOf: url)
                let backup = try SettingsBackupLogic.decode(data)
                appState.applySettingsBackup(backup)
                refreshSelectableApps()
                settingsBackupMessage = "已导入：快捷键 \(appState.hotKeySpec.label)，排除 \(appState.excludedApps.count) 个 App。"
            } catch {
                settingsBackupMessage = "导入失败：\(error.localizedDescription)"
            }
        }
    }

    @ViewBuilder
    private var updateStatusRow: some View {
        switch update.status {
        case .idle:
            EmptyView()
        case .checking:
            Text("正在检查最新版本…")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.45))
        case .latest:
            Label("已是最新版本", systemImage: "checkmark.circle.fill")
                .font(.system(size: 11))
                .foregroundColor(.green)
        case .available(let version, _, _):
            HStack(spacing: 8) {
                Label("发现新版本 \(version)", systemImage: "sparkles")
                    .font(.system(size: 11))
                    .foregroundColor(.orange)
                Spacer()
                Button("下载新版本") { update.openDownload() }
                    .buttonStyle(.link)
                    .font(.system(size: 11))
            }
        case .failed(let message):
            Text("检查失败：\(message)")
                .font(.system(size: 11))
                .foregroundColor(.red.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // 背景渐变
    let bgGradient = LinearGradient(
        gradient: Gradient(colors: [Color(hex: "#1A1A2E")!, Color(hex: "#16213E")!]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    private var trailSection: some View {
        SectionCard(icon: "scribble.variable", title: "拖尾") {
            HStack(spacing: 8) {
                Spacer(minLength: 0)
                Text("滑动拖尾")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                Toggle("", isOn: $appState.trailEnabled)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .tint(.teal)
                Spacer(minLength: 0)
            }
            Text("移动鼠标时留下渐隐光带，可与任意点击效果同时开启")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.45))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            if appState.trailEnabled {
                Picker("触发方式", selection: $appState.trailTriggerModeRaw) {
                    ForEach(TrailTriggerMode.allCases) { mode in
                        Text(mode.title).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.menu)

                HStack {
                    Text("拖尾样式")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Button {
                        previewTrail()
                    } label: {
                        Label("预览", systemImage: "play.circle")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.teal)
                    .help("在当前鼠标位置播放一段拖尾")
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                    ForEach(TrailStyle.allCases) { style in
                        Button {
                            withAnimation(.easeOut(duration: 0.12)) {
                                appState.trailStyleRaw = style.rawValue
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: style.icon)
                                    .font(.system(size: 11, weight: .semibold))
                                Text(style.title)
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(appState.trailStyleRaw == style.rawValue ? Color.teal.opacity(0.26) : Color.white.opacity(0.06))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(appState.trailStyleRaw == style.rawValue ? Color.teal.opacity(0.65) : Color.white.opacity(0.08), lineWidth: 1)
                            )
                            .foregroundColor(appState.trailStyleRaw == style.rawValue ? .white : .white.opacity(0.65))
                        }
                        .buttonStyle(.plain)
                        .help(style.subtitle)
                    }
                }

                Divider().background(Color.white.opacity(0.1))

                Toggle("跟随点击颜色", isOn: $appState.trailFollowsColor)
                    .toggleStyle(.switch)
                    .tint(.teal)
                Text("关闭后可给拖尾单独选颜色")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.45))

                if !appState.trailFollowsColor {
                    HStack {
                        Text("拖尾颜色")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        Spacer()
                        ColorPicker("", selection: appState.trailColorBinding)
                            .labelsHidden()
                    }
                }

                ModernSlider(label: "粗细", value: $appState.trailWidth, range: 2...30, icon: "lineweight", format: "%.0f")
                ModernSlider(label: "透明度", value: Binding(get: { appState.trailOpacity * 100 }, set: { appState.trailOpacity = $0 / 100 }), range: 20...100, icon: "circle.lefthalf.filled", format: "%.0f%%")
                ModernSlider(label: "停留", value: $appState.trailLifetimeMs, range: 200...2000, icon: "hourglass", format: "%.0f 毫秒")
            }
        }
    }

    private var presetsSection: some View {
        SectionCard(icon: "slider.horizontal.3", title: "预设") {
            HStack {
                Text("演示场景")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white.opacity(0.45))
                Spacer()
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(ScenePreset.allCases) { scene in
                    Button {
                        appState.apply(scene)
                    } label: {
                        Label(scene.title, systemImage: scene.icon)
                            .font(.system(size: 11, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            Divider().background(Color.white.opacity(0.1))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(EffectPreset.allCases) { preset in
                    PresetButton(preset: preset) {
                        appState.apply(preset)
                    }
                }
            }

            Divider().background(Color.white.opacity(0.1))

            HStack {
                Text("我的预设")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white.opacity(0.45))
                Spacer()
                Menu {
                    Button(action: importPresets) {
                        Label("导入预设…", systemImage: "square.and.arrow.down")
                    }
                    Button(action: exportPresets) {
                        Label("导出预设…", systemImage: "square.and.arrow.up")
                    }
                    .disabled(appState.savedPresets.isEmpty)
                    Button("撤销上次导入") { appState.undoPresetImport() }
                        .disabled(!appState.canUndoPresetImport)
                } label: {
                    Label("导入 / 导出", systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 11, weight: .semibold))
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                Button {
                    presetName = ""
                    showSavePreset = true
                } label: {
                    Label("保存当前", systemImage: "plus")
                        .font(.system(size: 11, weight: .semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            if appState.savedPresets.isEmpty {
                Text("调好参数后点「保存当前」，就能把自己的搭配固定下来。")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.4))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                PresetLibraryView(
                    appState: appState,
                    searchText: $presetSearchText,
                    favoritesOnly: $favoritePresetsOnly,
                    onRename: { preset in
                        renamedPresetName = preset.name
                        renamingPreset = preset
                    },
                    onShare: { preset in
                        sharePreset(preset)
                    }
                )
            }
        }
        .alert("重命名预设", isPresented: Binding(
            get: { renamingPreset != nil },
            set: { if !$0 { renamingPreset = nil } }
        ), presenting: renamingPreset) { preset in
            TextField("预设名称", text: $renamedPresetName)
            Button("保存") {
                appState.renamePreset(preset.id, to: renamedPresetName)
                renamingPreset = nil
            }
            .disabled(renamedPresetName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button("取消", role: .cancel) { renamingPreset = nil }
        } message: { _ in
            Text("名称重复时自动保留为独立名称。")
        }
        .alert("确认导入预设？", isPresented: Binding(
            get: { appState.pendingPresetImport != nil },
            set: { if !$0 { appState.pendingPresetImport = nil } }
        ), presenting: appState.pendingPresetImport) { data in
            Button("导入") {
                appState.pendingPresetImport = nil
                do {
                    let summary = try appState.importPresetArchive(from: data)
                    appState.presetTransferNotice = "导入完成：新增 \(summary.added) 个，更新 \(summary.updated) 个，同名改名 \(summary.renamed) 个。可在「导入 / 导出」中撤销。"
                } catch {
                    appState.presetTransferNotice = "导入失败：\(error.localizedDescription)"
                }
            }
            Button("取消", role: .cancel) { appState.pendingPresetImport = nil }
        } message: { _ in
            Text(appState.presetImportPreview)
        }
        .sheet(item: $appState.pendingPresetDeepLinkPrompt) { prompt in
            PresetDeepLinkSheet(
                prompt: prompt,
                onImport: { link in
                    appState.pendingPresetDeepLinkPrompt = nil
                    do {
                        let summary = try appState.importPresetDeepLink(link)
                        appState.presetTransferNotice = "已导入分享的预设「\(link.preset.name)」：新增 \(summary.added) 个，更新 \(summary.updated) 个，同名改名 \(summary.renamed) 个。可在「导入 / 导出」中撤销。"
                    } catch {
                        appState.presetTransferNotice = "导入失败：\(error.localizedDescription)"
                    }
                },
                onClose: { appState.pendingPresetDeepLinkPrompt = nil }
            )
        }
    }

    var body: some View {
        ZStack {
            // 背景层
            bgGradient.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // --- 顶部标题栏 ---
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ClickBoom")
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("全局鼠标点击特效")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()

                    Button {
                        previewEffect()
                    } label: {
                        Label("预览", systemImage: "play.circle.fill")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .tint(.white)
                    .help("在当前鼠标位置试一下当前效果")

                    Menu {
                        Button("暂停 15 分钟") { appState.pause(minutes: 15) }
                        Button("暂停 30 分钟") { appState.pause(minutes: 30) }
                        Button("暂停 60 分钟") { appState.pause(minutes: 60) }
                        if appState.isPaused {
                            Divider()
                            Button("立即恢复") { appState.resume() }
                        }
                    } label: {
                        Image(systemName: "pause.circle")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .tint(.white)
                    .help("定时暂停特效")

                    // 顶部开关
                    Toggle("", isOn: $appState.isEnabled)
                        .toggleStyle(SwitchToggleStyle(tint: .green))
                        .scaleEffect(0.8)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 20)

                RuntimeStatusView()
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)

                // --- 中间滚动区域 ---
                ScrollView(showsIndicators: false) {
                    // 卡片数量多、每个都不小：用 LazyVStack 只布局可见区域，
                    // 否则每次拖动滑杆（每帧都会改 AppState）都要把整列卡片重新量一遍。
                    LazyVStack(spacing: 16) {
                        
                        // 颜色卡片
                        SectionCard(icon: "paintpalette.fill", title: "外观") {
                            HStack {
                                Text("效果颜色")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                ColorPicker("", selection: appState.effectColor)
                                    .labelsHidden()
                            }

                            HStack(spacing: 8) {
                                ForEach(quickColors, id: \.self) { hex in
                                    Button {
                                        appState.effectColorHex = hex
                                    } label: {
                                        Circle()
                                            .fill(Color(hex: hex) ?? .white)
                                            .frame(width: 20, height: 20)
                                            .overlay(
                                                Circle().stroke(
                                                    Color.white.opacity(appState.effectColorHex.uppercased() == hex ? 0.95 : 0.15),
                                                    lineWidth: appState.effectColorHex.uppercased() == hex ? 2 : 1
                                                )
                                            )
                                    }
                                    .buttonStyle(.plain)
                                    .help(hex)
                                }
                                Spacer(minLength: 0)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Text("效果样式")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))

                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                                ForEach(EffectStyle.allCases) { effect in
                                    EffectChip(effect: effect, isSelected: appState.effectStyle.wrappedValue == effect) {
                                        appState.effectStyleRaw = effect.rawValue
                                    }
                                }
                            }

                            if appState.effectStyle.wrappedValue == .emoji {
                                Divider().background(Color.white.opacity(0.1))

                                HStack(spacing: 10) {
                                    Label("自定义 Emoji", systemImage: "face.smiling")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                    TextField("例如：✨🔥💖", text: $appState.customEmoji)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 130)
                                }

                                HStack(spacing: 6) {
                                    ForEach(quickEmojis, id: \.self) { emoji in
                                        Button {
                                            toggleEmoji(emoji)
                                        } label: {
                                            Text(emoji)
                                                .font(.system(size: 14))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 4)
                                                .background(Color.white.opacity(appState.customEmoji.contains(emoji) ? 0.22 : 0.06))
                                                .cornerRadius(6)
                                        }
                                        .buttonStyle(.plain)
                                        .help("点一下加入 / 移除")
                                    }
                                }
                            }
                        }

                        presetsSection

                        // 粒子属性卡片
                        SectionCard(icon: "sparkles", title: "粒子") {
                            ModernSlider(label: "数量", value: Binding(get: { Double(appState.particleCount) }, set: { appState.particleCount = Int($0) }), range: 3...20, icon: "burst.fill", format: "%.0f")
                            Divider().background(Color.white.opacity(0.1))
                            ModernSlider(label: "大小", value: $appState.particleSize, range: 1...30, icon: "smallcircle.filled.circle", format: "%.0f 像素")
                            Divider().background(Color.white.opacity(0.1))
                            ModernSlider(label: "半径", value: $appState.particleRadius, range: 5...100, icon: "circle.circle", format: "%.0f 像素")
                        }
                        
                        // 动画属性卡片
                        SectionCard(icon: "timer", title: "动画") {
                            ModernSlider(label: "持续时间", value: $appState.durationMs, range: 100...2000, icon: "clock.fill", format: "%.0f 毫秒")
                            Divider().background(Color.white.opacity(0.1))
                            ModernSlider(label: "缩放", value: $appState.scale, range: 0.5...5.0, icon: "arrow.up.left.and.arrow.down.right", format: "%.1f 倍")
                        }

                        SectionCard(icon: "scope", title: "鼠标聚光") {
                            Toggle("显示鼠标聚光环", isOn: $appState.spotlightEnabled)
                                .toggleStyle(.switch)
                                .tint(.cyan)
                            Text("录屏和演示时持续标出鼠标位置，点击时会产生扩散脉冲")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))

                            if appState.spotlightEnabled {
                                HStack {
                                    Text("聚光颜色")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                    ColorPicker("", selection: appState.spotlightColorBinding)
                                        .labelsHidden()
                                }
                                ModernSlider(label: "环大小", value: $appState.spotlightSize, range: 36...140, icon: "circle.dashed", format: "%.0f 像素")
                                ModernSlider(label: "透明度", value: Binding(get: { appState.spotlightOpacity * 100 }, set: { appState.spotlightOpacity = $0 / 100 }), range: 15...100, icon: "circle.lefthalf.filled", format: "%.0f%%")
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Toggle("区分左键、右键和中键", isOn: $appState.distinguishMouseButtons)
                                .toggleStyle(.switch)
                                .tint(.orange)
                            Text("左键使用效果颜色，右键和中键使用独立颜色")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))

                            if appState.distinguishMouseButtons {
                                HStack {
                                    Text("右键")
                                        .foregroundColor(.white.opacity(0.75))
                                    ColorPicker("", selection: appState.rightClickColorBinding)
                                        .labelsHidden()
                                    Spacer()
                                    Text("中键")
                                        .foregroundColor(.white.opacity(0.75))
                                    ColorPicker("", selection: appState.middleClickColorBinding)
                                        .labelsHidden()
                                }
                                .font(.system(size: 12, weight: .medium))
                            }
                        }

                        trailSection

                        SectionCard(icon: "gearshape", title: "选项") {
                            Picker("点击特效触发", selection: $appState.clickTriggerMode) {
                                ForEach(ClickTriggerMode.allCases) { mode in
                                    Text(mode.title).tag(mode)
                                }
                            }
                            .pickerStyle(.menu)
                            if appState.clickTriggerMode == .longPress {
                                Text("按住至少 0.5 秒，未拖动时松手触发。")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Toggle("随机样式", isOn: $appState.randomEffectEnabled)
                                .toggleStyle(.switch)
                                .tint(.cyan)
                            Text("每次点击自动抽取一种效果")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))

                            Divider().background(Color.white.opacity(0.1))

                            Toggle("连续点击放大", isOn: $appState.comboBoostEnabled)
                                .toggleStyle(.switch)
                                .tint(.orange)
                            Text("短时间连续点击会逐步放大效果")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                            if appState.comboBoostEnabled, appState.comboCount > 1 {
                                Label("当前连击 ×\(appState.comboCount)", systemImage: "flame.fill")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.orange)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Toggle("右键 / 中键也触发", isOn: $appState.rightClickEnabled)
                                .toggleStyle(.switch)
                                .tint(.purple)
                            Text("右键和中键遵循相同的触发方式")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("全局快捷键", systemImage: "command")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                HotKeyRecorderButton()
                            }

                            Toggle("启用快捷键", isOn: Binding(
                                get: { appState.hotkeyEnabled },
                                set: { newValue in
                                    appState.hotkeyEnabled = newValue
                                    HotKeyManager.shared.sync()
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.mint)
                            Text("点按钮后直接按新的组合键（需含 ⌃ / ⌥ / ⌘），Esc 取消；当前 \(appState.hotKeySpec.label) 可在任意 App 里开关特效，不需要额外权限")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                            if appState.hotKeySpec != .default {
                                Button("恢复默认 ⌃⌥B") {
                                    HotKeyManager.shared.resetToDefault()
                                }
                                .buttonStyle(.link)
                                .font(.system(size: 11))
                            }
                            if appState.hotkeyEnabled, !hotkey.isRegistered {
                                Label("注册失败，可能被其他 App 占用了", systemImage: "exclamationmark.triangle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Button(role: .destructive) {
                                showResetConfirm = true
                            } label: {
                                Label("恢复默认设置", systemImage: "arrow.counterclockwise")
                                    .font(.system(size: 12, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }

                        SectionCard(icon: "person.wave.2", title: "演示模式") {
                            Toggle("演示模式", isOn: Binding(
                                get: { appState.isPresentationMode },
                                set: { enabled in
                                    if enabled {
                                        appState.enterPresentationMode()
                                    } else {
                                        appState.exitPresentationMode()
                                    }
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.orange)
                            Text("临时跳过全屏静默和免打扰时段，并打开键盘 HUD 与聚光环；退出时逐项恢复进入前的设置。应用规则里的静默仍然生效。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                            if appState.isPresentationMode {
                                Label("演示进行中，按 \(appState.presentationHotKeySpec.label) 退出，或再点上面的开关",
                                      systemImage: "record.circle")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("演示模式快捷键", systemImage: "command")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                HotKeyRecorderButton(slot: .presentation)
                            }
                            Toggle("启用演示模式快捷键", isOn: Binding(
                                get: { appState.presentationHotkeyEnabled },
                                set: { newValue in
                                    appState.presentationHotkeyEnabled = newValue
                                    HotKeyManager.shared.sync()
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.mint)
                            Text("默认 \(HotKeySpec.presentationDefault.label)；关掉后只能用面板按钮切换。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                            if appState.presentationHotkeyEnabled, !hotkey.isRegistered(.presentation) {
                                Label("注册失败，可能被其他 App 占用了", systemImage: "exclamationmark.triangle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                            }
                        }

                        SectionCard(icon: "pencil.tip.crop.circle", title: "屏幕标注") {
                            Toggle("标注模式", isOn: Binding(
                                get: { annotation.isActive },
                                set: { enabled in
                                    if enabled {
                                        annotation.activate()
                                    } else {
                                        annotation.deactivate()
                                    }
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.orange)
                            Text("画笔、箭头、矩形、椭圆、文字和编号；颜色跟当前点击效果色一致，另附 6 个常用色。绘制时点击特效和键盘 HUD 自动暂停。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                            if annotation.isActive {
                                Label(annotation.isPinned ? "标注已固定：可操作原 App，按标注快捷键继续绘制" : "标注进行中：P/A/R/O/T/N 切工具，F 固定，⌘Z 撤销，Esc 退出",
                                      systemImage: "record.circle")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                                if !annotation.isPinned {
                                    Button("固定并操作原 App") { annotation.pinAndPassThrough() }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                } else {
                                    Button("继续绘制") { annotation.resumeDrawing() }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                }
                            }

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("标注快捷键", systemImage: "command")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                HotKeyRecorderButton(slot: .annotation)
                            }
                            Toggle("启用标注快捷键", isOn: Binding(
                                get: { appState.annotationHotkeyEnabled },
                                set: { newValue in
                                    appState.annotationHotkeyEnabled = newValue
                                    HotKeyManager.shared.sync()
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.mint)
                            Text("默认 \(HotKeySpec.annotationDefault.label)；开关键与演示模式快捷键互不占用。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                            if appState.annotationHotkeyEnabled, !hotkey.isRegistered(.annotation) {
                                Label("注册失败，可能被其他 App 占用了", systemImage: "exclamationmark.triangle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Toggle("自动擦除", isOn: Binding(
                                get: { appState.annotationAutoEraseEnabled },
                                set: { newValue in
                                    appState.annotationAutoEraseEnabled = newValue
                                    annotation.setAutoErase(enabled: newValue, seconds: appState.annotationAutoEraseSeconds)
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.orange)
                            if appState.annotationAutoEraseEnabled {
                                HStack {
                                    Text("最后一笔后保留")
                                        .font(.system(size: 12))
                                    Slider(value: Binding(
                                        get: { appState.annotationAutoEraseSeconds },
                                        set: { newValue in
                                            appState.annotationAutoEraseSeconds = newValue
                                            annotation.setAutoErase(enabled: appState.annotationAutoEraseEnabled, seconds: newValue)
                                        }
                                    ), in: AnnotationAutoErase.allowedSeconds, step: 1)
                                    Text("\(Int(appState.annotationAutoEraseSeconds)) 秒")
                                        .font(.system(size: 12, weight: .semibold).monospacedDigit())
                                        .frame(width: 44, alignment: .trailing)
                                }
                            }
                            Text("默认 3 秒；关掉后标注会一直留到手动撤销或退出。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        SectionCard(icon: "plus.magnifyingglass", title: "指针放大镜") {
                            HStack {
                                Button(magnifier.isVisible ? "关闭放大镜" : "显示放大镜") { magnifier.toggle() }
                                    .buttonStyle(.bordered)
                                Spacer()
                                HotKeyRecorderButton(slot: .magnifier)
                            }
                            Picker("倍率", selection: $appState.magnifierZoom) {
                                Text("2×").tag(2)
                                Text("4×").tag(4)
                                Text("6×").tag(6)
                            }
                            .pickerStyle(.segmented)
                            Toggle("启用按住显示快捷键", isOn: Binding(
                                get: { appState.magnifierHotkeyEnabled },
                                set: { enabled in
                                    appState.magnifierHotkeyEnabled = enabled
                                    HotKeyManager.shared.sync()
                                }
                            ))
                            .toggleStyle(.switch)
                            .tint(.mint)
                            Text("默认 \(HotKeySpec.magnifierDefault.label)：按住显示，松开隐藏。只在显示时读取指针周围，不保存画面；首次使用需要屏幕录制权限。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)
                            if magnifier.needsPermission {
                                Button("授予屏幕录制权限") { magnifier.requestPermission() }
                                    .buttonStyle(.bordered)
                            }
                            if let error = magnifier.captureError {
                                Label(error, systemImage: "exclamationmark.triangle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                            }
                            if appState.magnifierHotkeyEnabled, !hotkey.isRegistered(.magnifier) {
                                Label("快捷键注册失败，可能被其他 App 占用了", systemImage: "exclamationmark.triangle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange)
                            }
                        }

                        SectionCard(icon: "keyboard", title: "键盘与快捷键") {
                            Toggle("显示键盘 HUD", isOn: $appState.keystrokeHUDEnabled)
                                .toggleStyle(.switch)
                                .tint(.cyan)
                            Text("在指针所在屏幕底部显示按下的按键；一行最多 3 个键帽，1.6 秒后淡出，密码输入框里自动不显示。")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)

                            if appState.keystrokeHUDEnabled {
                                Picker("尺寸", selection: $appState.keystrokeHUDSizeRaw) {
                                    ForEach(KeystrokeHUDSize.allCases) { size in
                                        Text(size.title).tag(size.rawValue)
                                    }
                                }
                                .pickerStyle(.segmented)

                                Picker("位置", selection: $appState.keystrokeHUDPlacementRaw) {
                                    ForEach(KeystrokeHUDPlacement.allCases) { placement in
                                        Text(placement.title).tag(placement.rawValue)
                                    }
                                }
                                .pickerStyle(.menu)

                                Picker("保留行数", selection: $appState.keystrokeHUDLineCount) {
                                    Text("1 行").tag(1)
                                    Text("2 行").tag(2)
                                    Text("3 行").tag(3)
                                }
                                .pickerStyle(.segmented)

                                Toggle("只显示快捷键组合", isOn: $appState.keystrokeHUDShowShortcutsOnly)
                                    .toggleStyle(.switch)
                                    .tint(.mint)
                                Text("打开后普通打字不进 HUD，只有带 ⌃ / ⌥ / ⇧ / ⌘ 的组合才显示，适合演示快捷键。")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.45))
                                    .fixedSize(horizontal: false, vertical: true)

                                if !permission.isGranted {
                                    Label("需要输入监控权限才能读取键盘事件；点击特效不受影响", systemImage: "exclamationmark.shield.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(.orange)
                                    HStack(spacing: 8) {
                                        Button("去授权") {
                                            permission.request()
                                            if !permission.isGranted { permission.openSettings() }
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .controlSize(.small)
                                        Button("已授权？重启 App 生效") { permission.relaunch() }
                                            .buttonStyle(.bordered)
                                            .controlSize(.small)
                                    }
                                    Text("系统对输入监控的授权只对新启动的进程生效，勾选后请重启一次 App。")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.35))
                                        .fixedSize(horizontal: false, vertical: true)
                                } else if keystrokeHUD.needsRelaunch {
                                    Label("已授权，但需要重启 App 才能读到键盘事件", systemImage: "arrow.clockwise.circle.fill")
                                        .font(.system(size: 11))
                                        .foregroundColor(.orange)
                                    Button("重启 App") { permission.relaunch() }
                                        .buttonStyle(.borderedProminent)
                                        .controlSize(.small)
                                    Text("鼠标点击、拖尾和聚光环现在照常工作。")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.35))
                                } else if KeystrokeMonitor.shared.isFallbackActive {
                                    Label("当前使用兼容模式监听，部分按键（如功能键）可能不显示", systemImage: "info.circle")
                                        .font(.system(size: 11))
                                        .foregroundColor(.white.opacity(0.45))
                                } else {
                                    Label("监听中：按任意键试试", systemImage: "dot.radiowaves.left.and.right")
                                        .font(.system(size: 11))
                                        .foregroundColor(.mint)
                                }

                                Button("预览浮层") { keystrokeHUD.preview() }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                Text("只验证浮层能不能显示；没有授权时按键不会有反应。")
                                    .font(.system(size: 10))
                                    .foregroundColor(.white.opacity(0.35))
                            }
                        }

                        SectionCard(icon: "speaker.wave.2", title: "点击音效") {
                            Toggle("播放点击音效", isOn: $appState.clickSoundEnabled)
                                .toggleStyle(.switch)
                                .tint(.green)
                            if appState.clickSoundEnabled {
                                Picker("音色", selection: $appState.clickSoundStyleRaw) {
                                    ForEach(ClickSoundStyle.allCases) { style in
                                        Text(style.title).tag(style.rawValue)
                                    }
                                }
                                .pickerStyle(.segmented)
                                Text(appState.clickSoundStyle.detail)
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.45))

                                HStack(spacing: 8) {
                                    Image(systemName: "speaker.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.4))
                                    Slider(value: $appState.clickSoundVolume, in: 0...1)
                                        .tint(.green)
                                    Image(systemName: "speaker.wave.3.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.4))
                                }

                                Button {
                                    ClickSoundEngine.shared.play(
                                        style: appState.clickSoundStyle,
                                        volume: appState.clickSoundVolume
                                    )
                                } label: {
                                    Label("试听", systemImage: "play.circle")
                                        .font(.system(size: 11))
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                            }
                            Text("音效走系统输出：系统录屏和 QuickTime 默认不收录，要录进视频得接虚拟声卡（如 BlackHole）。")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.3))
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        SectionCard(icon: "rectangle.on.rectangle.slash", title: "应用规则") {
                            AppRuleListView(appState: appState)
                        }

                        SectionCard(icon: "gearshape.2", title: "系统") {
                            Toggle("开机自启", isOn: Binding(
                                get: { loginItem.isEnabled },
                                set: { loginItem.setEnabled($0) }
                            ))
                            .toggleStyle(.switch)
                            .tint(.green)

                            Text("登录 macOS 时自动启动 ClickBoom")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))

                            if let message = loginItem.message {
                                Text(message)
                                    .font(.system(size: 11))
                                    .foregroundColor(.orange.opacity(0.9))
                                    .fixedSize(horizontal: false, vertical: true)
                            } else if loginItem.requiresApproval {
                                Button("去「登录项」允许") { loginItem.openLoginItemsSettings() }
                                    .buttonStyle(.link)
                                    .font(.system(size: 11))
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Toggle("全屏时自动静默", isOn: $appState.autoSilenceInFullScreen)
                                .toggleStyle(.switch)
                                .tint(.green)

                            Text("前台 App 全屏时暂停点击特效和拖尾，适合看电影、演示、录屏")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.45))
                                .fixedSize(horizontal: false, vertical: true)

                            Divider().background(Color.white.opacity(0.1))

                            QuietHoursControls(state: appState)

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("键盘 HUD 输入监控",
                                      systemImage: permission.isGranted ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Text(permissionStateText)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(permission.isGranted ? .green : .orange)
                            }
                            Text("只影响键盘与快捷键 HUD；点击、拖尾、聚光环和音效都不需要这项权限。")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.35))
                                .fixedSize(horizontal: false, vertical: true)

                            if !permission.isGranted {
                                Button {
                                    permission.request()
                                } label: {
                                    Label("开启输入监控", systemImage: "arrow.up.forward.app")
                                        .font(.system(size: 12, weight: .semibold))
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.orange)
                            }
                            if keystrokeHUD.needsRelaunch {
                                Button {
                                    permission.relaunch()
                                } label: {
                                    Label("重启 App 让授权生效", systemImage: "arrow.clockwise")
                                        .font(.system(size: 12, weight: .semibold))
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            Button {
                                showDiagnostics = true
                            } label: {
                                Label("查看运行诊断", systemImage: "info.circle")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("版本", systemImage: "tag")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Text(AppInfo.version)
                                    .font(.system(size: 12, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.6))
                            }

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("检查更新", systemImage: "arrow.triangle.2.circlepath")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Button {
                                    update.check()
                                } label: {
                                    Text(update.status == .checking ? "检查中…" : "检查")
                                        .font(.system(size: 12, weight: .semibold))
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .disabled(update.status == .checking)
                            }

                            updateStatusRow

                            Divider().background(Color.white.opacity(0.1))

                            HStack {
                                Label("设置备份", systemImage: "externaldrive.badge.timemachine")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.8))
                                Spacer()
                                Button("导出") { exportSettingsBackup() }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                Button("导入") { importSettingsBackup() }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                            }

                            if let message = settingsBackupMessage {
                                Text(message)
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.55))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer()
                
                // --- 底部区域 (新增 TG 按钮) ---
                VStack(spacing: 12) {
                    Divider().background(Color.white.opacity(0.1))
                    
                    // TG 按钮
                    Link(destination: URL(string: "https://t.me/TheBallnow")!) {
                        HStack(spacing: 8) {
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 12))
                            Text("加入 Telegram 社群")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "#2AABEE")!, Color(hex: "#229ED9")!], // Telegram 官方蓝渐变
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(20) // 胶囊形状
                        .shadow(color: Color(hex: "#229ED9")!.opacity(0.4), radius: 5, x: 0, y: 2)
                    }
                    .buttonStyle(.plain) // 去除默认点击样式
                    .onHover { inside in
                        if inside { NSCursor.pointingHand.push() }
                        else { NSCursor.pop() }
                    }

                    // 项目链接
                    HStack(spacing: 12) {
                        Link(destination: URL(string: "https://github.com/hseons/clickBoom")!) {
                            Label("GitHub 开源地址", systemImage: "chevron.left.forwardslash.chevron.right")
                        }

                        Text("灵感来源")
                            .foregroundColor(.white.opacity(0.4))

                        Link("Reactbits", destination: URL(string: "https://reactbits.dev/animations/click-spark")!)
                            .foregroundColor(.white.opacity(0.6))
                            .underline(true, color: .white.opacity(0.3))
                    }
                    .font(.system(size: 10))
                    .padding(.bottom, 16)
                }
                .background(Color.black.opacity(0.2))
            }
        }
        .colorScheme(.dark)
        .environment(\.locale, Locale(identifier: "zh-Hans"))
        .sheet(isPresented: $showDiagnostics) { RuntimeDiagnosticsView() }
        .confirmationDialog("恢复默认设置？", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("恢复默认", role: .destructive) { appState.resetToDefaults() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("颜色、粒子、动画参数和选项都会回到初始值。")
        }
        .alert("保存为预设", isPresented: $showSavePreset) {
            TextField("预设名称", text: $presetName)
            Button("保存") {
                appState.saveCurrentPreset(named: presetName)
                presetName = ""
            }
            Button("取消", role: .cancel) { presetName = "" }
        } message: {
            Text("会保存当前效果、颜色、粒子、动画和 Emoji；同名预设直接覆盖。")
        }
        .alert("预设导入 / 导出", isPresented: Binding(
            get: { appState.presetTransferNotice != nil },
            set: { isPresented in
                if !isPresented { appState.presetTransferNotice = nil }
            }
        )) {
            Button("好") { appState.presetTransferNotice = nil }
        } message: {
            Text(appState.presetTransferNotice ?? "")
        }
        .onAppear { refreshSelectableApps() }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didLaunchApplicationNotification)) { _ in
            Task { @MainActor in refreshSelectableApps() }
        }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didTerminateApplicationNotification)) { _ in
            Task { @MainActor in refreshSelectableApps() }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            Task { @MainActor in refreshSelectableApps() }
        }
    }
}

// MARK: - 快捷键录制
/// 录制全局快捷键：点一下进入录制，按下带 ⌃ / ⌥ / ⌘ 的组合键生效，Esc 取消。
struct HotKeyRecorderButton: View {
    @ObservedObject private var appState = AppState.shared
    @ObservedObject private var hotkey = HotKeyManager.shared
    @State private var isRecording = false
    @State private var monitor: Any?
    /// 录制到的组合被别的 App 占用时短暂显示，恢复原来的文案
    @State private var conflictMessage: String?

    var compact = false
    var slot: HotKeySlot = .toggle

    var body: some View {
        Button {
            if isRecording {
                cancelRecording()
            } else {
                startRecording()
            }
        } label: {
            HStack(spacing: 5) {
                if isRecording {
                    Image(systemName: "record.circle")
                        .font(.system(size: 9, weight: .bold))
                }
                Text(isRecording ? "按下快捷键…" : (conflictMessage ?? hotkey.spec(for: slot).label))
                    .font(.system(size: compact ? 11 : 12, weight: .semibold, design: .monospaced))
            }
            .foregroundStyle(conflictMessage == nil ? Color.primary : Color.orange)
            .padding(.horizontal, 8)
            .padding(.vertical, compact ? 3 : 4)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(isRecording ? Color.orange.opacity(0.22) : Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .stroke(isRecording ? Color.orange.opacity(0.7) : Color.white.opacity(0.12), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .help(isRecording ? "按 Esc 取消" : "点击后直接按新的快捷键组合（需含 ⌃ / ⌥ / ⌘）")
        .onDisappear {
            if isRecording { cancelRecording() }
        }
    }

    private func startRecording() {
        guard monitor == nil else { return }
        isRecording = true
        conflictMessage = nil
        // 先注销这个槽位的旧快捷键：否则按到旧组合会直接触发动作，而不是被录制到
        hotkey.unregister(slot)
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { event in
            if Int(event.keyCode) == kVK_Escape {
                cancelRecording()
                return nil
            }
            guard let spec = HotKeySpec.from(keyCode: event.keyCode, modifierFlags: event.modifierFlags) else {
                // 只按了修饰键，或没带 ⌃ / ⌥ / ⌘：继续等下一个组合键
                return nil
            }
            finishRecording(with: spec)
            return nil
        }
    }

    private func finishRecording(with spec: HotKeySpec) {
        stopMonitor()
        isRecording = false
        if hotkey.applyProbed(spec, for: slot) {
            conflictMessage = nil
        } else {
            // 组合被占用：保留原快捷键，把提示挂在按钮上几秒
            conflictMessage = "已被占用"
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(3))
                if conflictMessage == "已被占用" {
                    conflictMessage = nil
                }
            }
        }
    }

    private func cancelRecording() {
        stopMonitor()
        isRecording = false
        // 取消后按原组合重新注册，避免快捷键开关失效
        hotkey.sync()
    }

    private func stopMonitor() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }
}

// MARK: - UI 组件: 现代感滑块行
struct ModernSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let icon: String
    let format: String

    /// 拖动时先用本地值驱动滑块，再按 20Hz 回写 AppState。
    /// 之前每个拖动事件都会改 AppState，整个控制面板（几百个视图）跟着重算一遍，
    /// 在高刷屏上一秒能触发一百多次，拖起来就是一顿一顿的。
    @State private var draft: Double?
    @State private var pendingValue: Double?
    @State private var flushTask: Task<Void, Never>?

    private var sliderValue: Binding<Double> {
        Binding(
            get: { draft ?? value },
            set: { newValue in
                draft = newValue
                pendingValue = newValue
                scheduleFlush()
            }
        )
    }

    private func scheduleFlush() {
        guard flushTask == nil else { return }
        flushTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 50_000_000)
            flushTask = nil
            commitPending()
        }
    }

    private func commitPending() {
        guard let pending = pendingValue else { return }
        pendingValue = nil
        if abs(value - pending) > 0.0001 { value = pending }
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Label(label, systemImage: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text(String(format: format, value))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Slider(value: sliderValue, in: range) { editing in
                if !editing {
                    // 松手立刻落到最终值，避免停在节流窗口里的中间值
                    if let draft { value = draft }
                    pendingValue = nil
                    flushTask?.cancel()
                    flushTask = nil
                    self.draft = nil
                }
            }
            .tint(.white)
            .controlSize(.small)
        }
        .padding(.vertical, 4)
        .onChange(of: value) { _, newValue in
            // 外部改动（套用预设、导入备份、重置）时清掉本地草稿
            if draft == nil { return }
            if abs(newValue - (draft ?? newValue)) > 0.0001, flushTask == nil { self.draft = nil }
        }
    }
}

struct PresetButton: View {
    let preset: EffectPreset
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: preset.icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(preset.title)
                    .font(.system(size: 12, weight: .medium))
                Spacer(minLength: 0)
            }
            .foregroundColor(.white.opacity(0.85))
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(Color.white.opacity(0.07))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct EffectChip: View {
    let effect: EffectStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: effect.icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(effect.title)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .foregroundColor(isSelected ? .black : .white.opacity(0.8))
            .background(isSelected ? Color.white : Color.white.opacity(0.07))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
        .help(effect.subtitle)
    }
}

struct SavedPresetChip: View {
    let preset: PresetSnapshot
    let onApply: () -> Void
    let onDelete: () -> Void
    let onRename: () -> Void
    let onDuplicate: () -> Void
    let onFavorite: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onShare: () -> Void
    let canMoveUp: Bool
    let canMoveDown: Bool

    var body: some View {
        HStack(spacing: 4) {
            Button(action: onApply) {
                HStack(spacing: 6) {
                    Image(systemName: preset.isFavorite == true ? "star.fill" : "bookmark.fill")
                        .font(.system(size: 10))
                    Text(preset.name)
                        .font(.system(size: 11, weight: .medium))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(preset.name)

            Button(action: onShare) {
                Image(systemName: "link")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(.white.opacity(0.4))
                    .padding(4)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("复制分享链接")

            Button(action: onDelete) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white.opacity(0.4))
                    .padding(4)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("删除预设")
        }
        .foregroundColor(.white.opacity(0.85))
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.07))
        .cornerRadius(8)
        .contextMenu {
            Button(preset.isFavorite == true ? "取消收藏" : "收藏", action: onFavorite)
            Button("重命名…", action: onRename)
            Button("复制预设", action: onDuplicate)
            Button("复制分享链接", action: onShare)
            Divider()
            Button("上移", action: onMoveUp).disabled(!canMoveUp)
            Button("下移", action: onMoveDown).disabled(!canMoveDown)
            Divider()
            Button("删除预设", role: .destructive, action: onDelete)
        }
    }
}

// MARK: - UI 组件: 分组卡片
/// 拖尾线段：把每帧都要用到的几何量提前算好，
/// 渲染时不再逐段创建 Path、也不重复算方向与新鲜度。
nonisolated struct TrailSegment {
    let start: CGPoint
    let end: CGPoint
    let normalX: Double
    let normalY: Double
    let freshness: Double
    let age: Double
    let seed: Int

    var isNeonLit: Bool {
        Int(Double(seed) / 1000.0 * 36) % 12 < 7
    }

    func sparkCenter(baseWidth: Double) -> CGPoint {
        let driftSpeed = 18.0 + Double(abs((seed * 7) % 30))
        let drift = max(0, age - 0.03) * driftSpeed
        let lateral = sin(Double((seed / 4) % 360) * .pi / 180) * baseWidth * 1.9
        return CGPoint(x: end.x + normalX * lateral, y: end.y + normalY * lateral + drift)
    }
}

nonisolated func trailSegments(from points: [TrailPoint], now: Date, life: Double) -> [TrailSegment] {
    guard points.count > 1, life > 0 else { return [] }
    var result: [TrailSegment] = []
    result.reserveCapacity(points.count - 1)
    for index in 1..<points.count {
        let previous = points[index - 1]
        let current = points[index]
        let age = now.timeIntervalSince(current.time)
        let freshness = max(0, 1 - age / life)
        if freshness <= 0 { continue }
        let dx = current.x - previous.x
        let dy = current.y - previous.y
        let length = max(0.001, sqrt(dx * dx + dy * dy))
        result.append(TrailSegment(
            start: CGPoint(x: previous.x, y: previous.y),
            end: CGPoint(x: current.x, y: current.y),
            normalX: -dy / length,
            normalY: dx / length,
            freshness: freshness,
            age: age,
            seed: Int(current.time.timeIntervalSinceReferenceDate * 1000)
        ))
    }
    return result
}

struct SectionCard<Content: View>: View {
    let icon: String
    let title: String
    let content: Content
    
    init(icon: String, title: String, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.5))
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
                    .kerning(1.0) // 增加字间距
            }
            
            VStack(spacing: 12) {
                content
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
    }
}

// MARK: - 4. 窗口视觉效果 (毛玻璃)
struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

// MARK: - 5. 辅助扩展
extension Color {
    init?(hex: String) {
        let hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        self.init(red: Double((rgb & 0xFF0000) >> 16) / 255.0, green: Double((rgb & 0x00FF00) >> 8) / 255.0, blue: Double(rgb & 0x0000FF) / 255.0)
    }
    func toHex() -> String? {
        // 直接读 cgColor.components 有坑：目录色（如 .red）、灰度色只有 2 个分量，
        // 广色域色还会超出 0...1，取不到就会让颜色被静默重置成白色。
        // 统一转换到 sRGB 再钳制到合法区间。
        guard let srgb = NSColor(self).usingColorSpace(.sRGB) else { return nil }
        func channel(_ value: CGFloat) -> Int {
            Int((min(max(value, 0), 1) * 255).rounded())
        }
        return String(
            format: "#%02X%02X%02X",
            channel(srgb.redComponent),
            channel(srgb.greenComponent),
            channel(srgb.blueComponent)
        )
    }
}

// MARK: - 6. 核心逻辑 (保持不变)
/// 全局坐标 → 覆盖层坐标的换算，面板预览和全局监听共用。
enum OverlayGeometry {
    /// 全局坐标（左下原点）→ 覆盖层视图坐标（左上原点，覆盖全部屏幕）
    static func mousePoint() -> CGPoint? {
        let union = ScreenUnion.frame
        guard union.height > 0 else { return nil }
        let location = NSEvent.mouseLocation
        return CGPoint(x: location.x - union.minX, y: union.maxY - location.y)
    }
}

/// 所有屏幕的并集（全局坐标，原点在主屏左下角）。
/// 单块透明覆盖层铺满全部屏幕，副屏和竖屏都能落点。
enum ScreenUnion {
    static var frame: CGRect {
        let screens = NSScreen.screens
        guard let first = screens.first else { return .zero }
        return screens.dropFirst().reduce(first.frame) { $0.union($1.frame) }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var overlayWindow: NSWindow?
    private static let hasLaunchedOnceKey = "hasLaunchedOnce"

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 显式设置 Dock 图标：老版本图标资源为空，系统会缓存成「白纸」，
        // 启动时用包内 AppIcon.icns 覆盖，确保 Dock 一定显示新图标。
        NSApp.setActivationPolicy(.regular)
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let icon = NSImage(contentsOf: iconURL) {
            NSApp.applicationIconImage = icon
        }

        RuntimeController.shared.start()
        layoutOverlay()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
        openPanelOnFirstLaunchIfNeeded()
        HotKeyManager.shared.sync()
        KeystrokeHUDController.shared.start()
        ScreenshotClickGuard.shared.startIfPermitted()
        startupLog.info("launch inputMonitoring=\(InputPermission.shared.isGranted, privacy: .public) hudEnabled=\(AppState.shared.keystrokeHUDEnabled, privacy: .public)")
        UpdateChecker.shared.checkIfDue()
    }

    func applicationWillTerminate(_ notification: Notification) {
        MagnifierController.shared.hide()
        KeystrokeHUDController.shared.stop()
        ScreenshotClickGuard.shared.stop()
        RuntimeController.shared.stop()
    }

    /// 预设分享深链（1.13）：clickboom://preset?… 由系统交给这里。
    /// 外部链接先解析校验，确认后才写入，不直接改预设库。
    func application(_ application: NSApplication, open urls: [URL]) {
        PresetDeepLinkRouter.handle(urls)
    }

    /// 第一次安装后主动亮一次面板，免得用户以为没打开；之后启动只留在菜单栏。
    private func openPanelOnFirstLaunchIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.hasLaunchedOnceKey) else { return }
        defaults.set(true, forKey: Self.hasLaunchedOnceKey)
        PanelPresenter.shared.show(retries: 6)
    }

    /// 点 Dock 图标时，如果面板已经被关掉，就重新打开（SwiftUI 的 Window 场景不会自愈）。
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // 不能用 flag：特效覆盖层窗口一直「可见」，它会让这个值恒为 true。
        let hasPanel = NSApp.windows.contains { $0.isVisible && $0.level == .normal && $0.canBecomeMain }
        if !hasPanel {
            PanelPresenter.shared.show()
        }
        return true
    }

    /// 插拔显示器、改分辨率、调整排列方式时重建覆盖层尺寸
    @objc private func screenParametersChanged() {
        layoutOverlay()
        AnnotationController.shared.screensChanged()
    }

    private let startupLog = Logger(subsystem: "mumu.AIGG.clickBoom", category: "keystroke")

    private func layoutOverlay() {
        let frame = ScreenUnion.frame
        guard frame.width > 0, frame.height > 0 else { return }

        if let window = overlayWindow {
            window.setFrame(frame, display: true)
            return
        }

        let window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .screenSaver
        window.ignoresMouseEvents = true
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        window.contentView = NSHostingView(rootView: EffectOverlayView())
        window.setFrame(frame, display: false)
        window.orderFrontRegardless()
        overlayWindow = window
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        // 从系统设置改完权限 / 登录项切回来时刷新状态
        InputPermission.shared.refresh()
        ScreenshotClickGuard.shared.startIfPermitted()
        LaunchAtLogin.shared.refresh()
    }
}

struct Particle: Identifiable {
    let id = UUID()
    var x, y, angle: Double
    var startTime: Date
    var variation: Double
    var effect: EffectStyle
    var intensity: Double
    var emoji: String
    var button: MouseButtonKind
}

/// 滑动拖尾上的一个采样点，时间用来做「越旧越淡」的衰减。
struct TrailPoint {
    var x, y: Double
    var time: Date
}

class EffectEngine: ObservableObject {
    /// 面板里的「预览」和覆盖层共用同一个引擎
    static let shared = EffectEngine()

    private let state: AppState
    private let budgetStore: EffectBudgetStore

    convenience init() {
        self.init(state: .shared)
    }

    convenience init(state: AppState) {
        self.init(state: state, budgetStore: .shared)
    }

    init(state: AppState, budgetStore: EffectBudgetStore) {
        self.state = state
        self.budgetStore = budgetStore
        // 预算降级时立即裁剪已有元素；升级不会补回已丢弃的粒子。
        budgetStore.$tier
            .removeDuplicates()
            .sink { [weak self] tier in self?.applyBudget(tier) }
            .store(in: &budgetSubscriptions)
    }

    /// 全屏连点时的粒子总量上限由当前预算档位决定，超出就丢掉最旧的一批。
    private var particleLimit: Int { budgetStore.tier.particleLimit }

    /// 拖尾的采样点上限同样跟随预算档位
    private var trailPointLimit: Int { budgetStore.tier.trailPointLimit }

    private var budgetSubscriptions: Set<AnyCancellable> = []

    @Published var particles: [Particle] = []
    /// 滑动拖尾的轨迹点，按时间从旧到新排列
    @Published private(set) var trailPoints: [TrailPoint] = []
    @Published private(set) var pointerPosition: CGPoint?
    @Published private(set) var spotlightPulseStart: Date?
    @Published private(set) var spotlightPulseButton: MouseButtonKind = .left

    private var lastClickTime = Date.distantPast
    private var comboLevel = 0
    private var lastTrailSampleTime = Date.distantPast
    /// 预览动画用：每次重新预览时自增，旧的一批定时投递就会自动作废
    private var previewToken = 0
    /// 点击音效的 30ms 防抖时间戳。
    private var lastClickSoundAt = Date.distantPast

    /// 拖尾在屏幕上停留多久：由拖尾自己的「停留时长」决定，与点击效果解耦
    var trailLifetime: TimeInterval {
        min(2.5, max(0.15, state.trailLifetimeMs / 1000.0))
    }

    func trigger(at point: CGPoint, button: MouseButtonKind = .left, force: Bool = false) {
        guard force || (state.isEnabled && !state.isPaused) else { return }
        playClickSoundIfNeeded()

        pointerPosition = point
        if state.spotlightEnabled {
            spotlightPulseStart = Date()
            spotlightPulseButton = button
        }

        let effect = state.randomEffectEnabled
            ? (EffectStyle.allCases.randomElement() ?? .spark)
            : state.effectStyle.wrappedValue

        let now = Date()
        if state.comboBoostEnabled {
            comboLevel = now.timeIntervalSince(lastClickTime) <= 1.0 ? min(comboLevel + 1, 8) : 1
            state.comboCount = comboLevel
            lastClickTime = now

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { [weak self] in
                guard let self, self.lastClickTime == now else { return }
                self.comboLevel = 0
                state.comboCount = 0
            }
        } else {
            comboLevel = 0
            state.comboCount = 0
        }

        let intensity = state.comboBoostEnabled
            ? min(1 + Double(max(comboLevel - 1, 0)) * 0.08, 1.4)
            : 1.0
        let count = effect == .emoji
            ? 1
            : min(32, Int((Double(state.particleCount) * intensity).rounded()))
        let emoji = effect == .emoji ? (state.emojiChoices.randomElement() ?? "✨") : ""
        var newParticles: [Particle] = []
        for i in 0..<count {
            let angle = (2 * .pi * Double(i)) / Double(count)
            // 用稳定的变化值让同一组粒子形状有轻微差异，避免每次都像复制出来的。
            let variation = Double((i * 37) % 100) / 100
            newParticles.append(Particle(
                x: point.x,
                y: point.y,
                angle: angle,
                startTime: now,
                variation: variation,
                effect: effect,
                intensity: intensity,
                emoji: emoji,
                button: button
            ))
        }
        let overflow = max(0, particles.count + newParticles.count - particleLimit)
        if overflow > 0 {
            particles.removeFirst(min(overflow, particles.count))
        }
        particles.append(contentsOf: newParticles)

        // 点击时顺手补一个拖尾光点：先画光带再点也没关系，两者互不抢占
        if state.isTrailActive && !force {
            beginTrail(at: point)
        }
    }

    /// 点击音效：只在真正产生特效时响，静默 / 暂停 / 排除都不会走到这里。
    private func playClickSoundIfNeeded() {
        let now = Date()
        guard ClickSoundLogic.shouldPlay(
            isEnabled: state.clickSoundEnabled,
            isRunning: true,
            secondsSinceLastPlay: now.timeIntervalSince(lastClickSoundAt)
        ) else { return }
        lastClickSoundAt = now
        ClickSoundEngine.shared.play(style: state.clickSoundStyle, volume: state.clickSoundVolume)
    }

    func updatePointer(at point: CGPoint, shouldExtendTrail: Bool) {
        pointerPosition = point
        if shouldExtendTrail {
            extendTrail(at: point)
        }
    }

    // MARK: 滑动拖尾

    /// 按下鼠标时补一个光点：只点击不移动也能看到反馈，同时结束正在播放的预览动画。
    func beginTrail(at point: CGPoint) {
        guard state.isTrailActive, state.isEnabled, !state.isPaused else { return }
        previewToken &+= 1

        let now = Date()
        if let last = trailPoints.last,
           now.timeIntervalSince(last.time) < 0.3,
           hypot(last.x - point.x, last.y - point.y) < 60 {
            // 离上一笔很近，接着画，避免在轨迹中间断开
        } else {
            trailPoints.removeAll(keepingCapacity: true)
        }
        appendTrailPoint(point, at: now)
        lastTrailSampleTime = now
    }

    /// 鼠标移动（滑动或拖动）时持续记录轨迹点；只要打开拖尾开关就生效
    func extendTrail(at point: CGPoint) {
        guard state.isTrailActive, state.isEnabled, !state.isPaused else { return }
        previewToken &+= 1

        let now = Date()
        // 高回报率鼠标一秒能发几百个事件，按 110Hz 采样已经足够顺滑
        guard now.timeIntervalSince(lastTrailSampleTime) >= 1.0 / 110.0 else { return }
        if let last = trailPoints.last {
            let dx = last.x - point.x
            let dy = last.y - point.y
            if dx * dx + dy * dy < 4 { return }
        }
        lastTrailSampleTime = now
        appendTrailPoint(point, at: now)
    }

    private func appendTrailPoint(_ point: CGPoint, at time: Date) {
        trailPoints.append(TrailPoint(x: point.x, y: point.y, time: time))
        if trailPoints.count > trailPointLimit {
            trailPoints.removeFirst(trailPoints.count - trailPointLimit)
        }
    }

    /// 面板和菜单栏的「预览」：点击效果照常播放；开了拖尾就额外模拟一段滑动。
    func preview(at point: CGPoint) {
        if state.isTrailActive {
            previewTrail(at: point)
        }
        trigger(at: point, force: true)
    }

    /// 只播放拖尾动画，不触发点击效果：面板里的「预览拖尾」按钮用
    func previewTrailOnly(at point: CGPoint) {
        guard state.isTrailActive else { return }
        previewTrail(at: point)
    }

    private func previewTrail(at point: CGPoint) {
        previewToken &+= 1
        let token = previewToken
        trailPoints.removeAll(keepingCapacity: true)
        lastTrailSampleTime = .distantPast

        let spread = max(40.0, state.particleRadius * state.scale * 3.2)
        let start = CGPoint(x: point.x - spread, y: point.y + spread * 0.35)
        let end = CGPoint(x: point.x + spread, y: point.y - spread * 0.35)
        let steps = 26

        for index in 0...steps {
            let t = Double(index) / Double(steps)
            let x = start.x + (end.x - start.x) * t
            let y = start.y + (end.y - start.y) * t + sin(t * .pi * 1.35) * spread * 0.6
            // 逐点投递，画出一条从左向右划过的弧线，而不是整条同时出现
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.02 + Double(index) * 0.011) { [weak self] in
                guard let self, self.previewToken == token, self.state.isTrailActive else { return }
                self.appendTrailPoint(CGPoint(x: x, y: y), at: Date())
            }
        }
    }

    /// 状态或屏幕切换时同时清理可见元素和待投递预览，避免静默后留下光环或旧轨迹。
    func clearEffects() {
        previewToken &+= 1
        particles.removeAll(keepingCapacity: true)
        trailPoints.removeAll(keepingCapacity: true)
        pointerPosition = nil
        spotlightPulseStart = nil
        spotlightPulseButton = .left
        lastTrailSampleTime = .distantPast
        lastClickTime = .distantPast
        comboLevel = 0
        if state.comboCount != 0 { state.comboCount = 0 }
        // 静默、切换空间或屏幕后不从旧的负载结论继续降级
        budgetStore.restartIfIdle()
    }

    /// 预算档位变化：把超出新上限的元素裁掉，旧的拖尾点优先丢弃。
    func applyBudget(_ tier: EffectPerformanceTier) {
        if particles.count > tier.particleLimit {
            particles.removeFirst(particles.count - tier.particleLimit)
        }
        if trailPoints.count > tier.trailPointLimit {
            trailPoints.removeFirst(trailPoints.count - tier.trailPointLimit)
        }
    }

    func cleanUp(currentTime: Date) {
        let durationSec = state.durationMs / 1000.0
        let alive = particles.filter { currentTime.timeIntervalSince($0.startTime) < durationSec }
        // 只有真的清理掉粒子时才重新赋值：否则每帧都会触发一次 @Published 更新。
        if alive.count != particles.count {
            particles = alive
        }

        let trailLife = trailLifetime
        let aliveTrail = trailPoints.filter { currentTime.timeIntervalSince($0.time) < trailLife }
        if aliveTrail.count != trailPoints.count {
            trailPoints = aliveTrail
        }

        if let spotlightPulseStart,
           currentTime.timeIntervalSince(spotlightPulseStart) >= 0.42 {
            self.spotlightPulseStart = nil
        }

        // 动画全部结束后清空采样窗口，下一段动画重新从默认画质开始测量。
        // cleanUp 在视图更新中调用，延后一拍复位，避免在绘制过程中改档位。
        if particles.isEmpty, trailPoints.isEmpty, spotlightPulseStart == nil {
            let store = budgetStore
            DispatchQueue.main.async { [weak self] in
                guard let self,
                      self.particles.isEmpty,
                      self.trailPoints.isEmpty,
                      self.spotlightPulseStart == nil else { return }
                store.restartIfIdle()
            }
        }
    }
}

struct EffectOverlayView: View {
    @ObservedObject var engine = EffectEngine.shared
    @ObservedObject var appState = AppState.shared
    @ObservedObject private var runtime = RuntimeController.shared
    @ObservedObject private var accessibility = AccessibilitySettings.shared
    @ObservedObject private var budget = EffectBudgetStore.shared

    var body: some View {
        // 静止的聚光环靠鼠标位置变化驱动；只在有动画时按当前预算的刷新率绘制。
        TimelineView(.animation(
            minimumInterval: budget.tier.frameInterval,
            paused: engine.particles.isEmpty && engine.trailPoints.isEmpty && engine.spotlightPulseStart == nil
        )) { context in
            Canvas { ctx, size in
                // 只测 Canvas 绘制本身的耗时，用于决定是否降低同屏元素上限。
                let drawStartedAt = ProcessInfo.processInfo.systemUptime
                defer {
                    let drawEndedAt = ProcessInfo.processInfo.systemUptime
                    FrameCostProbe.shared.record(drawSeconds: drawEndedAt - drawStartedAt, at: drawEndedAt)
                }

                let now = context.date
                let durationSec = appState.durationMs / 1000.0
                let sizeVal = appState.particleSize
                let radius = appState.particleRadius
                let scale = appState.scale

                if appState.spotlightEnabled,
                   runtime.status.isRunning,
                   let pointer = engine.pointerPosition {
                    drawSpotlight(at: pointer, now: now, context: ctx)
                }

                // 拖尾先画，粒子叠在上面；透明度只作用于拖尾，不拖累点击效果
                ctx.opacity = appState.trailOpacity
                drawTrail(
                    now: now,
                    color: appState.trailColor,
                    size: appState.trailWidth,
                    scale: scale,
                    style: appState.trailStyle.wrappedValue,
                    context: ctx
                )
                ctx.opacity = 1

                for particle in engine.particles {
                    let elapsed = now.timeIntervalSince(particle.startTime)
                    if elapsed >= durationSec { continue }
                    let progress = elapsed / durationSec
                    drawEffect(
                        particle.effect,
                        particle: particle,
                        progress: progress,
                        color: appState.effectColor(for: particle.button),
                        size: sizeVal,
                        radius: radius,
                        scale: scale,
                        context: ctx
                    )
                }
            }
            .onChange(of: context.date) { _, newDate in engine.cleanUp(currentTime: newDate) }
        }
    }

    private func drawSpotlight(at point: CGPoint, now: Date, context: GraphicsContext) {
        let color = Color(hex: appState.spotlightColorHex) ?? .cyan
        let radius = max(18, appState.spotlightSize * 0.5)
        let opacity = min(1, max(0.05, appState.spotlightOpacity))

        var glow = Path()
        glow.addEllipse(in: CGRect(
            x: point.x - radius * 1.18,
            y: point.y - radius * 1.18,
            width: radius * 2.36,
            height: radius * 2.36
        ))
        context.stroke(glow, with: .color(color.opacity(opacity * 0.16)), lineWidth: max(7, radius * 0.22))

        var ring = Path()
        ring.addEllipse(in: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
        context.stroke(
            ring,
            with: .color(color.opacity(opacity)),
            style: StrokeStyle(lineWidth: max(2, radius * 0.065), lineCap: .round)
        )

        guard let pulseStart = engine.spotlightPulseStart else { return }
        let pulseColor = appState.distinguishMouseButtons
            ? appState.effectColor(for: engine.spotlightPulseButton)
            : color
        let progress = min(1, max(0, now.timeIntervalSince(pulseStart) / 0.42))
        let eased = 1 - pow(1 - progress, 3)
        let pulseRadius = radius * (0.72 + eased * 0.72)
        var pulse = Path()
        pulse.addEllipse(in: CGRect(
            x: point.x - pulseRadius,
            y: point.y - pulseRadius,
            width: pulseRadius * 2,
            height: pulseRadius * 2
        ))
        context.stroke(
            pulse,
            with: .color(pulseColor.opacity(opacity * (1 - progress) * 0.9)),
            style: StrokeStyle(lineWidth: max(2, radius * 0.08) * (1 - progress * 0.45), lineCap: .round)
        )
    }

    /// 以 (0,0) 为中心、边长 size 的爱心路径
    private func heartPath(size: CGFloat) -> Path {
        let w = size
        let h = size
        let ox = -w / 2
        let oy = -h / 2
        var path = Path()
        path.move(to: CGPoint(x: ox + w * 0.5, y: oy + h * 0.30))
        path.addCurve(
            to: CGPoint(x: ox + 0.0, y: oy + h * 0.30),
            control1: CGPoint(x: ox + w * 0.36, y: oy + h * 0.02),
            control2: CGPoint(x: ox + 0.0, y: oy + h * 0.04)
        )
        path.addCurve(
            to: CGPoint(x: ox + w * 0.5, y: oy + h * 1.0),
            control1: CGPoint(x: ox + 0.0, y: oy + h * 0.62),
            control2: CGPoint(x: ox + w * 0.30, y: oy + h * 0.80)
        )
        path.addCurve(
            to: CGPoint(x: ox + w * 1.0, y: oy + h * 0.30),
            control1: CGPoint(x: ox + w * 0.70, y: oy + h * 0.80),
            control2: CGPoint(x: ox + w * 1.0, y: oy + h * 0.62)
        )
        path.addCurve(
            to: CGPoint(x: ox + w * 0.5, y: oy + h * 0.30),
            control1: CGPoint(x: ox + w * 1.0, y: oy + h * 0.04),
            control2: CGPoint(x: ox + w * 0.64, y: oy + h * 0.02)
        )
        return path
    }

    private func brushBlockHash(_ date: Date) -> Double {
        let block = Int(date.timeIntervalSinceReferenceDate * 30.0)
        return Double(((block &* 2654435761) >> 8) & 255) / 255.0
    }

    /// 左右两条边围成一条宽度可变的闭合色带，一次填充；避免逐段圆帽在笔身留下“串珠”
    private func brushRibbon(
        points: [TrailPoint],
        widths: [Double],
        widthScale: Double,
        offsetFactor: Double
    ) -> Path {
        var path = Path()
        let count = points.count
        for i in 0..<count {
            let p = points[i]
            let prev = points[max(0, i - 1)]
            let next = points[min(count - 1, i + 1)]
            let dx = next.x - prev.x
            let dy = next.y - prev.y
            let len = max(0.001, sqrt(dx * dx + dy * dy))
            let nx = -dy / len
            let ny = dx / len
            let offset = widths[i] * offsetFactor
            let half = widths[i] * widthScale * 0.5
            let wob = sin(p.x * 0.13 + p.y * 0.09) * 0.6
            let left = CGPoint(x: p.x + nx * (wob + offset + half), y: p.y + ny * (wob + offset + half))
            if i == 0 { path.move(to: left) } else { path.addLine(to: left) }
        }
        for i in (0..<count).reversed() {
            let p = points[i]
            let prev = points[max(0, i - 1)]
            let next = points[min(count - 1, i + 1)]
            let dx = next.x - prev.x
            let dy = next.y - prev.y
            let len = max(0.001, sqrt(dx * dx + dy * dy))
            let nx = -dy / len
            let ny = dx / len
            let offset = widths[i] * offsetFactor
            let half = widths[i] * widthScale * 0.5
            let wob = sin(p.x * 0.13 + p.y * 0.09) * 0.6
            path.addLine(to: CGPoint(x: p.x + nx * (wob + offset - half), y: p.y + ny * (wob + offset - half)))
        }
        path.closeSubpath()
        return path
    }

    /// 毛笔：整条轨迹一次填充成笔锋，宽度随速度变化，起笔与收笔自然收尖
    private func drawBrushStroke(
        now: Date,
        points: [TrailPoint],
        color: Color,
        baseWidth: Double,
        life: TimeInterval,
        context: GraphicsContext
    ) {
        guard !points.isEmpty else { return }

        if points.count == 1, let only = points.first {
            let freshness = max(0, 1 - now.timeIntervalSince(only.time) / life)
            let radius = max(1.2, baseWidth * 0.45 * (0.8 + 0.2 * freshness))
            var dot = Path()
            dot.addEllipse(in: CGRect(x: only.x - radius, y: only.y - radius, width: radius * 2, height: radius * 2))
            context.fill(dot, with: .color(color.opacity(0.8 * freshness)))
            return
        }

        let inkWidth = baseWidth * 1.7
        var widths = [Double](repeating: 0.4, count: points.count)
        for i in points.indices {
            let p = points[i]
            let freshness = max(0, 1 - now.timeIntervalSince(p.time) / life)
            var speed = 0.0
            if i > 0 {
                let prev = points[i - 1]
                let dt = max(0.001, p.time.timeIntervalSince(prev.time))
                let dx = p.x - prev.x
                let dy = p.y - prev.y
                speed = sqrt(dx * dx + dy * dy) / dt
            }
            let speedFactor = min(1.0, speed / 1300.0)
            let pressure = 1.5 - 1.0 * speedFactor
            let tailTaper = min(1.0, (Double(i) + 1) / 9.0)
            let wave = min(1.12, max(0.78,
                0.95 + 0.10 * sin(p.x * 0.11 + p.y * 0.07) + 0.06 * sin(p.x * 0.23 - p.y * 0.05)))
            let jitter = 0.92 + 0.16 * brushBlockHash(p.time)
            widths[i] = max(0.3, inkWidth * pressure * (0.45 + 0.55 * freshness) * tailTaper * wave * jitter)
        }

        // 墨晕
        context.fill(
            brushRibbon(points: points, widths: widths, widthScale: 1.55, offsetFactor: 0),
            with: .color(color.opacity(0.07))
        )
        // 笔身
        context.fill(
            brushRibbon(points: points, widths: widths, widthScale: 1.0, offsetFactor: 0),
            with: .color(color.opacity(0.85))
        )
        // 两侧毛锋：贴边一小条，让边缘不那么光滑
        for side in [-1.0, 1.0] {
            context.fill(
                brushRibbon(points: points, widths: widths, widthScale: 0.20, offsetFactor: 0.50 * side),
                with: .color(color.opacity(0.50))
            )
        }
        // 笔尖积墨，盖住色带末端的平口
        if let head = points.last {
            let freshness = max(0, 1 - now.timeIntervalSince(head.time) / life)
            let radius = max(1.2, widths[widths.count - 1] * 0.55)
            var dot = Path()
            dot.addEllipse(in: CGRect(x: head.x - radius, y: head.y - radius, width: radius * 2, height: radius * 2))
            context.fill(dot, with: .color(color.opacity(0.85 * freshness)))
        }
    }

    /// Catmull-Rom 平滑：只对拉得开的采样点做自适应细分，时间线性插值保证速度不变
    private func smoothedTrail(_ points: [TrailPoint]) -> [TrailPoint] {
        guard points.count > 2 else { return points }
        var result: [TrailPoint] = []
        result.reserveCapacity(points.count * 2)
        for index in 0..<(points.count - 1) {
            let p0 = points[max(0, index - 1)]
            let p1 = points[index]
            let p2 = points[index + 1]
            let p3 = points[min(points.count - 1, index + 2)]
            let dx = p2.x - p1.x
            let dy = p2.y - p1.y
            let distance = sqrt(dx * dx + dy * dy)
            let steps = max(1, min(3, Int(ceil(distance / 10.0))))
            let span = p2.time.timeIntervalSince(p1.time)
            for step in 0..<steps {
                let t = Double(step) / Double(steps)
                result.append(TrailPoint(
                    x: catmullRom(p0.x, p1.x, p2.x, p3.x, t),
                    y: catmullRom(p0.y, p1.y, p2.y, p3.y, t),
                    time: p1.time.addingTimeInterval(span * t)
                ))
            }
        }
        if let last = points.last {
            result.append(last)
        }
        return result
    }

    private func catmullRom(_ p0: Double, _ p1: Double, _ p2: Double, _ p3: Double, _ t: Double) -> Double {
        let t2 = t * t
        let t3 = t2 * t
        return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
    }

    /// 画滑动拖尾：每段独立淡出，头部再叠一个光点；不同样式用不同笔触
    private func drawTrail(
        now: Date,
        color: Color,
        size: Double,
        scale: Double,
        style: TrailStyle,
        context: GraphicsContext
    ) {
        let points = smoothedTrail(engine.trailPoints)
        guard let head = points.last else { return }

        let life = engine.trailLifetime
        let baseWidth = max(2.0, size * 0.42 * scale)
        // 减弱动态效果时，头部光晕不做呼吸缩放
        let pulse = accessibility.reduceMotion
            ? 1.0
            : 0.88 + 0.12 * sin(now.timeIntervalSinceReferenceDate * 9.0)

        // 毛笔不是分段描边，而是整条轨迹一次填充成笔锋；必须在分桶之前走自己的路径，
        // 否则会落到下面的 switch 里被跳过，整种样式直接不显示。
        if style == .brush {
            drawBrushStroke(now: now, points: points, color: color, baseWidth: baseWidth, life: life, context: context)
            return
        }

        // 逐段 stroke 的开销随采样点线性增长：180 个点时每种样式每帧要画 500+ 次，
        // 高刷屏上很容易掉帧。这里先按「新鲜度」把线段装进 8 个桶，每个桶合并成一条
        // Path 只描边一次，观感几乎不变，描边次数从数百降到几十。
        let bucketCount = 8
        let segments = trailSegments(from: points, now: now, life: life)
        guard !segments.isEmpty else { return }
        var buckets = Array(repeating: [TrailSegment](), count: bucketCount)
        for segment in segments {
            let index = min(bucketCount - 1, max(0, Int((1 - segment.freshness) * Double(bucketCount))))
            buckets[index].append(segment)
        }

        func path(for segments: [TrailSegment]) -> Path {
            var path = Path()
            for segment in segments {
                path.move(to: segment.start)
                path.addLine(to: segment.end)
            }
            return path
        }

        func bucketFreshness(_ index: Int) -> Double {
            max(0, 1 - (Double(index) + 0.5) / Double(bucketCount))
        }

        switch style {
        case .brush:
            // 毛笔在 drawTrail 开头整条绘制，这里不会走到
            break
        case .classic:
            // 平滑变细的实体光带：柔光 + 主体 + 白色亮芯
            for (index, segments) in buckets.enumerated() where !segments.isEmpty {
                let freshness = bucketFreshness(index)
                let fade = freshness * freshness
                let width = baseWidth * (0.35 + 0.65 * freshness)
                let merged = path(for: segments)
                context.stroke(merged, with: .color(color.opacity(0.16 * fade)),
                               style: StrokeStyle(lineWidth: width * 2.4, lineCap: .round, lineJoin: .round))
                context.stroke(merged, with: .color(color.opacity(0.85 * fade)),
                               style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
                context.stroke(merged, with: .color(.white.opacity(0.28 * fade)),
                               style: StrokeStyle(lineWidth: max(1, width * 0.28), lineCap: .round, lineJoin: .round))
            }
        case .neon:
            // 霓虹：灯管等宽、整体断续闪烁，外圈始终留一层辉光。
            // 闪烁是按时间相位整段切的，所以先按「亮 / 灭」分成两组，各画一遍。
            let neonFlicker = 0.80 + 0.20 * sin(now.timeIntervalSinceReferenceDate * 33)
            var lit: [TrailSegment] = []
            var dim: [TrailSegment] = []
            for segment in segments {
                if segment.isNeonLit { lit.append(segment) } else { dim.append(segment) }
            }
            if !dim.isEmpty {
                let merged = path(for: dim)
                context.stroke(merged, with: .color(color.opacity(0.012)),
                               style: StrokeStyle(lineWidth: baseWidth * 2.8, lineCap: .round, lineJoin: .round))
                context.stroke(merged, with: .color(color.opacity(0.02)),
                               style: StrokeStyle(lineWidth: baseWidth * 2.8 * 0.55, lineCap: .round))
            }
            if !lit.isEmpty {
                let merged = path(for: lit)
                let tube = max(1.8, baseWidth * 0.60)
                context.stroke(merged, with: .color(color.opacity(0.05 * neonFlicker)),
                               style: StrokeStyle(lineWidth: baseWidth * 3.8, lineCap: .round, lineJoin: .round))
                context.stroke(merged, with: .color(color.opacity(0.14 * neonFlicker)),
                               style: StrokeStyle(lineWidth: baseWidth * 3.8 * 0.55, lineCap: .round))
                context.stroke(merged, with: .color(color.opacity(0.95 * neonFlicker)),
                               style: StrokeStyle(lineWidth: tube, lineCap: .round))
                context.stroke(merged, with: .color(.white.opacity(0.85 * neonFlicker)),
                               style: StrokeStyle(lineWidth: max(0.8, tube * 0.38), lineCap: .round))
            }
        case .comet:
            // 彗星：细亮脊 + 柔和尾焰，火星以不同速度往后下方散落
            var sparkPath = Path()
            for (index, segments) in buckets.enumerated() where !segments.isEmpty {
                let freshness = bucketFreshness(index)
                let fade = freshness * freshness
                let width = baseWidth * (0.35 + 0.65 * freshness)
                let plume = baseWidth * (0.5 + 0.8 * (1 - freshness))
                let merged = path(for: segments)
                context.stroke(merged, with: .color(color.opacity(0.08 * fade)),
                               style: StrokeStyle(lineWidth: plume * 1.6, lineCap: .round, lineJoin: .round))
                context.stroke(merged, with: .color(color.opacity(0.28 * fade)),
                               style: StrokeStyle(lineWidth: plume, lineCap: .round))
                context.stroke(merged, with: .color(.white.opacity(0.75 * fade)),
                               style: StrokeStyle(lineWidth: max(1.0, width * 0.28), lineCap: .round))
                for segment in segments where segment.seed % 4 == 0 {
                    let radius = max(0.7, baseWidth * 0.26 * (0.5 + 0.5 * freshness))
                    let center = segment.sparkCenter(baseWidth: baseWidth)
                    sparkPath.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius,
                                                    width: radius * 2, height: radius * 2))
                }
            }
            if !sparkPath.isEmpty {
                context.fill(sparkPath, with: .color(color.opacity(0.5)))
            }
        case .ribbon:
            // 丝带：宽而半透明的带面，宽度随采样点起伏，边缘更亮一些
            var leftEdge = Path()
            var rightEdge = Path()
            for (index, segments) in buckets.enumerated() where !segments.isEmpty {
                let freshness = bucketFreshness(index)
                let fade = freshness * freshness
                let width = baseWidth * (0.35 + 0.65 * freshness)
                let bandWidth = max(width * 1.8, width * 2.8)
                let merged = path(for: segments)
                context.stroke(merged, with: .color(color.opacity(0.16 * fade)),
                               style: StrokeStyle(lineWidth: bandWidth, lineCap: .round, lineJoin: .round))
                context.stroke(merged, with: .color(color.opacity(0.30 * fade)),
                               style: StrokeStyle(lineWidth: bandWidth * 0.55, lineCap: .round))
                let edgeOffset = bandWidth * 0.5
                for segment in segments {
                    leftEdge.move(to: CGPoint(x: segment.start.x + segment.normalX * edgeOffset,
                                              y: segment.start.y + segment.normalY * edgeOffset))
                    leftEdge.addLine(to: CGPoint(x: segment.end.x + segment.normalX * edgeOffset,
                                                 y: segment.end.y + segment.normalY * edgeOffset))
                    rightEdge.move(to: CGPoint(x: segment.start.x - segment.normalX * edgeOffset,
                                               y: segment.start.y - segment.normalY * edgeOffset))
                    rightEdge.addLine(to: CGPoint(x: segment.end.x - segment.normalX * edgeOffset,
                                                  y: segment.end.y - segment.normalY * edgeOffset))
                }
            }
            if !leftEdge.isEmpty {
                context.stroke(leftEdge, with: .color(color.opacity(0.45)),
                               style: StrokeStyle(lineWidth: 1, lineCap: .round))
                context.stroke(rightEdge, with: .color(color.opacity(0.45)),
                               style: StrokeStyle(lineWidth: 1, lineCap: .round))
            }
        case .stardust:
            // 不画连续线，只留下大小不一的光点
            for (index, segments) in buckets.enumerated() where !segments.isEmpty {
                let freshness = bucketFreshness(index)
                let fade = freshness * freshness
                let width = baseWidth * (0.35 + 0.65 * freshness)
                var dots = Path()
                var sparks = Path()
                for segment in segments {
                    let dotRadius = max(0.6, width * 0.32 + baseWidth * 0.12 * freshness)
                    dots.addEllipse(in: CGRect(x: segment.end.x - dotRadius, y: segment.end.y - dotRadius,
                                               width: dotRadius * 2, height: dotRadius * 2))
                    if segment.seed % 6 == 0 {
                        let sparkRadius = dotRadius * 0.55
                        sparks.addEllipse(in: CGRect(x: segment.end.x - sparkRadius, y: segment.end.y - sparkRadius,
                                                     width: sparkRadius * 2, height: sparkRadius * 2))
                    }
                }
                context.fill(dots, with: .color(color.opacity(0.75 * fade)))
                if !sparks.isEmpty {
                    context.fill(sparks, with: .color(.white.opacity(0.6 * fade)))
                }
            }
        }


        // 毛笔只留一点笔尖积墨，不做发光球
        if style == .brush {
            let brushHeadFreshness = max(0, 1 - now.timeIntervalSince(head.time) / life)
            if brushHeadFreshness > 0 {
                let dotRadius = max(1.4, baseWidth * 0.45 * (0.80 + 0.30 * brushHeadFreshness))
                var dot = Path()
                dot.addEllipse(in: CGRect(
                    x: head.x - dotRadius,
                    y: head.y - dotRadius,
                    width: dotRadius * 2,
                    height: dotRadius * 2
                ))
                context.fill(dot, with: .color(color.opacity(0.70 * brushHeadFreshness)))
            }
            return
        }

        // 头部光点：即使只是单击、没有移动，也能看到一下亮光
        let headFreshness = max(0, 1 - now.timeIntervalSince(head.time) / life)
        if headFreshness > 0 {
            let center = CGPoint(x: head.x, y: head.y)
            let headFactor: Double
            switch style {
            case .classic: headFactor = 1.15
            case .brush: headFactor = 0.9
            case .neon: headFactor = 0.75
            case .comet: headFactor = 1.85
            case .ribbon: headFactor = 0.7
            case .stardust: headFactor = 1.3
            }
            let haloScale: Double
            switch style {
            case .comet: haloScale = 3.6
            case .ribbon: haloScale = 2.2
            case .neon: haloScale = 2.2
            default: haloScale = 2.6
            }
            let sparkOpacity: Double
            switch style {
            case .neon: sparkOpacity = 0.95
            case .ribbon: sparkOpacity = 0.2
            case .comet: sparkOpacity = 0.9
            default: sparkOpacity = 0.75
            }
            let radius = max(3.0, baseWidth * headFactor) * (0.7 + 0.3 * headFreshness) * pulse
            var halo = Path()
            halo.addEllipse(in: CGRect(
                x: center.x - radius * haloScale,
                y: center.y - radius * haloScale,
                width: radius * haloScale * 2,
                height: radius * haloScale * 2
            ))
            context.fill(halo, with: .radialGradient(
                Gradient(colors: [color.opacity(0.42 * headFreshness), color.opacity(0)]),
                center: center,
                startRadius: 0,
                endRadius: radius * haloScale
            ))

            var core = Path()
            core.addEllipse(in: CGRect(
                x: center.x - radius,
                y: center.y - radius,
                width: radius * 2,
                height: radius * 2
            ))
            context.fill(core, with: .color(color.opacity(0.9 * headFreshness)))

            let sparkRadius = max(1.2, radius * 0.42)
            var spark = Path()
            spark.addEllipse(in: CGRect(
                x: center.x - sparkRadius,
                y: center.y - sparkRadius,
                width: sparkRadius * 2,
                height: sparkRadius * 2
            ))
            context.fill(spark, with: .color(.white.opacity(sparkOpacity * headFreshness)))

            // 彗核加一点十字星芒，和普通光点区分开
            if style == .comet {
                let flareLength = radius * 2.8
                var flare = Path()
                flare.move(to: CGPoint(x: center.x - flareLength, y: center.y))
                flare.addLine(to: CGPoint(x: center.x + flareLength, y: center.y))
                flare.move(to: CGPoint(x: center.x, y: center.y - flareLength))
                flare.addLine(to: CGPoint(x: center.x, y: center.y + flareLength))
                context.stroke(
                    flare,
                    with: .color(.white.opacity(0.40 * headFreshness)),
                    style: StrokeStyle(lineWidth: 1, lineCap: .round)
                )
            }
        }
    }

    private func drawEffect(
        _ effect: EffectStyle,
        particle: Particle,
        progress: Double,
        color: Color,
        size: Double,
        radius: Double,
        scale: Double,
        context: GraphicsContext
    ) {
        let eased = progress * (2 - progress)
        let cosA = cos(particle.angle)
        let sinA = sin(particle.angle)
        let boostedSize = size * particle.intensity
        let distance = eased * radius * scale * particle.intensity
        let fade = max(0, 1 - progress)
        // 开启「减弱动态效果」时，旋转与摇摆的幅度收到 1/5，尽量只保留位移和淡出
        let motion = accessibility.reduceMotion ? 0.2 : 1.0

        switch effect {
        case .spark:
            let length = boostedSize * (1 - eased)
            var path = Path()
            path.move(to: CGPoint(x: particle.x + distance * cosA, y: particle.y + distance * sinA))
            path.addLine(to: CGPoint(x: particle.x + (distance + length) * cosA, y: particle.y + (distance + length) * sinA))
            context.stroke(path, with: .color(color.opacity(fade)), lineWidth: 2.5)

        case .ripple:
            let expandedRadius = radius * scale * particle.intensity
            let ringRadius = (expandedRadius * 0.15) + (expandedRadius * 0.85 * eased) + particle.variation * expandedRadius * 0.3
            var ring = Path()
            let arcSize = 0.32 + particle.variation * 0.18
            ring.addArc(
                center: CGPoint(x: particle.x, y: particle.y),
                radius: ringRadius,
                startAngle: .radians(particle.angle - arcSize),
                endAngle: .radians(particle.angle + arcSize),
                clockwise: false
            )
            context.stroke(
                ring,
                with: .color(color.opacity(fade * 0.75)),
                style: StrokeStyle(lineWidth: max(1.25, boostedSize * 0.16), lineCap: .round)
            )

        case .burst:
            let rayLength = boostedSize * (1.2 - eased * 0.8)
            var ray = Path()
            ray.move(to: CGPoint(x: particle.x + distance * 0.35 * cosA, y: particle.y + distance * 0.35 * sinA))
            ray.addLine(to: CGPoint(x: particle.x + (distance + rayLength) * cosA, y: particle.y + (distance + rayLength) * sinA))
            context.stroke(ray, with: .color(color.opacity(fade)), lineWidth: max(2, boostedSize * 0.22))

            if particle.variation < 0.05 {
                let dotRadius = max(1.5, boostedSize * 0.2 * fade)
                var dot = Path()
                dot.addEllipse(in: CGRect(x: particle.x - dotRadius, y: particle.y - dotRadius, width: dotRadius * 2, height: dotRadius * 2))
                context.fill(dot, with: .color(color.opacity(fade * 0.85)))
            }

        case .confetti:
            let fall = eased * radius * scale * particle.intensity * 1.35
            let drift = distance * 0.45
            let center = CGPoint(
                x: particle.x + drift * cosA,
                y: particle.y + drift * sinA + fall
            )
            let pieceSize = max(3, boostedSize * (0.55 + particle.variation * 0.55) * (1 - eased * 0.25))
            let rotation = particle.angle + progress * (.pi * 1.5) * motion + particle.variation
            let halfWidth = pieceSize * 0.55
            let halfHeight = pieceSize * 0.3
            let cosR = cos(rotation)
            let sinR = sin(rotation)
            let localCorners: [CGPoint] = [
                CGPoint(x: -halfWidth, y: -halfHeight),
                CGPoint(x: halfWidth, y: -halfHeight),
                CGPoint(x: halfWidth, y: halfHeight),
                CGPoint(x: -halfWidth, y: halfHeight)
            ]
            var corners: [CGPoint] = []
            for point in localCorners {
                let rotatedX = point.x * cosR - point.y * sinR
                let rotatedY = point.x * sinR + point.y * cosR
                corners.append(CGPoint(
                    x: center.x + rotatedX,
                    y: center.y + rotatedY
                ))
            }
            var piece = Path()
            piece.move(to: corners[0])
            corners.dropFirst().forEach { piece.addLine(to: $0) }
            piece.closeSubpath()
            context.fill(piece, with: .color(color.opacity(fade)))

        case .wave:
            // 三条环依次向外扩散；只让 0 号粒子负责画，避免多圈重叠成一团
            if particle.variation < 0.001 {
                let maxRadius = radius * scale * particle.intensity
                for index in 0..<3 {
                    let phase = (progress + Double(index) / 3.0)
                        .truncatingRemainder(dividingBy: 1.0)
                    let ringRadius = maxRadius * (0.10 + 0.95 * phase)
                    var wave = Path()
                    wave.addEllipse(in: CGRect(
                        x: particle.x - ringRadius,
                        y: particle.y - ringRadius,
                        width: ringRadius * 2,
                        height: ringRadius * 2
                    ))
                    context.stroke(
                        wave,
                        with: .color(color.opacity((1 - phase) * 0.68)),
                        lineWidth: max(1.5, boostedSize * 0.22) * (1 - phase * 0.45)
                    )
                }
            }

        case .starflare:
            // 尖细星芒：中心宽、尖端收拢的三角，外加一个只画一次的核心高光
            let flareLength = radius * scale * particle.intensity
                * (0.55 + particle.variation * 0.75)
                * (0.35 + eased * 0.85)
            let baseWidth = boostedSize * 0.24 * (1 - eased * 0.2)
            let normalX = -sinA
            let normalY = cosA
            let tip = CGPoint(
                x: particle.x + flareLength * cosA,
                y: particle.y + flareLength * sinA
            )
            var spike = Path()
            spike.move(to: CGPoint(x: particle.x + normalX * baseWidth,
                                   y: particle.y + normalY * baseWidth))
            spike.addLine(to: tip)
            spike.addLine(to: CGPoint(x: particle.x - normalX * baseWidth,
                                      y: particle.y - normalY * baseWidth))
            spike.closeSubpath()
            context.fill(spike, with: .color(color.opacity(fade)))

            if particle.variation < 0.001 {
                let coreRadius = max(2, boostedSize * 0.85) * (0.75 + 0.25 * eased)
                var core = Path()
                core.addEllipse(in: CGRect(
                    x: particle.x - coreRadius,
                    y: particle.y - coreRadius,
                    width: coreRadius * 2,
                    height: coreRadius * 2
                ))
                context.fill(core, with: .color(color.opacity(fade * 0.95)))
            }

        case .pixel:
            // 8-bit 小方块：边飞边旋转、边缩小
            let travel = eased * radius * scale * particle.intensity
                * (0.35 + particle.variation * 0.95)
            let side = max(2.5, boostedSize * (0.65 + particle.variation * 0.55) * (1 - eased * 0.25))
            var pixelContext = context
            pixelContext.translateBy(
                x: particle.x + travel * cosA,
                y: particle.y + travel * sinA
            )
            pixelContext.rotate(by: .radians((progress * 3.2 + particle.variation * 6.3) * motion))
            let square = Path(CGRect(x: -side / 2, y: -side / 2, width: side, height: side))
            pixelContext.fill(square, with: .color(color.opacity(fade)))

        case .hearts:
            // 爱心上浮 + 轻微摇摆旋转，按 variation 错峰起飞避免一开始挤成一坨
            let localP = min(1, progress * 1.12 + particle.variation * 0.10)
            let easedHeart = localP * (2 - localP)
            let spread = radius * scale * particle.intensity
            let lift = easedHeart * spread * 1.8
            let sway = sin(localP * .pi * 2.4 + particle.variation * 4) * spread * 0.22 * motion
            let heartX = particle.x + cosA * spread * 1.05 * easedHeart + sway
            let heartY = particle.y + sinA * spread * 0.28 * easedHeart - lift
                - particle.variation * boostedSize * 0.9
            let heartSize = max(9, boostedSize * 2.2 * (0.70 + 0.40 * (1 - easedHeart)))
            var heartContext = context
            heartContext.opacity = fade * 0.95
            heartContext.translateBy(x: heartX, y: heartY)
            heartContext.rotate(by: .radians(sin(localP * .pi * 1.6 + particle.variation * 3) * 0.32 * motion))
            heartContext.fill(heartPath(size: heartSize), with: .color(color))

        case .emoji:
            let popProgress = min(1, progress / 0.2)
            let popEase = 1 - pow(1 - popProgress, 3)
            let lift = eased * radius * scale * 0.65
            let sway = sin(progress * .pi * 2.2 + particle.variation * 5) * size * 0.35 * fade * motion
            let emojiScale = max(0.01, (0.45 + popEase * 0.55) * particle.intensity)
            let rotation = sin(progress * .pi * 1.4 + particle.variation * 3) * 0.16 * motion
            var emojiContext = context
            emojiContext.opacity = fade
            emojiContext.translateBy(
                x: particle.x + sway,
                y: particle.y - lift - particle.variation * size * 0.25
            )
            emojiContext.rotate(by: .radians(rotation))
            emojiContext.scaleBy(x: emojiScale, y: emojiScale)
            emojiContext.draw(
                Text(particle.emoji)
                    .font(.system(size: max(18, size * 2.2), weight: .regular)),
                at: .zero,
                anchor: .center
            )

        case .firework:
            // 焰火：向外炸开后受重力下坠，每颗粒子拖一条渐隐尾迹
            let spread = radius * scale * particle.intensity
            let gravity = eased * eased * spread * 0.85
            let headX = particle.x + distance * cosA
            let headY = particle.y + distance * sinA + gravity
            let trailLength = max(3, boostedSize * (1.6 - progress))
            let tailX = headX - trailLength * cosA
            let tailY = headY - trailLength * sinA

            var trail = Path()
            trail.move(to: CGPoint(x: tailX, y: tailY))
            trail.addLine(to: CGPoint(x: headX, y: headY))
            context.stroke(
                trail,
                with: .linearGradient(
                    Gradient(colors: [color.opacity(0), color.opacity(fade * 0.7)]),
                    startPoint: CGPoint(x: tailX, y: tailY),
                    endPoint: CGPoint(x: headX, y: headY)
                ),
                style: StrokeStyle(lineWidth: max(1.2, boostedSize * 0.15), lineCap: .round)
            )

            let headRadius = max(1, boostedSize * 0.17 * (0.6 + 0.4 * fade))
            var head = Path()
            head.addEllipse(in: CGRect(
                x: headX - headRadius,
                y: headY - headRadius,
                width: headRadius * 2,
                height: headRadius * 2
            ))
            context.fill(head, with: .color(color.opacity(fade * 0.95)))

            if particle.variation < 0.001 {
                let flashRadius = max(2, spread * 0.24 * (0.35 + eased * 0.65))
                var flash = Path()
                flash.addEllipse(in: CGRect(
                    x: particle.x - flashRadius,
                    y: particle.y - flashRadius,
                    width: flashRadius * 2,
                    height: flashRadius * 2
                ))
                context.fill(
                    flash,
                    with: .radialGradient(
                        Gradient(colors: [color.opacity(fade * 0.5), color.opacity(0)]),
                        center: CGPoint(x: particle.x, y: particle.y),
                        startRadius: 0,
                        endRadius: flashRadius
                    )
                )
            }

        case .bolt:
            // 闪电：沿角度折出 5 段锯齿，宽发光 + 细亮芯
            let span = radius * scale * particle.intensity
                * (0.45 + particle.variation * 0.55)
            let normalX = -sinA
            let normalY = cosA
            var points: [CGPoint] = [CGPoint(x: particle.x, y: particle.y)]
            for segment in 1...5 {
                let t = Double(segment) / 5.0
                let jitter = sin(t * 11 + particle.variation * 97 + Double(segment) * 13.7)
                    * boostedSize * 0.9 * (1 - t * 0.35) * motion
                points.append(CGPoint(
                    x: particle.x + span * t * cosA + normalX * jitter,
                    y: particle.y + span * t * sinA + normalY * jitter
                ))
            }

            var bolt = Path()
            bolt.move(to: points[0])
            for point in points.dropFirst() {
                bolt.addLine(to: point)
            }
            context.stroke(
                bolt,
                with: .color(color.opacity(fade * 0.22)),
                style: StrokeStyle(lineWidth: max(4, boostedSize * 0.7), lineCap: .round, lineJoin: .round)
            )
            context.stroke(
                bolt,
                with: .color(color.opacity(fade)),
                style: StrokeStyle(lineWidth: max(1.4, boostedSize * 0.16), lineCap: .round, lineJoin: .round)
            )

            if particle.variation < 0.08 {
                let coreRadius = max(2, boostedSize * 0.55 * (1 - eased * 0.5))
                var core = Path()
                core.addEllipse(in: CGRect(
                    x: particle.x - coreRadius,
                    y: particle.y - coreRadius,
                    width: coreRadius * 2,
                    height: coreRadius * 2
                ))
                context.fill(core, with: .color(color.opacity(fade * 0.9)))
            }
        }
    }
}

@MainActor
final class GlobalMouseMonitor: ObservableObject {
    private static let motionDispatchInterval: TimeInterval = 1.0 / 60.0

    private struct ClickConfiguration: Equatable {
        let mode: ClickTriggerMode
        let rightClickEnabled: Bool
        let tracksLongPress: Bool
    }

    private var globalMonitor: Any?
    private var localMonitor: Any?
    private var clickConfiguration: ClickConfiguration?
    private var clickGeneration = 0
    private var clickGesture = ClickGesture()
    private var motionGlobalMonitor: Any?
    private var motionLocalMonitor: Any?
    private var lastMotionDispatchTime = Date.distantPast
    private var shouldHandleInput: (() -> Bool)?

    var hasMotionMonitor: Bool {
        motionGlobalMonitor != nil || motionLocalMonitor != nil
    }

    func start(shouldHandleInput: @escaping () -> Bool) {
        self.shouldHandleInput = shouldHandleInput
    }

    func syncClicks(mode: ClickTriggerMode, rightClickEnabled: Bool, isRunning: Bool, engine: EffectEngine) {
        let tracksLongPress = isRunning && mode == .longPress
        let configuration = ClickConfiguration(mode: mode, rightClickEnabled: rightClickEnabled,
                                               tracksLongPress: tracksLongPress)
        guard shouldHandleInput != nil, clickConfiguration != configuration else { return }
        stopClicks()
        clickConfiguration = configuration
        let generation = clickGeneration
        var mask: NSEvent.EventTypeMask = [.leftMouseDown, .leftMouseUp, .rightMouseDown, .otherMouseDown]
        if tracksLongPress {
            mask.formUnion([.leftMouseUp, .rightMouseUp, .otherMouseUp,
                            .leftMouseDragged, .rightMouseDragged, .otherMouseDragged])
        }

        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self, weak engine] event in
            guard let input = Self.clickInput(for: event, tracksLongPress: tracksLongPress) else { return }
            DispatchQueue.main.async {
                self?.handleClick(input, engine: engine, generation: generation)
            }
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self, weak engine] event in
            if let input = Self.clickInput(for: event, tracksLongPress: tracksLongPress) {
                self?.handleClick(input, engine: engine, generation: generation)
            }
            return event
        }
    }

    func cancelPendingClicks() {
        clickGesture.reset()
    }

    private func handleClick(_ input: ClickInput, engine: EffectEngine?, generation: Int) {
        if input.kind == .leftDown, ScreenshotClickGuard.shared.consumeLeftClick(phase: input.phase) { return }
        guard generation == clickGeneration, let configuration = clickConfiguration, let engine,
              InputMapping.supports(input.kind, rightClickEnabled: configuration.rightClickEnabled) else { return }
        // 拖拽只用于取消候选，不在每个拖拽事件重新检查前台窗口。
        if input.phase != .dragged {
            guard shouldHandleInput?() == true, generation == clickGeneration else { return }
        }
        guard let button = clickGesture.receive(input, mode: configuration.mode,
                                                rightClickEnabled: configuration.rightClickEnabled),
              let point = OverlayGeometry.mousePoint() else { return }
        engine.trigger(at: point, button: button)
    }

    private static func clickInput(for event: NSEvent, tracksLongPress: Bool) -> ClickInput? {
        let kind: PointerInputKind
        let phase: ClickInput.Phase
        switch event.type {
        case .leftMouseDown: (kind, phase) = (.leftDown, .down)
        case .rightMouseDown: (kind, phase) = (.rightDown, .down)
        case .otherMouseDown: (kind, phase) = (.otherDown, .down)
        case .leftMouseUp: (kind, phase) = (.leftDown, .up)
        case .rightMouseUp: (kind, phase) = (.rightDown, .up)
        case .otherMouseUp: (kind, phase) = (.otherDown, .up)
        case .leftMouseDragged: (kind, phase) = (.leftDown, .dragged)
        case .rightMouseDragged: (kind, phase) = (.rightDown, .dragged)
        case .otherMouseDragged: (kind, phase) = (.otherDown, .dragged)
        default: return nil
        }
        let location = tracksLongPress ? (event.cgEvent?.unflippedLocation ?? NSEvent.mouseLocation) : .zero
        return ClickInput(phase: phase, kind: kind, buttonNumber: event.buttonNumber,
                          clickCount: phase == .down ? event.clickCount : 0,
                          timestamp: event.timestamp, location: location)
    }

    private static func motionInputKind(for eventType: NSEvent.EventType) -> PointerInputKind? {
        switch eventType {
        case .mouseMoved: return .mouseMoved
        case .leftMouseDragged: return .leftDrag
        case .rightMouseDragged: return .rightDrag
        case .otherMouseDragged: return .otherDrag
        default: return nil
        }
    }

    /// 聚光环和拖尾共用移动监听，避免重复注册全局事件。
    func syncMotion(enabled: Bool, engine: EffectEngine) {
        if enabled {
            startMotion(engine: engine)
        } else {
            stopMotion()
        }
    }

    private func startMotion(engine: EffectEngine) {
        guard motionGlobalMonitor == nil, motionLocalMonitor == nil else { return }

        let mask: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged]
        lastMotionDispatchTime = .distantPast

        motionGlobalMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self, weak engine] event in
            let shouldExtendTrail = Self.shouldExtendTrail(for: event)
            DispatchQueue.main.async {
                self?.dispatchMotion(to: engine, shouldExtendTrail: shouldExtendTrail)
            }
        }

        motionLocalMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self, weak engine] event in
            self?.dispatchMotion(to: engine, shouldExtendTrail: Self.shouldExtendTrail(for: event))
            return event
        }
    }

    /// 高回报率鼠标每秒会产生大量事件；进入主线程前按 60Hz 合并，保留顺滑度并降低功耗。
    private func dispatchMotion(to engine: EffectEngine?, shouldExtendTrail: Bool) {
        guard let engine else { return }
        let state = AppState.shared
        guard state.isEnabled,
              !state.isPaused,
              state.isTrailActive || state.spotlightEnabled else {
            syncMotion(enabled: false, engine: engine)
            return
        }

        let now = Date()
        guard now.timeIntervalSince(lastMotionDispatchTime) >= Self.motionDispatchInterval else { return }
        lastMotionDispatchTime = now
        guard shouldHandleInput?() == true else { return }

        guard let point = OverlayGeometry.mousePoint() else { return }
        engine.updatePointer(
            at: point,
            shouldExtendTrail: shouldExtendTrail && state.isTrailActive
        )
    }

    private func stopMotion() {
        if let motionGlobalMonitor {
            NSEvent.removeMonitor(motionGlobalMonitor)
            self.motionGlobalMonitor = nil
        }
        if let motionLocalMonitor {
            NSEvent.removeMonitor(motionLocalMonitor)
            self.motionLocalMonitor = nil
        }
        lastMotionDispatchTime = .distantPast
    }

    private static func shouldExtendTrail(for event: NSEvent) -> Bool {
        let state = AppState.shared
        guard let kind = motionInputKind(for: event.type) else { return false }
        return InputMapping.shouldExtendTrail(
            for: kind,
            triggerMode: state.trailTriggerMode,
            optionPressed: event.modifierFlags.contains(.option),
            commandPressed: event.modifierFlags.contains(.command),
            trailEnabled: state.isTrailActive,
            rightClickEnabled: state.rightClickEnabled
        )
    }

    private func stopClicks() {
        if let globalMonitor {
            NSEvent.removeMonitor(globalMonitor)
            self.globalMonitor = nil
        }
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
        clickConfiguration = nil
        clickGeneration &+= 1
        cancelPendingClicks()
    }

    /// 输入监控权限变化后重建监听：早期注册的监听不会随权限自动开始投递事件。
    func resetMonitors() {
        stopClicks()
        stopMotion()
    }

    func stop() {
        resetMonitors()
        shouldHandleInput = nil
    }
}
