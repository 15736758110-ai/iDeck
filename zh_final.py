import re, glob

D = {
"Add an entry":"添加一项","Add to madeira.cfg":"添加到 madeira.cfg","All settings":"全部设置",
"arm64 DX11 cube":"arm64 DX11 立方体","Back up saves":"备份存档","Cancel":"取消","CAP":"大写",
"Connecting Steam controls…":"正在连接 Steam 控件…","Controller layout":"手柄布局",
"Create new layout":"新建布局","Default":"默认","Delete":"删除","Dismiss":"关闭","Done":"完成",
"ECO":"节能","Enable JIT":"启用 JIT","Exit game":"退出游戏",
"For anything not listed, such as env.FEX_TSOENABLED = 1.":"未列出的项，例如 env.FEX_TSOENABLED = 1。",
"FPS:":"帧率：","gamecontroller":"手柄","iDeck options — drag to move":"iDeck 选项 — 拖动可移动",
"Import pairing file":"导入配对文件","JIT pool":"JIT 池","JIT setup":"JIT 设置","keyboard":"键盘",
"Method":"方式","Mouse detected. iPhone needs AssistiveTouch: ":"检测到鼠标。iPhone 需要开启辅助触控：",
"Mouse sensitivity":"鼠标灵敏度","Off":"关","Other entries in madeira.cfg":"madeira.cfg 中的其他项",
"plus":"加","Present:":"当前：","Remove":"移除","Remove Wine Mono":"移除 Wine Mono","Replace":"替换",
"Reset":"重置","Restart Madeira (close it from the app switcher) for changes to apply.":"需要重启 Madeira（从后台关掉再打开）才会生效。",
"Restore":"还原","Restore saves from a backup…":"从备份还原存档…","Right stick controls mouse":"右摇杆控制鼠标",
"Saves":"存档","set":"设置","Swap tier":"交换层级",
"The controls on screen are not saved in a layout.":"屏幕上的控件没有保存进布局。","Video memory":"显存",
"x64 call cost":"x64 调用开销","x64 clock test":"x64 时钟测试","x64 DX11 cube":"x64 DX11 立方体",
}
CALLS = ("Text","Section","Label","Button","Toggle","Picker","navigationTitle","accessibilityLabel","accessibilityValue")
pat_all = re.compile(r'\b(' + "|".join(CALLS) + r')\("')

total = 0
for path in glob.glob("app/Madeira/*.swift"):
    s = open(path, encoding="utf-8").read(); hit = 0
    for en, zh in sorted(D.items(), key=lambda kv: -len(kv[0])):
        pat = re.compile(r'\b(' + "|".join(CALLS) + r')\("' + re.escape(en) + r'"')
        s, n = pat.subn(lambda m, zh=zh: m.group(1) + '("' + zh + '"', s)
        hit += n
    if hit:
        open(path, "w", encoding="utf-8").write(s)
        print(path, hit); total += hit
print("合计", total)
