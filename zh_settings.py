import re, io, sys, collections

D = {
"Absolute":"绝对","Add executable":"添加程序","Advanced":"高级","Appearance":"外观",
"Application default":"应用默认","Aspect & scaling":"画面比例与缩放","Automatic":"自动",
"AVX and AVX2":"AVX 与 AVX2","Capture the next frame":"截取下一帧","Cards":"卡片",
"Choose cover image":"选择封面图",
"Closes the running session. Unsaved progress will be lost.":"会关闭当前运行中的会话，未保存的进度将丢失。",
"Compact cards":"紧凑卡片","Compact list":"紧凑列表","Compatibility & performance":"兼容性与性能",
"Controller":"手柄","Controller binds":"手柄按键","CPU cores reported":"上报的 CPU 核心数",
"Credits":"致谢","D3D9 anisotropic filtering":"D3D9 各向异性过滤","Default":"默认","Desktop":"桌面",
"Diagnostics":"诊断","Directly":"直接","Display":"显示","Display maximum":"显示上限","Done":"完成",
"Eco mode":"节能模式","Edit controls":"编辑控件","Enable JIT":"启用 JIT","Executable":"可执行文件",
"Extended logging":"扩展日志","Fast semaphore waits (experimental)":"快速信号量等待（实验性）",
"Fast synchronization":"快速同步","Find on Steam":"在 Steam 上查找","Folder size":"文件夹大小",
"FPS limit":"帧率上限","Frame generation (experimental)":"帧生成（实验性）","Game details":"游戏详情",
"Game menu":"游戏菜单","Game's own support":"游戏自带支持","GPU sync":"GPU 同步","Group by":"分组方式",
"Hold the display at its maximum rate":"让屏幕保持最高刷新率","Home Screen":"主屏幕","Installed":"已安装",
"Interface":"界面","In the Wine desktop":"在 Wine 桌面中","JIT pool":"JIT 池","Keyboard":"键盘",
"Keyboard and mouse":"键盘与鼠标","Last played":"最近游玩","Launch":"启动","Launch arguments":"启动参数",
"Library":"库","Library details":"库详情","Library layout":"库布局","Library options":"库选项",
"Liquid metal":"液态金属","List":"列表","Live diagnostic log":"实时诊断日志","Live logs":"实时日志",
"Lock landscape during play":"游玩时锁定横屏","Madeira Dock stopped":"Madeira Dock 已停止",
"Memory & sync":"内存与同步","MetalFX upscaling":"MetalFX 放大","Mouse & pointer":"鼠标与指针",
"Name":"名称",
"No executables here. Copy files into Madeira/wine/drive_c using Files.":"这里没有可执行文件。用「文件」把程序拷进 Madeira/wine/drive_c。",
"No games match your search.":"没有匹配搜索的游戏。","None":"无","Off":"关","On screen":"屏幕控件",
"Performance overlay":"性能浮层","Platform":"平台","Play":"开始游戏","Pointer":"指针",
"Pointer mode":"指针模式","Quit game":"退出游戏","Ready to play":"可以游玩","Recently added":"最近添加",
"Reduced-precision x87":"降精度 x87","Relative":"相对","Remove":"移除","Remove from library":"从库中移除",
"Report an NVIDIA GPU":"上报为 NVIDIA GPU","Reset":"重置","Reset all to defaults":"全部恢复默认",
"Reset to Recommended":"恢复为推荐设置","Resolution":"分辨率","Right stick as mouse":"右摇杆当鼠标",
"Session":"会话","Settings":"设置","Show game view":"显示游戏画面","Sort by":"排序方式","Start":"启动",
"Starting JIT":"正在启动 JIT","Start Windows services first":"先启动 Windows 服务",
"Swap coverage":"交换覆盖","Swap tier":"交换层级","Sync engine":"同步引擎","This game's config":"此游戏的配置",
"Touch":"触屏","Touch controls":"触摸控件","Uncapped":"不限帧","Use developer interface":"使用开发者界面",
"Video memory":"显存","Windows.Gaming.Input applies to the next launch.":"Windows.Gaming.Input 在下次启动生效。",
"Wine's C++ runtime":"Wine 的 C++ 运行库","XInput and DirectInput":"XInput 与 DirectInput",
"XInput and DirectInput applies to the next launch.":"XInput 与 DirectInput 在下次启动生效。",
"XInput and Windows.Gaming.Input":"XInput 与 Windows.Gaming.Input",
"About":"关于","All settings":"全部设置","Cancel":"取消","Choose":"选择","Clear Log":"清空日志",
"Close Madeira":"关闭 Madeira","Controller button for this action (keyboard & mouse mode)":"该动作对应的手柄按键（键鼠模式）",
"D3D12 cube":"D3D12 立方体","Device":"设备","Done editing controls":"完成编辑控件","FLS Diagnostics":"FLS 诊断",
"Later":"稍后","Launch anyway":"仍然启动","Requirements":"要求","Runtime Diagnostics":"运行时诊断",
"Setup Guide":"设置指南","Setup Steps":"设置步骤","Steam sign-in":"Steam 登录","Steam Testing":"Steam 测试",
"Steam UI Experiment":"Steam 界面实验","Stray (UE4, -dx11)":"迷失（UE4，-dx11）",
"Thumper (standalone)":"Thumper（独立运行）","Try again":"重试","Use New Interface":"使用新界面",
"Valley of the Ancient (UE5)":"远古山谷（UE5）","Wait and sync":"等待并同步","Wine Virtual Desktop":"Wine 虚拟桌面",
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
    print(f"{path}: 替换 {hit} 处")

for p in ("app/Madeira/Library.swift", "app/Madeira/ContentView.swift"):
    run(p)
