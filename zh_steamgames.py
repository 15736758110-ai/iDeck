import re

D = {
# SteamGames.swift
"Refreshing Steam library":"正在刷新 Steam 库","Cancel":"取消","Cancel download":"取消下载",
"Done":"完成","Keep downloading":"继续下载","Keep the Steam Cloud saves…":"保留 Steam 云存档…",
"Keep this device's saves":"保留本机存档","Keep this device's saves…":"保留本机存档…",
"Pause update":"暂停更新","Replace the cloud saves":"替换云存档",
"Replace the Steam Cloud saves and close":"替换 Steam 云存档并关闭","Resume update":"继续更新",
"Sync now":"立即同步","Try again":"重试","Uninstall":"卸载",
"Upload saves and close Madeira":"上传存档并关闭 Madeira","Use the Steam Cloud saves":"使用 Steam 云存档",
"In sync":"已同步","Pause":"暂停","Repair installed files":"修复已安装文件","Resume":"继续",
"Update available — download":"有可用更新 — 下载","View in the Steam Store":"在 Steam 商店中查看",
"One-time installs":"一次性安装项","Program":"程序","Start with":"启动方式","Download":"下载",
"Checking Steam Cloud…":"正在检查 Steam 云…","Choose…":"选择…",
"Downloaded parts are kept. Try again to continue where it stopped.":"已下载的部分会保留，重试可从中断处继续。",
"From Steam's launch configuration for this game.":"来自 Steam 为此游戏设置的启动配置。",
"From Steam's launch configuration for this game, with its arguments.":"来自 Steam 为此游戏设置的启动配置（含启动参数）。",
"Last Dock result":"上次 Dock 结果",
"No saves in Steam Cloud or on this device for this game.":"此游戏在 Steam 云和本机都没有存档。",
"Nothing is changed until you choose which to keep.":"在你选择保留哪一份之前，不会改动任何内容。",
"Not installed":"未安装","Not synced yet.":"尚未同步。",
"No Windows program was found in this game's install folder.":"在此游戏的安装目录里没有找到 Windows 程序。",
"Open":"打开","Refresh your Steam library and try again.":"刷新 Steam 库后重试。",
"Run at next start":"下次启动时运行",
"See your Steam games here and install them without leaving Madeira.":"在这里查看你的 Steam 游戏，不用离开 Madeira 就能安装。",
"Sign in to Steam":"登录 Steam","Sign in to Steam to use Steam Cloud.":"登录 Steam 才能使用 Steam 云。",
"Skip":"跳过","Steam Cloud":"Steam 云","The game":"该游戏",
"Smaller JIT pool (512 MB) for this launch":"本次启动使用更小的 JIT 池（512 MB）",
# 两个文件里剩余的整句
"Close Madeira from the app switcher and open it again to switch interfaces.":"从后台关掉 Madeira 再打开，即可切换界面。",
"Restart Madeira (close it from the app switcher) for these changes to apply.":"需要重启 Madeira（从后台关掉再打开）才会生效。",
"Close Madeira from the app switcher and open it again to use the new interface.":"从后台关掉 Madeira 再打开，即可使用新界面。",
"Controller controls feed XInput player 1. LS and RS are analogue sticks; ":"手柄控件会作为 XInput 的 1 号玩家输入。LS、RS 是模拟摇杆；",
"LT and RT are full-press triggers. Touch and physical controls can be used together.":"LT、RT 是全行程扳机。触屏控件和实体手柄可以同时使用。",
}

CALLS = ("Text","Section","Label","Button","Toggle","Picker","navigationTitle","accessibilityLabel","accessibilityValue")

def run(path):
    s = open(path, encoding="utf-8").read()
    hit = 0
    for en, zh in sorted(D.items(), key=lambda kv: -len(kv[0])):
        pat = re.compile(r'\b(' + "|".join(CALLS) + r')\("' + re.escape(en) + r'"')
        s, n = pat.subn(lambda m: m.group(1) + '("' + zh + '"', s)
        hit += n
    open(path, "w", encoding="utf-8").write(s)
    print(path, "替换", hit)

for p in ("app/Madeira/SteamGames.swift", "app/Madeira/ContentView.swift", "app/Madeira/Library.swift"):
    run(p)
