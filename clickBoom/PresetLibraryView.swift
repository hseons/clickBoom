import SwiftUI

struct PresetLibraryView: View {
    @ObservedObject var appState: AppState
    @Binding var searchText: String
    @Binding var favoritesOnly: Bool
    let onRename: (PresetSnapshot) -> Void
    let onShare: (PresetSnapshot) -> Void

    private var presets: [PresetSnapshot] {
        PresetLibraryLogic.filtered(appState.savedPresets, query: searchText, favoritesOnly: favoritesOnly)
    }

    private var canReorder: Bool {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !favoritesOnly
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("搜索预设名称", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                Toggle(isOn: $favoritesOnly) {
                    Image(systemName: favoritesOnly ? "star.fill" : "star")
                }
                .toggleStyle(.button)
                .help("只看收藏")
            }

            if presets.isEmpty {
                Text("没有匹配的预设。")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.5))
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(presets) { preset in
                    chip(for: preset)
                        .draggable(preset.id.uuidString)
                        .dropDestination(for: String.self) { items, _ in
                            return acceptDrop(items, onto: preset)
                        }
                }
            }

            Text(canReorder ? "右键管理预设；拖到另一项前可排序，也可用右键上移 / 下移。" : "清除搜索并关闭收藏筛选后可排序。")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.4))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func chip(for preset: PresetSnapshot) -> some View {
        SavedPresetChip(
            preset: preset,
            onApply: { appState.apply(preset) },
            onDelete: { appState.deletePreset(preset) },
            onRename: { onRename(preset) },
            onDuplicate: { appState.duplicatePreset(preset.id) },
            onFavorite: { appState.togglePresetFavorite(preset.id) },
            onMoveUp: { move(preset, offset: -1) },
            onMoveDown: { move(preset, offset: 1) },
            onShare: { onShare(preset) },
            canMoveUp: canReorder && appState.savedPresets.first?.id != preset.id,
            canMoveDown: canReorder && appState.savedPresets.last?.id != preset.id
        )
    }

    private func acceptDrop(_ items: [String], onto preset: PresetSnapshot) -> Bool {
        guard canReorder, items.count == 1,
              let id = UUID(uuidString: items[0]) else { return false }
        guard id != preset.id,
              appState.savedPresets.contains(where: { $0.id == id }) else { return false }
        appState.movePreset(id, before: preset.id)
        return true
    }

    private func move(_ preset: PresetSnapshot, offset: Int) {
        let all = appState.savedPresets
        guard let index = all.firstIndex(where: { $0.id == preset.id }),
              all.indices.contains(index + offset) else { return }
        if offset < 0 {
            appState.movePreset(preset.id, before: all[index - 1].id)
        } else {
            appState.movePreset(all[index + 1].id, before: preset.id)
        }
    }
}

/// 深链导入确认：合法链接展示「来自谁 / 名称 / 主要参数」，非法链接直接说明拒绝原因。
/// 用 sheet 而不是 alert，是因为摘要有多行，alert 里读不清。
struct PresetDeepLinkSheet: View {
    let prompt: PresetDeepLinkPrompt
    let onImport: (PresetDeepLink) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(iconColor)
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
            }

            switch prompt {
            case .ready(let link, let note):
                Text("对方分享了一套预设。导入后写入「我的预设」，同名会自动加（导入）后缀；导入前自动备份，可在「导入 / 导出」中撤销。")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)

                Text(link.summaryText)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.85))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color.white.opacity(0.06))
                    .cornerRadius(8)

                if let note {
                    Text(note)
                        .font(.system(size: 10))
                        .foregroundColor(.orange.opacity(0.9))
                }

                HStack {
                    Spacer()
                    Button("取消", action: onClose)
                        .keyboardShortcut(.cancelAction)
                    Button("导入") { onImport(link) }
                        .keyboardShortcut(.defaultAction)
                }
            case .rejected(let reason):
                Text("这条分享链接没有通过校验，已停止导入。")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                Text(reason)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.85))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color.orange.opacity(0.12))
                    .cornerRadius(8)
                HStack {
                    Spacer()
                    Button("关闭", action: onClose)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .padding(20)
        .frame(width: 420)
        .background(VisualEffectBlur(material: .hudWindow, blendingMode: .behindWindow))
    }

    private var title: String {
        switch prompt {
        case .ready: return "导入分享的预设？"
        case .rejected: return "无法导入分享的预设"
        }
    }

    private var icon: String {
        switch prompt {
        case .ready: return "link.circle.fill"
        case .rejected: return "exclamationmark.triangle.fill"
        }
    }

    private var iconColor: Color {
        switch prompt {
        case .ready: return .cyan
        case .rejected: return .orange
        }
    }
}
