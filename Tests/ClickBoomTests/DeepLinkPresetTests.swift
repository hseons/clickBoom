import XCTest
@testable import ClickBoom

final class DeepLinkPresetTests: XCTestCase {
    @MainActor
    private func makePreset(name: String = "录屏·冰蓝") -> PresetSnapshot {
        PresetSnapshot(
            name: name,
            effect: EffectStyle.spark.rawValue,
            colorHex: "#66e8ff",
            count: 9,
            size: 8,
            radius: 18,
            durationMs: 420,
            scale: 0.9,
            emoji: "✨",
            trailEnabled: true,
            trailStyle: TrailStyle.neon.rawValue,
            trailColorHex: "#66E8FF",
            trailFollowsColor: true,
            trailWidth: 9,
            trailOpacity: 0.72,
            trailLifetimeMs: 560,
            trailTriggerMode: TrailTriggerMode.dragging.rawValue,
            spotlightEnabled: true,
            spotlightColorHex: "#66E8FF",
            spotlightSize: 72,
            spotlightOpacity: 0.58,
            distinguishMouseButtons: true,
            rightClickColorHex: "#FF9F43",
            middleClickColorHex: "#B48CFF"
        )
    }

    @MainActor
    private func payloadToken(_ preset: PresetSnapshot) throws -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return PresetDeepLinkCodec.base64URL(try encoder.encode(preset))
    }

    @MainActor
    private func makeLink(
        version: String? = "1",
        id: UUID? = UUID(),
        name: String? = "录屏",
        sender: String? = nil,
        data: String? = nil
    ) -> URL {
        var items: [String] = []
        if let version { items.append("v=\(version)") }
        if let id { items.append("id=\(id.uuidString)") }
        if let name {
            items.append("name=\(name.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? name)")
        }
        if let sender { items.append("from=\(sender)") }
        if let data { items.append("data=\(data)") }
        return URL(string: "clickboom://preset?\(items.joined(separator: "&"))")!
    }

    @MainActor
    private func assertFails(
        _ url: URL,
        _ expected: PresetDeepLinkError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(try PresetDeepLinkCodec.decode(url), file: file, line: line) { error in
            XCTAssertEqual(error as? PresetDeepLinkError, expected, file: file, line: line)
            XCTAssertFalse((error as NSError).localizedDescription.isEmpty, file: file, line: line)
        }
    }

    // MARK: - 正常路径

    @MainActor
    func testRoundTripPreservesPresetAndSender() throws {
        let preset = makePreset()
        let url = try PresetDeepLinkCodec.encode(preset, sender: "木木")
        XCTAssertTrue(url.absoluteString.hasPrefix("clickboom://preset?"))

        let link = try PresetDeepLinkCodec.decode(url)
        XCTAssertEqual(link.sender, "木木")
        XCTAssertEqual(link.preset.id, preset.id)
        XCTAssertEqual(link.preset.name, preset.name)
        XCTAssertEqual(link.preset.effect, preset.effect)
        XCTAssertEqual(link.preset.colorHex, "#66E8FF")
        XCTAssertEqual(link.preset.count, preset.count)
        XCTAssertEqual(link.preset.trailStyle, TrailStyle.neon.rawValue)
        XCTAssertEqual(link.preset.spotlightSize, 72)
        XCTAssertNil(link.preset.isFavorite)
        XCTAssertNil(link.preset.lastUsedAt)
    }

    @MainActor
    func testSummaryMentionsSenderNameAndMainParameters() throws {
        let link = try PresetDeepLinkCodec.decode(
            PresetDeepLinkCodec.encode(makePreset(name: "直播·霓虹"), sender: "阿强")
        )
        let summary = link.summaryText
        XCTAssertTrue(summary.contains("来自：阿强"))
        XCTAssertTrue(summary.contains("名称：直播·霓虹"))
        XCTAssertTrue(summary.contains("火花"))
        XCTAssertTrue(summary.contains("#66E8FF"))
        XCTAssertTrue(summary.contains("拖尾"))
        XCTAssertTrue(summary.contains("聚光环"))
    }

    @MainActor
    func testEncodingSanitizesPresetSoItCanAlwaysBeImported() throws {
        var preset = makePreset()
        preset.count = 999
        preset.colorHex = "not-a-color"
        preset.name = "   "
        let link = try PresetDeepLinkCodec.decode(PresetDeepLinkCodec.encode(preset))

        XCTAssertEqual(link.preset.count, 20)
        XCTAssertEqual(link.preset.colorHex, "#FFFFFF")
        XCTAssertEqual(link.preset.name, "导入预设")
    }

    // MARK: - 拒绝路径

    @MainActor
    func testRejectsOversizedLink() throws {
        let huge = String(repeating: "A", count: PresetDeepLinkCodec.maxURLLength)
        let url = makeLink(data: huge)
        assertFails(url, .urlTooLong(url.absoluteString.utf8.count))
    }

    @MainActor
    func testRejectsUnsupportedVersion() throws {
        assertFails(makeLink(version: "2"), .unsupportedVersion("2"))
        assertFails(makeLink(version: "abc"), .unsupportedVersion("abc"))
    }

    @MainActor
    func testRejectsMissingFields() throws {
        assertFails(makeLink(version: nil), .missingField("v"))
        assertFails(makeLink(id: nil), .missingField("id"))
        assertFails(makeLink(name: nil), .missingField("name"))
        assertFails(makeLink(), .missingField("data"))
        assertFails(makeLink(name: "   "), .invalidValue("预设名称为空"))
    }

    @MainActor
    func testRejectsInvalidBase64AndInvalidJSON() throws {
        assertFails(makeLink(data: "!!!not-base64!!!"), .invalidBase64)
        let garbage = PresetDeepLinkCodec.base64URL(Data("这并不是 JSON".utf8))
        XCTAssertThrowsError(try PresetDeepLinkCodec.decode(makeLink(data: garbage))) { error in
            guard case .invalidJSON? = error as? PresetDeepLinkError else {
                return XCTFail("unexpected error: \(error)")
            }
        }
    }

    @MainActor
    func testRejectsPayloadMissingRequiredField() throws {
        let json = """
        {"id":"\(UUID().uuidString)","name":"x","effect":"spark","colorHex":"#FFFFFF","count":6,"size":6,"radius":12,"durationMs":280,"scale":0.9}
        """
        let data = PresetDeepLinkCodec.base64URL(Data(json.utf8))
        assertFails(makeLink(data: data), .missingField("emoji"))
    }

    @MainActor
    func testRejectsOutOfRangeAndInvalidEnums() throws {
        var preset = makePreset()
        preset.count = 100
        let id = preset.id
        assertFails(
            makeLink(id: id, data: try payloadToken(preset)),
            .outOfRange("count（粒子数） = 100，允许 3…20")
        )

        var badEffect = makePreset()
        badEffect.effect = "lasershow"
        assertFails(
            makeLink(id: badEffect.id, data: try payloadToken(badEffect)),
            .invalidValue("effect = lasershow")
        )

        var badColor = makePreset()
        badColor.colorHex = "#12345"
        assertFails(
            makeLink(id: badColor.id, data: try payloadToken(badColor)),
            .invalidValue("colorHex = #12345")
        )

        var badTrail = makePreset()
        badTrail.trailStyle = "unknown"
        assertFails(
            makeLink(id: badTrail.id, data: try payloadToken(badTrail)),
            .invalidValue("trailStyle = unknown")
        )
    }

    @MainActor
    func testRejectsIDMismatchBetweenLinkAndPayload() throws {
        let preset = makePreset()
        assertFails(
            makeLink(id: UUID(), data: try payloadToken(preset)),
            .invalidValue("链接 id 与预设数据不一致")
        )
    }

    @MainActor
    func testRejectsWrongSchemeAndHost() {
        assertFails(URL(string: "https://preset?v=1")!, .unsupportedScheme("https"))
        assertFails(URL(string: "clickboom://other?v=1")!, .unsupportedHost("other"))
    }

    @MainActor
    func testSenderIsTrimmedCappedAndStrippedOfControlCharacters() throws {
        XCTAssertEqual(PresetDeepLinkCodec.sanitizedSender("  木\n木  "), "木木")
        XCTAssertNil(PresetDeepLinkCodec.sanitizedSender(" \n "))
        XCTAssertNil(PresetDeepLinkCodec.sanitizedSender(nil))
        let long = String(repeating: "长", count: 200)
        XCTAssertEqual(
            PresetDeepLinkCodec.sanitizedSender(long)?.count,
            PresetDeepLinkCodec.maxSenderLength
        )
    }

    // MARK: - 合并（重复导入不产生重复预设）

    @MainActor
    func testRepeatedImportUpdatesInsteadOfDuplicating() throws {
        let preset = makePreset(name: "同一个")
        let link = try PresetDeepLinkCodec.decode(PresetDeepLinkCodec.encode(preset))

        let first = PresetArchiveCodec.merge([link.preset], into: [])
        XCTAssertEqual(first.presets.count, 1)
        XCTAssertEqual(first.summary.added, 1)

        var edited = link.preset
        edited.colorHex = "#FF0000"
        let second = PresetArchiveCodec.merge([edited], into: first.presets)
        XCTAssertEqual(second.presets.count, 1)
        XCTAssertEqual(second.summary.updated, 1)
        XCTAssertEqual(second.summary.added, 0)
        XCTAssertEqual(second.presets[0].colorHex, "#FF0000")
    }

    @MainActor
    func testImportRenamesWhenNameAlreadyTakenByAnotherID() throws {
        var existing = makePreset(name: "录制")
        existing.id = UUID()
        var incoming = makePreset(name: "录制")
        incoming.id = UUID()

        let result = PresetArchiveCodec.merge([incoming], into: [existing])
        XCTAssertEqual(result.presets.count, 2)
        XCTAssertEqual(result.summary.added, 1)
        XCTAssertEqual(result.summary.renamed, 1)
        XCTAssertEqual(result.presets[1].name, "录制（导入）")
    }

    @MainActor
    func testDecodedLinkCarriesNothingIntoFavoritesOrRecentUse() throws {
        var preset = makePreset()
        preset.isFavorite = true
        preset.lastUsedAt = Date()
        let link = try PresetDeepLinkCodec.decode(PresetDeepLinkCodec.encode(preset))
        XCTAssertNil(link.preset.isFavorite)
        XCTAssertNil(link.preset.lastUsedAt)
    }

    // MARK: - 路由（纯解析层）

    @MainActor
    func testResolveIgnoresNonClickBoomURLs() throws {
        XCTAssertNil(PresetDeepLinkRouter.resolve([]))
        let foreign = try XCTUnwrap(URL(string: "https://example.com/preset?v=1"))
        XCTAssertNil(PresetDeepLinkRouter.resolve([foreign]))
    }

    @MainActor
    func testResolveReturnsFirstValidLink() throws {
        let good = try PresetDeepLinkCodec.encode(makePreset(name: "第一条"))
        let alsoGood = try PresetDeepLinkCodec.encode(makePreset(name: "第二条"))
        let prompt = try XCTUnwrap(PresetDeepLinkRouter.resolve([good, alsoGood]))
        guard case let .ready(link, note) = prompt else { return XCTFail("应解析为待确认") }
        XCTAssertEqual(link.preset.name, "第一条")
        XCTAssertEqual(note, "一次收到 2 条链接，只处理第一条。")
    }

    @MainActor
    func testResolveKeepsGoingAfterABrokenLink() throws {
        let broken = try XCTUnwrap(URL(string: "clickboom://preset?v=1&id=not-a-uuid&name=x&data=zzz"))
        let good = try PresetDeepLinkCodec.encode(makePreset(name: "可导入"))
        let prompt = try XCTUnwrap(PresetDeepLinkRouter.resolve([broken, good]))
        guard case let .ready(link, note) = prompt else { return XCTFail("坏链接应被跳过") }
        XCTAssertEqual(link.preset.name, "可导入")
        // 坏链接被跳过，但要让用户知道漏了一条，而不是无声无息。
        XCTAssertEqual(note, "一次收到 2 条链接，只处理第一条。另有 1 条链接无法识别，已跳过。")
    }

    @MainActor
    func testResolveReportsFirstFailureWhenNothingDecodes() throws {
        let broken = try XCTUnwrap(URL(string: "clickboom://preset?v=1&id=not-a-uuid&name=x&data=zzz"))
        let prompt = try XCTUnwrap(PresetDeepLinkRouter.resolve([broken]))
        guard case let .rejected(reason) = prompt else { return XCTFail("应给出拒绝原因") }
        XCTAssertFalse(reason.isEmpty)
        XCTAssertTrue(reason.contains("id"), reason)
    }

    @MainActor
    func testResolveHasNoSideEffectsOnSharedState() throws {
        let good = try PresetDeepLinkCodec.encode(makePreset(name: "纯解析"))
        _ = PresetDeepLinkRouter.resolve([good])
        // 解析层只做解析：真正的写入发生在 handle(_:) 里，测试环境不应被污染。
        XCTAssertNil(AppState.shared.pendingPresetDeepLinkPrompt)
    }

    func testNoteIsSilentForASingleCleanLink() {
        XCTAssertNil(PresetDeepLinkRouter.note(candidates: 1, failures: 0))
    }

    func testNoteCountsSkippedLinksPluralAndSingular() {
        XCTAssertEqual(PresetDeepLinkRouter.note(candidates: 1, failures: 1), "另有 1 条链接无法识别，已跳过。")
        XCTAssertEqual(PresetDeepLinkRouter.note(candidates: 1, failures: 3), "另有 3 条链接无法识别，已跳过。")
        XCTAssertEqual(
            PresetDeepLinkRouter.note(candidates: 2, failures: 2),
            "一次收到 2 条链接，只处理第一条。另有 2 条链接无法识别，已跳过。"
        )
    }

    @MainActor
    func testHandleClearsCompetingSheetsBeforeShowingPrompt() throws {
        let good = try PresetDeepLinkCodec.encode(makePreset(name: "抢占窗口"))
        let appState = AppState.shared
        appState.presetTransferNotice = "上一次导出的结果"
        appState.pendingPresetImport = Data("{}".utf8)
        appState.presetImportPreview = "新增 1 个"

        PresetDeepLinkRouter.handle([good])

        // 窗口同一时间只放得下一个 sheet：旧的提示与待确认导入必须先让位，
        // 否则深链确认要等用户手动关掉弹窗才出现。
        XCTAssertNil(appState.presetTransferNotice)
        XCTAssertNil(appState.pendingPresetImport)
        XCTAssertEqual(appState.presetImportPreview, "")
        guard case let .ready(link, _)? = appState.pendingPresetDeepLinkPrompt else {
            return XCTFail("应写入待确认状态")
        }
        XCTAssertEqual(link.preset.name, "抢占窗口")

        appState.pendingPresetDeepLinkPrompt = nil
    }

    @MainActor
    func testHandleIgnoresLinksThatAreNotClickBoom() {
        let appState = AppState.shared
        appState.pendingPresetDeepLinkPrompt = nil
        PresetDeepLinkRouter.handle([])
        XCTAssertNil(appState.pendingPresetDeepLinkPrompt)
    }
}
