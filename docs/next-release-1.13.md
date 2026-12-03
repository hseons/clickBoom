# 1.13 交付回顾：屏幕标注（预设分享与放大镜未做）

更新日期：2026-12-03。1.13.0 已交付「屏幕标注」；预设深链随 1.14.0 正式发版（2026-12-03，GitHub Release）；放大镜作为 1.14 的一部分交付。本文保留当时的判断，补上交付结果与偏差。

**状态：标注已交付（2026-11-24，v1.13.0 / 30）。** 173 个测试全绿；真机验证画笔、箭头、矩形、椭圆、文字、⇧ 约束、自动擦除、热键开关与 Esc 退出。**预设深链已随 1.14.0 发版（2026-12-03）**，最终 205 个测试全绿并完成真机投递验证；放大镜已作为 1.14 的一部分交付，见 [ROADMAP](../ROADMAP.md)。

## 一句话结论

1.13 的主线是「讲解」：让录屏观众看到的不只是指针、点击和按键，还有「我要说的是这块区域」。先做标注（无新权限、纯本地绘制），放大镜与预设分享按条件推进。拖尾渲染优化继续挂在「先测量再改」的条件下。

## 现状

1.12.0 之后，ClickBoom 的输入可视化已经齐了：

- 指针：聚光环、放大镜缺口（未做）
- 点击：11 种效果、6 种拖尾、右键/中键独立、连击放大
- 按键：键盘与快捷键 HUD（CGEventTap，安全输入隐藏）
- 场景：演示模式、按应用规则、免打扰时段、全屏静默

对照竞品，1.13 补上了标注；剩余缺口是放大镜（讲解侧）与预设分享（分发侧）。

## 竞品对照（2026-11，App Store API / GitHub API 实测）

| 产品 | 价格 | 标注 | 放大 | 键盘 | 按应用配置 | 备注 |
| --- | --- | --- | --- | --- | --- | --- |
| Presentify | $14.99 | 强：形状、文字、荧光笔、Shift 直线、自动擦除 | 无 | 无 | 无 | 能在全屏应用上画，按住 Fn 与底层应用交互；Sidecar |
| CursorFlow | 免费 + Pro | 有屏幕绘制 | 1.5–6× | 无 | 无 | 点击与拖尾宣称不需要辅助功能权限，只有放大镜要 Screen Recording |
| Pro Mouse | $7.99 | 有 drawing | zoom glass | 有（密码框不显示） | 有，Shortcut Sets 整套配置绑定 App | halo / spotlight 放在卖点首屏 |
| Mouzz | 免费 | 有 | 无 | 无 | 无 | 7 种点击样式 + 7 种拖尾 |
| KeyShow | 免费 | 无 | 有 | 有 | 无 | 放大镜用 Screen Recording |
| ClickLight | 开源 ★319 | 无 | 无 | 有 | 无 | 点击需 Accessibility、键盘需 Input Monitoring |
| KeyCastr | 开源 ★15,215 | 无 | 无 | 有，3 种模式 | 无 | 只做键盘就成立的产品 |
| Keyviz | 开源 ★9,797 | 无 | 无 | 有，含鼠标动作 | 无 | 样式与过滤最细 |
| ClickBoom 1.12 | 免费开源 | **无** | **无** | 有 | **有** | 效果数量、拖尾笔触、静默规则、性能预算领先 |

读法：标注是付费产品普遍具备、开源同类普遍缺失的能力；放大镜在免费产品里更常见，但都要 Screen Recording 权限。ClickBoom 的差异化仍是「输入可视化 + 规则体系」，标注是补全这条线，不是转向做白板。

## 痛点推演

1. **讲解时说不清位置**。录屏里说「点这里」，观众要在小窗口里找指针；聚光环只能指一个点，指不了一个区域。这是标注要解决的问题，不是放大镜。
2. **标注工具与演示工具割裂**。现在要标注得另开 Presentify 或系统预览，两个 App 抢焦点、快捷键打架，录屏窗口还多一层。
3. **放大镜的隐私成本被低估**。Screen Recording 是系统级权限，弹窗文案是「可以录制屏幕上的所有内容」；把它和标注一起塞进首次授权，会让用户在第一屏就遇到最吓人的那个弹窗。
4. **预设只能文件传**。现在导出 JSON 再发给别人，对方要找到导入入口；深链可以把「一套配色」变成一条可点击的链接。

## 方案

### 1. 标注层（已交付）

- 新文件：`clickBoom/AnnotationModel.swift`（纯逻辑：笔画、形状、命中、采样、自动擦除计时、200 笔上限）、`clickBoom/AnnotationGeometry.swift`（箭头 / 矩形 / 椭圆的路径、⇧ 约束与多屏坐标换算）、`clickBoom/AnnotationOverlayView.swift`（SwiftUI Canvas 与工具条）、`clickBoom/AnnotationController.swift`（模式状态机、窗口、文字输入、键盘事件）。
- 工具：画笔（自由曲线，按 1/120 s 采样、距离阈值 2pt 合并）、箭头（起点拖到终点，`⇧` 约束 15°）、矩形、椭圆、文字（点一下输入，回车落笔）；`⇧` 拖矩形 / 椭圆得到正方形 / 正圆。
- 颜色取当前点击效果颜色并去重，另给 6 个常用色；线宽三档（2 / 4 / 7pt），工具条上 `1` / `2` / `3` 切换。
- 自动擦除：最后一笔结束后 N 秒淡出（默认 3 秒，可关、可设 1–10 秒，0.45 秒淡出）；`⌘⌫` 立即清除全部，`⌘Z` 撤销。
- 窗口：**最终没有复用覆盖层窗口**。覆盖层保持 `ignoresMouseEvents = true` 不动，标注另建 `AnnotationWindow`（每屏一层，level `screenSaver + 1`，collectionBehavior `[.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]`），工具条为 `screenSaver + 2` 的 non-activating panel，跟随指针所在屏幕，进入时成为 key window 接收绘制事件，退出时关闭全部标注窗口并恢复原前台 App。这样 1.12 的覆盖层假设不变，标注状态机也不会和点击特效抢同一个窗口。
- 快捷键：`HotKeySlot.annotation = 3`，默认 ⌃⌥D；按下切换「标注开 / 关」，`Esc` 退出，`P` / `A` / `R` / `O` / `T` 切工具，`1` / `2` / `3` 切线宽，`⌘Z` 撤销，`⌘⌫` 清空。
- 文字输入：用 `NSTextField` 子视图；`NSHostingView` 是翻转坐标系（y 向下），输入框位置按 `contentView?.isFlipped` 分支计算，否则会落到屏幕外。回车通过 `control(_:textView:doCommandBy:)` 处理：输入法正在组合（`hasMarkedText()` 且当前输入源含 `inputmethod`）时放行选词，否则提交；`Esc` 取消并清理 field editor。
- 状态：`AppState.isAnnotating` 不持久化；标注时 `RuntimeStatus.annotating` 优先级在 paused 之后、演示模式之前，`isRunning = false`，点击特效、拖尾、聚光环和键盘 HUD 全部暂停；退出后状态立即恢复。控制面板与菜单栏快速面板都有入口，设置卡片支持录制快捷键、开关、自动擦除滑杆。
- 设置备份 schema 升到 v3，新增 `annotationHotKeySpec`、`annotationHotkeyEnabled`、`annotationAutoEraseEnabled`、`annotationAutoEraseSeconds` 四个可选字段；旧 v1 / v2 备份导入时保留当前标注设置。

### 2. 预设分享深链（小）

- URL scheme `clickboom://preset?id=...&name=...&v=1`，payload 为 base64url 的 `PresetSnapshot` JSON。
- 校验：schema 版本、字段范围、长度上限（8KB），非法直接拒绝并提示原因；导入前显示「来自谁 / 名称 / 主要参数」摘要，确认后才写入。
- 复用现有 `PresetArchive` 的合并与同名副本策略，不新增第四套导入逻辑。

### 3. 放大镜（条件性）

- 仅在标注交付后单独评估。技术路线：`ScreenCaptureKit` 单帧轮询（指针周围 160×160，5–10 fps），或 `CGWindowListCreateImage` 等价 API；权限文案单独一屏解释「只为放大指针周围，不保存、不上传」。
- 触发：`HotKeySlot.magnifier = 4`，按住显示、松开隐藏；倍率 2× / 4× / 6×。
- 不做的理由若成立：权限弹窗的观感成本 > 功能收益，且 CursorFlow / KeyShow 已经免费提供。

### 4. 拖尾渲染优化（条件性）

- 仍是 1.11 的约定：先按 `docs/performance-baseline.md` 跑 `CLICKBOOM_EFFECT_TIER` 三档对照，拿到 144Hz 单屏 trail-max 的 p90 与 CPU，再决定是否按年龄分桶合并 Path。
- 没有数据就不动绘制路径，避免用结构推断代替证据。

## 实施顺序（实际）

1. `AnnotationModel` + `AnnotationGeometry` + 单元测试（无 UI，可离线验证）。✅
2. `AnnotationOverlayView` + 独立 `AnnotationWindow` + 工具条 + 快捷键槽位。✅ 原计划「接到覆盖层」改成独立窗口，避免改 `ignoresMouseEvents`。
3. 自动擦除、撤销、清空、线宽与颜色。✅
4. 文字输入与输入法回车判定。✅ 计划外新增，真机上发现翻转坐标系与 marked text 两个坑。
5. 预设深链解析 + 导入摘要。✅ 2026-11-25 在主干完成：`DeepLinkPresetLogic.swift` + `Info.plist` scheme 注册 + 预设卡分享入口 + 导入确认 sheet。
6. 文档与发版：README、CHANGELOG、ROADMAP、备份 schema v3。✅

## 验收（实测）

- 标注：画笔 / 箭头 / 矩形 / 椭圆 / 文字均可画；`⇧` 得到 15° 吸附、正方形与正圆；`⌘Z` 撤销、`⌘⌫` 清空、`Esc` 退出；自动擦除 3 秒后淡出；标注期间点击特效与 HUD 不触发（HUD 为代码层验证），退出后恢复；多屏 / 竖屏坐标由单元测试覆盖（负坐标 union、竖屏 1080×1920、全局 ↔ 画布往返）。
- 回归：**173 个测试全绿**（1.12.4 的 145 个 + 28 个新增）；`./scripts/smoke.sh --no-build` 覆盖层、日志、进程正常，移动 CPU 峰值 22–23%，同机换回 1.12.4 连续两次实测 20% / 23%，属本机基线波动（阈值 12% 本来就过不了），不算回归；1.12 的演示模式、应用规则、键盘 HUD、点击音效行为未改。
- 真机：macOS 27.2.1 / Apple Silicon / 2560×1440，⌃⌥D、二次按下、Esc 均可进出标注；`1001` 画布与 `1002` 工具条出现 / 消失正常，覆盖层 `1000` 始终在。
- 深链（2026-11-25 实测，macOS 27.2.1 / Apple Silicon / 2560×1440，Debug 构建 + `open -a` 投递）：合法链接弹出确认 sheet，摘要显示分享者、名称与「效果 · 颜色 · 粒子数 · 大小 · 半径 / 动画 / 拖尾 / 聚光环」；点「导入」提示「已导入分享的预设「深链自测」：新增 1 个，更新 0 个，同名改名 0 个」；同一条链接再投一次变成「新增 0 个，更新 1 个」，列表里仍只有一份；`v=2` 提示「分享链接版本 2 暂不支持，当前是 v1」；截断 JSON 提示「预设数据不是合法的预设 JSON：JSON 结构不完整或字段类型不符（可能被截断）」。`swift test` 188 个全绿（新增 15 个）。

## 风险与解决

- ~~标注模式接管鼠标可能与「覆盖层忽略鼠标」冲突~~ → 用独立 `AnnotationWindow` 状态机，覆盖层完全不动；标注窗口 `canBecomeKey`，退出时恢复原前台 App。
- ~~标注模式下键盘事件被 HUD 捕获~~ → `KeystrokeHUDController.isAllowed` 增加 `guard !state.isAnnotating`，同时 `RuntimeStatus.annotating` 让状态行与菜单栏显示原因。
- ~~`NSHostingView` 坐标翻转导致文字框跑到屏幕外~~ → 按 `contentView?.isFlipped` 计算 y，单元测试之外用真机截图确认。
- ~~输入法组合期间回车被误判为提交~~ → 用 `TISCopyCurrentKeyboardInputSource` 判断当前是否为输入法，`hasMarkedText()` 时第一次回车只选词。
- 深链是外部输入，必须当成不可信数据解析：限长、限版本、限字段，不走 `NSKeyedUnarchiver`。
- 多屏 / 竖屏仍只有单元测试；本机没有第二块屏，未做实机验收。

## 遗留与下一步

- 多屏 / 竖屏目前只有单元测试，没有第二块实机屏幕；有外接屏时补一次真机验收，重点看工具条是否跟随指针屏幕、笔画是否落在正确画布。
- 放大镜未做：需要 Screen Recording，权限弹窗文案与首次授权时机要单独设计，等有干净账号实测后再决定。
- ~~预设深链未做~~ → 2026-11-25 在主干实现，2026-12-03 随 1.14.0 发版；1.13.0 安装包不含 `clickboom` scheme，装旧版的用户点链接会提示没有 App 能打开，升级到 1.14.0 后生效。
- 深链的提示 alert 未关闭时，新链接的确认 sheet 会等 alert 关掉后再出现（提示不会丢，只是延后）；要改需注意同帧内先关 alert 再弹 sheet 可能都不出现。
- 标注工具会记住上次使用的工具（画布 / 文字等），如果用户觉得每次进入都应该回到画笔，可以再改成每次 activate 重置为 `.pen`。

## 明确不做

- 白板 / 无限画布：那是另一个产品。
- 云同步、账号体系：与本地优先的定位冲突。
- 视频编辑式的后期标注：Screen Studio 的领域，ClickBoom 做「现场」。
- 英文界面：等交互稳定后统一做，避免两套文案反复改。

## 参考文献

- Mayer, R. E. (ed.). *The Cambridge Handbook of Multimedia Learning* (2nd ed.). Cambridge University Press, 2014. DOI: 10.1017/CBO9781139547369。signaling principle：箭头、圈选、高亮这类「信号」降低无关负荷，是标注有效性的理论依据。
- Guo, P. J., Kim, J., & Rubin, R. *How video production affects student engagement: an empirical study of MOOC videos*. L@S 2014. DOI: 10.1145/2556325.2566239。短于 6 分钟、讲解者出镜、语速快的视频参与度更高，支撑「现场标注优于事后剪辑」。
- Gutwin, C., & Greenberg, S. *Effects of awareness support on groupware usability*. CHI 1998. DOI: 10.1145/274644.274713；*The effects of workspace awareness support on the usability of real-time distributed group workspaces*. TOCHI 1999. DOI: 10.1145/329693.329696。远端指针与痕迹（telepointer / artifact）如何降低协作中的理解成本。
- CoShare: *a Multi-Pointer Collaborative Screen Sharing Tool*. 2023. DOI: 10.1145/3603555.3608524。多指针共享屏幕时的指针可视化设计。
