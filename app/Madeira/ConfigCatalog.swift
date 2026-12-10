import SwiftUI

/// One option Madeira reads from Documents/madeira.cfg: a plain key
/// ("vram-mb = 4352") or an environment switch the app exports before Wine
/// starts ("env.MADEIRA_SWAP_COVERAGE = classic"). The list itself is
/// ConfigCatalog.generated.swift, written by build/tools/gen-config-catalog.py
/// from the code that reads each option; check-config-catalog.py fails when it
/// falls behind the code.
struct ConfigOption: Identifiable {
    enum Kind { case bool, int, text, choice }
    struct Choice: Hashable { let value: String; let label: String }

    let key: String
    let title: String
    let kind: Kind
    let defaultValue: String
    let category: String
    let note: String
    let choices: [Choice]
    let sources: [String]
    var id: String { key }
    /// 标题：有官方标题时用中文译名，否则退回技术键名。
    var displayTitle: String { ConfigCatalog.zhTitles[key] ?? (title.isEmpty ? key : title) }

    init(key: String, title: String, kind: Kind, defaultValue: String, category: String, note: String,
         choices: [(String, String)], sources: [String]) {
        self.key = key; self.title = title; self.kind = kind; self.defaultValue = defaultValue
        self.category = category; self.note = note; self.sources = sources
        self.choices = choices.map { Choice(value: $0.0, label: $0.1) }
    }
}

enum ConfigCatalog {
    /// 中文分组名（全部设置界面用）。
    static let zhCategories: [String: String] = [
        "App & front end": "应用与前端",
        "Audio": "音频",
        "Controllers": "手柄",
        "Debugging / logs": "调试与日志",
        "Direct3D 12": "Direct3D 12",
        "Direct3D 9/10/11 (DXMT)": "Direct3D 9/10/11（DXMT）",
        "Exceptions & threads": "异常与线程",
        "Media": "媒体",
        "Memory & JIT pool": "内存与 JIT 池",
        "Steam & Dock": "Steam 与 Dock",
        "Synchronisation": "同步",
        "Windows, display & input": "Windows、显示与输入",
        "Wine core (ntdll)": "Wine 核心（ntdll）",
        "Wine libraries": "Wine 库",
        "Wine server": "Wine 服务器",
        "x86 emulation (FEX)": "x86 模拟（FEX）",
    ]
    /// 中文开关名。键名本身保留英文，方便对照 madeira.cfg。
    static let zhTitles: [String: String] = [
        "d3d9": "Direct3D 9 前端（32 位）",
        "desktop-size": "虚拟桌面尺寸（宽x高）",
        "dxmt": "DXMT 选项（a=b;c=d）",
        "env.MADEIRA_EXE": "启动时运行的程序（Windows 路径或名称）",
        "env.MADEIRA_PROMOTE": "让屏幕保持最高刷新率",
        "env.MADEIRA_DINPUT_PAD": "把主机手柄作为 DirectInput 摇杆",
        "env.MADEIRA_HIDPAD_XINPUT": "HID 模式下手柄 1 仍保留 XInput",
        "env.MADEIRA_PAD_MODE": "手柄 API（1 号玩家）",
        "env.MADEIRA_PAD_OUTPUT": "振动、自适应扳机与灯条输出",
        "env.MADEIRA_WGI_HOST_PADS": "Windows.Gaming.Input 下的手柄",
        "env.MADEIRA_BAND_CENSUS": "按碎片统计 64 GB 地址段",
        "env.MADEIRA_EC_HOOK_TRACE": "记录模拟副本漏掉的代码补丁",
        "env.MADEIRA_IMAGE_PATCH_TRACE": "DLL 代码补丁跟踪",
        "env.MADEIRA_LEAN_DIAG": "精简诊断（停用会挂起线程的采样器）",
        "env.MADEIRA_POWER_PROBE": "每 5 秒记录 GPU 与设备功耗",
        "addr-scan": "更快的 GPU 地址查找",
        "ags-rewrite": "D3D12 AMD AGS 64 位原子改写",
        "async-submit": "D3D12 异步提交",
        "clear-defer": "清屏延后到真正画它的渲染通道",
        "clear-rects": "只清除游戏指定的矩形",
        "d3d12-binding-tier": "上报的资源绑定层级",
        "d3d12-raw-typed-views": "原始缓冲视图可按类型化读取",
        "d3d12-shader-pack": "D3D12 着色器缓存合并为两个包文件",
        "d3d12-typed-uav-load": "D3D12 类型化 UAV 读取（上报支持）",
        "d3d12-wave-ops": "上报 Wave 操作",
        "draw-dedup": "省略编码器已有的渲染状态",
        "dxbc-register-spaces": "着色器模型 5.1 中非 0 寄存器空间的资源",
        "encode-batch": "每个编码器一次 Metal 调用，而非每次绘制",
        "env.MADEIRA_X64_GRAPHICS_ENTRY": "可替换的 x64 图形方法入口",
        "f6-rar": "实验：fence 链 6 忽略读-读屏障",
        "fence-chain": "D3D12 fence 链模式",
        "fullscreen-window": "全屏时把游戏窗口铺满整屏",
        "gs-null-fragment": "无像素着色器的管线用空片元函数",
        "ind-probe": "ExecuteIndirect 探针（诊断）",
        "indirect-fast": "不为每条记录单独设置就编码 ExecuteIndirect",
        "metalfx-upscale": "MetalFX 放大倍率",
        "msc-fail-memo": "本次会话记住被拒的着色器",
        "msc-unbounded-retry": "用定长无界范围重试被拒着色器",
        "pso-lazy-libs": "只为在用管线保留着色器库",
        "pso-placeholder": "着色器转换失败的管线用占位管线",
        "quiet-log": "更省开销的 D3D12 日志（不输出普查帧）",
        "readback-far": "实验：空的剔除回读",
        "readback-swap": "D3D12 回读缓冲放在文件映射内存",
        "replay-split": "记录 D3D12 提交时间花在哪",
        "ring-share": "command list 之间共享参数缓冲",
        "rp-carry": "实验：渲染通道跨到下一个 command list",
        "rp-discard": "实验：DiscardResource 前后不加载不存储",
        "rp-lean": "渲染通道只填它用到的目标",
        "shader-cache-native": "原生读写 D3D12 着色器缓存",
        "skin-check": "诊断：检查 GPU 蒙皮网格",
        "skin-check-capture": "诊断：skin-check 复制数据流",
        "skin-check-every": "诊断：skin-check 窗口之间相隔的帧数",
        "skin-check-trace": "诊断：skin-check 跟踪整帧",
        "skin-dump": "诊断：skin-check 导出蒙皮数据",
        "static-cbv": "常量缓冲按录制时的内容读取",
        "typed-view-align": "类型化缓冲视图对齐",
        "typed-view-shadow": "偏移类型化视图的对齐副本",
        "upload-swap": "D3D12 上传缓冲放在文件映射内存",
        "view-census": "诊断：上报退化的缓冲视图",
        "vis-trace": "诊断：逐帧绘制与剔除回读",
        "env.DXMT_ENABLE_NVEXT": "上报为 NVIDIA 显卡（所有游戏）",
        "env.DXMT_SMALL_RINGS": "为这些程序使用小号 DXMT 暂存环",
        "env.MADEIRA_DXGI_BUDGET_EVENTS": "显存预算变化时通知游戏",
        "vram-mb": "显存预算（MB）",
        "env.MADEIRA_CTX_CPU_AREA": "跨线程从 x64 快照取 GetThreadContext",
        "env.MADEIRA_WG_VIDEO": "媒体：MP4 视频（32 位程序）",
        "avail-phys": "把 App 上限前的剩余内存报为可用",
        "avail-phys-cef-mb": "Chromium 看到的可用内存（MB）",
        "env.MADEIRA_FIXED_BASE_GUARD": "为固定基址游戏保留 0x140000000",
        "env.MADEIRA_PIN_GRAPHICS_DLLS": "保持图形 DLL 常驻",
        "env.MADEIRA_POOL_CODE_EXIT_RECLAIM": "程序退出后回收其代码缓冲",
        "env.MADEIRA_POOL_LOW_IMAGES": "小镜像放进空闲代码缓冲",
        "env.MADEIRA_POOL_RECYCLE_IMAGES": "镜像放进已退休的代码缓冲",
        "env.MADEIRA_PRELOAD_DLLS": "随 D3D12 设备预加载这些 DLL",
        "env.MADEIRA_RDR2_VA_HOLD": "为《荒野大镖客 2》留出 8960 MB",
        "env.MADEIRA_SC_PA_POOLS": "给 Social Club 的 PartitionAlloc 池留空间",
        "env.MADEIRA_SMALL_STACK_EXES": "这些程序的线程只留 2 MB 栈",
        "env.MADEIRA_SWAP_COVERAGE": "交换层覆盖范围",
        "env.MADEIRA_SWAP_RESERVE_MAX_MB": "交换层：最大可完整承载的预留（MB）",
        "env.MADEIRA_THREAD_STACK_SPILL": "内存紧张时新线程可用内核挑选的地址",
        "env.MADEIRA_X64_IMAGE_NOCOPY": "纯 x64 镜像不复制到 JIT 池",
        "pool": "JIT 池大小（MB）",
        "pool-low": "可执行窗口下方的 JIT 代码缓冲",
        "pool-low-margin": "代码缓冲区：窗口下方保留的 MB",
        "pool-mid": "拆分 JIT 池：使用两区之间的空闲段",
        "pool-page-fit": "让拆分池区域按内存页对齐",
        "pool-pair": "拆分 JIT 池：优先用窗口上方两段",
        "pool-split": "围绕主线程栈拆分 JIT 池",
        "swap-images": "交换层：纯 x64 DLL 与程序放进文件",
        "swap-mb": "交换层大小",
        "swap-min-mb": "交换层下限（MB）",
        "swap-mode": "交换层模式（2 = 宽泛）",
        "totalphys": "上报的物理内存（MB）",
        "env.MADEIRA_ONBOARDING": "首次运行的 Steam 设置向导",
        "eco": "能效调度",
        "eco-qos": "能效 QoS 等级",
        "env.MADEIRA_FASTSYNC": "Fastsync（进程内同步，默认）",
        "inproc-sync": "Madsync（进程内同步）",
        "env.MADEIRA_FPS_CAP": "固定帧率上限（fps）",
        "env.MADEIRA_FPS_GOV_BAND_MJ": "帧率调节：能量区间（mJ）",
        "env.MADEIRA_FPS_GOV_MAX": "帧率调节：最高上限（fps）",
        "env.MADEIRA_FPS_GOV_MIN": "帧率调节：最低上限（fps）",
        "env.MADEIRA_FPS_GOV_MW": "用帧率上限压住 CPU 功耗（mW）",
        "env.MADEIRA_GAME_DIALOG_CURSOR": "游戏启动器或对话框上的光标",
        "env.MADEIRA_INPUT_FOREGROUND": "无窗口时把游戏提到前台",
        "env.MADEIRA_KMT_ADAPTER": "给 GPU 用的 D3DKMT 适配器（WDDM 3.1）",
        "env.MADEIRA_TOUCH_XINPUT": "触屏手柄作为 XInput 1 号玩家",
        "env.MADEIRA_XINPUT": "实体手柄（XInput）",
        "cpu-count": "上报的 CPU 核心数（0 = 按设备）",
        "env.MADEIRA_ECO_NATIVE": "运行时辅助线程跑在能效核",
        "env.MADEIRA_FILE_INFO_FULL": "查文件大小时一并读属性",
        "env.MADEIRA_LOCK_ORPHAN": "孤儿锁回收模式",
        "env.MADEIRA_SC_CEF": "Social Club 的 Chromium 用单进程",
        "env.MADEIRA_SC_CEF_FLAGS": "SocialClubHelper.exe 的额外开关",
        "env.MADEIRA_SRV_FGETPATH": "服务器用一次调用取打开文件的路径",
        "env.MADEIRA_MFC": "微软 MFC（mfc140.dll、mfc140u.dll）",
        "env.MADEIRA_SRV_DIRECT": "简单服务器请求在调用线程直接执行",
        "env.MADEIRA_SRV_ECO_FOLLOW": "服务器线程跟随能效调度",
        "env.MADEIRA_SRV_FD_SOCKET": "文件描述符走进程套接字",
        "env.MADEIRA_SRV_IDLE_US": "服务器循环最长休眠（微秒）",
        "env.MADEIRA_SRV_LOG_ALL": "每个描述符的服务器日志都输出",
        "env.MADEIRA_TIMER_FAIRNESS": "窗口持续重绘时定时器仍能运行",
        "env.MADEIRA_FEX_CALLRET_ELIDE": "64 位 JIT 去掉调用返回影子栈",
        "env.MADEIRA_FEX_EC_BITMAP_CACHE": "用线程位图指针做原生代码检查",
        "env.MADEIRA_FEX_EC_EXIT_LEAN": "从 JIT 返回原生代码时走精简出口",
        "env.MADEIRA_FEX_EC_RET": "原生代码返回走返回预测器",
        "env.MADEIRA_FEX_EC_RET_DIRECT": "原生代码直接返回进 JIT",
    ]
    static func zhCategory(_ name: String) -> String { zhCategories[name] ?? name }
    /// Categories in the order the catalog lists them.
    static let categories: [String] = {
        var seen = Set<String>()
        return generated.map(\.category).filter { seen.insert($0).inserted }
    }()
    static let keys = Set(generated.map(\.key))
}

/// Settings › All settings: every catalogued option, editable in place.
/// Writing goes through MadeiraConfig.set, which keeps comments and every other
/// line of madeira.cfg; an option set back to Default is removed from the file.
struct AllSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var values: [String: String] = MadeiraConfig.all()
    @State private var search = ""
    @State private var changed = false
    @State private var newKey = ""
    @State private var newValue = ""

    private func matches(_ o: ConfigOption) -> Bool {
        search.isEmpty || [o.key, o.title, o.note, o.category].contains { $0.localizedCaseInsensitiveContains(search) }
    }
    private var otherKeys: [String] {
        values.keys.filter { !ConfigCatalog.keys.contains($0) && (search.isEmpty || $0.localizedCaseInsensitiveContains(search)) }.sorted()
    }

    private func binding(_ key: String) -> Binding<String?> {
        Binding(get: { values[key] }, set: { new in
            let v = new?.trimmingCharacters(in: .whitespaces)
            let stored = (v?.isEmpty ?? true) ? nil : v
            guard stored != values[key] else { return }
            MadeiraConfig.set(key, stored)
            values = MadeiraConfig.all()
            changed = true
            LogStore.shared.log("[all-settings] \(key) = \(stored ?? "(default)")")
        })
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Every other option Madeira reads from madeira.cfg. JIT pool, video memory, the swap tier, the sync engine and eco mode are in Settings › Memory & sync. Most options are read when Madeira starts, so close it from the app switcher after a change. Default leaves the option out of the file. Swipe left on a row to reset it.")
                        .font(.footnote).foregroundStyle(.secondary)
                    if changed {
                        Text("需要重启 Madeira（从后台关掉再打开）才会生效。").font(.footnote).foregroundStyle(.orange)
                    }
                }
                ForEach(ConfigCatalog.categories, id: \.self) { category in
                    let options = ConfigCatalog.generated.filter {
                        $0.category == category && !RuntimeMemorySyncSettings.featuredKeys.contains($0.key) && matches($0)
                    }
                    if !options.isEmpty {
                        Section(ConfigCatalog.zhCategory(category)) {
                            ForEach(options) { ConfigOptionRow(option: $0, value: binding($0.key)) }
                        }
                    }
                }
                if !otherKeys.isEmpty {
                    Section {
                        ForEach(otherKeys, id: \.self) { key in
                            ConfigOptionRow(option: ConfigOption(key: key, title: "", kind: .text, defaultValue: "",
                                                                 category: "", note: "", choices: [], sources: []),
                                            value: binding(key))
                        }
                    } header: { Text("madeira.cfg 中的其他项") } footer: {
                        Text("这些项写在你的 madeira.cfg 里，但 Madeira 代码没有按名字读取它们，例如以 env.FEX_* 传入的 FEX 选项。")
                    }
                }
                Section {
                    TextField("键名，或 env.NAME", text: $newKey)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().font(.body.monospaced())
                    TextField("值", text: $newValue)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().font(.body.monospaced())
                    Button("添加到 madeira.cfg") {
                        let k = newKey.trimmingCharacters(in: .whitespaces)
                        guard !k.isEmpty, !k.contains("="), !k.hasPrefix("#") else { return }
                        binding(k).wrappedValue = newValue
                        newKey = ""; newValue = ""
                    }
                    .disabled(newKey.trimmingCharacters(in: .whitespaces).isEmpty)
                } header: { Text("添加一项") } footer: {
                    Text("未列出的项，例如 env.FEX_TSOENABLED = 1。")
                }
            }
            .searchable(text: $search, prompt: "Search options")
            .navigationTitle("全部设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } } }
            .onAppear { values = MadeiraConfig.all() }
        }
    }
}

/// One option: its control, what the code says about it, its key and default.
struct ConfigOptionRow: View {
    let option: ConfigOption
    @Binding var value: String?
    @State private var draft = ""
    @FocusState private var editing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            control
            if !option.note.isEmpty {
                // 默认收起英文技术原文，避免整屏英文；需要时展开对照。
                DisclosureGroup("说明（英文原文）") {
                    Text(option.note).font(.caption2).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.caption2)
            }
            HStack(spacing: 8) {
                if !option.title.isEmpty { Text(option.key).font(.caption2.monospaced()) }
                if !option.defaultValue.isEmpty { Text("default \(option.defaultValue)").font(.caption2) }
                if value != nil { Text("设置").font(.caption2.weight(.semibold)).foregroundStyle(.tint) }
            }
            .foregroundStyle(.secondary)
        }
        .swipeActions {
            if value != nil { Button("重置", role: .destructive) { value = nil; draft = "" } }
        }
    }

    @ViewBuilder private var control: some View {
        switch option.kind {
        case .bool:
            Picker(option.displayTitle, selection: Binding(get: { value ?? "" }, set: { value = $0.isEmpty ? nil : $0 })) {
                Text("默认").tag("")
                Text("On").tag("1")
                Text("关").tag("0")
                if let v = value, !["1", "0"].contains(v) { Text(v).tag(v) }
            }
        case .choice:
            Picker(option.displayTitle, selection: Binding(get: { value ?? "" }, set: { value = $0.isEmpty ? nil : $0 })) {
                ForEach(option.choices, id: \.self) { Text($0.label).tag($0.value) }
                if let v = value, !option.choices.contains(where: { $0.value == v }) { Text("Custom: \(v)").tag(v) }
            }
        case .int, .text:
            HStack {
                Text(option.displayTitle).lineLimit(2)
                Spacer(minLength: 12)
                TextField("默认", text: $draft)
                    .multilineTextAlignment(.trailing)
                    .keyboardType(option.kind == .int ? .numbersAndPunctuation : .default)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .font(.body.monospaced())
                    .focused($editing)
                    .onSubmit { value = draft }
                    .frame(maxWidth: 170)
            }
            .onAppear { draft = value ?? "" }
            .onChange(of: value) { _, v in if !editing { draft = v ?? "" } }
            .onChange(of: editing) { _, on in if !on, draft != (value ?? "") { value = draft } }
        }
    }
}

/// Settings search: the All settings options that match, editable in place.
/// The options with a row of their own in Settings › Memory & sync are left out.
struct SettingsSearchResults: View {
    let query: String
    /// Bumped when a Settings sheet closes, so the rows re-read madeira.cfg.
    var refresh = 0
    @State private var values: [String: String] = MadeiraConfig.all()
    private static let limit = 60

    private var hits: [ConfigOption] {
        ConfigCatalog.generated.filter { o in
            !RuntimeMemorySyncSettings.featuredKeys.contains(o.key)
                && [o.key, o.title, o.note, o.category].contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }
    private func binding(_ key: String) -> Binding<String?> {
        Binding(get: { values[key] }, set: { new in
            let v = new?.trimmingCharacters(in: .whitespaces)
            let stored = (v?.isEmpty ?? true) ? nil : v
            guard stored != values[key] else { return }
            MadeiraConfig.set(key, stored)
            values = MadeiraConfig.all()
            LogStore.shared.log("[settings-search] \(key) = \(stored ?? "(default)")")
        })
    }

    var body: some View {
        let hits = self.hits
        Section {
            if hits.isEmpty {
                Text("No other options match \u{201C}\(query)\u{201D}.").foregroundStyle(.secondary)
            }
            ForEach(hits.prefix(Self.limit)) { ConfigOptionRow(option: $0, value: binding($0.key)) }
        } header: {
            Text(hits.isEmpty ? "Options" : "Options (\(hits.count))")
        } footer: {
            if hits.count > Self.limit {
                Text("Showing \(Self.limit) of \(hits.count). Refine the search, or open All settings.")
            } else if !hits.isEmpty {
                Text("多数选项只在 Madeira 启动时读取：改完请从后台切换器里划掉重开。")
            }
        }
        .onChange(of: refresh) { _, _ in values = MadeiraConfig.all() }
    }
}
