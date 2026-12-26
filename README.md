# 微信输入法实时候选词翻译、桌面实时字幕与划词朗读增强插件（WeType Live IME Translate）

单 DLL 免外挂进程插件：将 `ktmw32.dll` 放入微信输入法安装目录后，随微信输入法自动加载启用——**不仅在打字时实时翻译第 1~4 项候选词（支持 16 种语种，按 `Ctrl + 1~4` 一键上屏），还在微信输入法原生「设置」窗内无缝新增「候选词翻译配置」、「实时音频字幕配置」与「划词朗读配置」三项原生风格入口，支持双引擎零盲区桌面实时字幕，以及跨应用划词智能翻译朗读（Windows 讲述人离线音色 + 自定义快捷键 + 原文/译文双语同步逐词高亮进度浮窗）。**

---

## 目录

- [1. 功能介绍与目标](#1-功能介绍与目标)
- [2. 适用微信输入法版本与文件清单](#2-适用微信输入法版本与文件清单)
- [3. 安装方式与安装步骤](#3-安装方式与安装步骤)
- [4. 微信输入法重启方式](#4-微信输入法重启方式)
- [5. 职责边界与运行接口](#5-职责边界与运行接口)
- [6. 常见问题与失败模式排查（FAQ）](#6-常见问题与失败模式排查faq)
- [7. 本地验证方法](#7-本地验证方法)
- [8. 卸载与还原](#8-卸载与还原)
- [9. Issue 提问模板与后续功能规划](#9-issue-提问模板与后续功能规划)
- [10. 更新日志](#10-更新日志)

---

## 1. 功能介绍与目标

本插件让你在使用**微信输入法桌面版**正常打中文时，无需打开外部客户端、无需配置第三方翻译 API Key，即可直接获得“边打字、边翻译、快捷键直出英文”的完整体验：

1. **实时候选词捕获（第 1~4 项）**：
   实时读取微信输入法渲染进程 `wetype_renderer.exe` 中的当前页候选词与屏幕坐标，打字途中即时响应（如输入 `n` → `你` → `you`，继续输入 `i` → `你好` → `hello`），而非等汉字上屏后再翻译。
2. **直调微信输入法内置翻译引擎（16 种实测可用语种）**：
   在 `wetype_server.exe` 进程内直接调用同目录 `libwxhld.dll` 的内置翻译接口（`wxime_independent_cloud_general_search`），实测支持 **英语（默认）、日语、韩语、法语、德语、西班牙语、俄语、葡萄牙语、意大利语、越南语、泰语、阿拉伯语、印尼语、马来语、土耳其语、中文** 共 16 种目标语种，内置 `45ms` 防抖与进程内结果缓存，切换语种即时热生效。
3. **Dear ImGui 对齐悬浮译文栏（多语种系统字体自动合并）**：
   通过 D3D11 离屏渲染 + `UpdateLayeredWindow` 透明置顶悬浮窗（`WS_EX_NOACTIVATE | WS_EX_TRANSPARENT`，不抢任何输入焦点），将第 1~4 项译文严格对齐原候选栏对应列宽，靠近屏幕底部任务栏时自动翻转到候选栏上方。
4. **快捷键一键上屏译文**：
   支持 `Ctrl + 1`、`Ctrl + 2`、`Ctrl + 3`、`Ctrl + 4`（含小键盘 `Ctrl + Numpad 1~4`）。按下后自动拦截默认行为、发送 `ESC` 取消当前拼音预编辑状态，并直接把对应位置的译文输入到当前软件光标处，原中文不会上屏。
5. **微信输入法设置窗原生风格集成 + 实时系统音频桌面字幕**：
   - 在 `wetype_update.exe` 设置窗左侧栏精准叠加「候选词翻译配置」、「实时音频字幕配置」与「划词朗读配置」三项入口，零修改原程序文件。
   - 复用微信输入法内置云端语音引擎（运行期动态特征定位 `voice_engine`），结合 **非阻塞 WASAPI Loopback + 双引擎乒乓零盲区切换 + 500ms 前置缓冲**，避免句首/句间漏音。
   - **生词过滤滑动条（整句 / 基础 / 进阶 / 四级 / 六级）**：看英文视频时可只翻译超出当前词汇量的 1~3 个重点少见词，不刷屏冗余中文；内置中英口头语气词（啊/额/嗯~/en~/um/uh）自动过滤。
   - **桌面可自由配置字幕窗**：默认 25px 暖黄透明描边风格，支持任意拖动、上下边缘按比例自动吸附、窗口置顶、鼠标穿透锁、译文/原文独立配色与大小比例调节；未锁定时右键点击字幕框可直接呼出**微信输入法风格快捷配置浮窗**（与设置页选项 100% 统一）。
6. **跨应用划词智能朗读 + 双语同步逐词高亮进度浮窗**：
   - 支持在浏览器、Word、QQ/微信等任意应用划选文本，优先通过 UI Automation 无剪贴板干扰读取选区（兜底无痕 `Ctrl+C` 并自动备份/还原原剪贴板、不污染 `Win+V` 历史、避让命令行终端与密码框）。
   - **自定义全局快捷键**（默认 **`F10` 中文朗读 / `F9` 英文朗读**，支持在设置页自由录制任意功能键或组合键，朗读中再按一次立即停止）。
   - **智能语种识别与分段翻译**：选中英文或中英混排按中文热键自动调用微信内置翻译引擎译中并朗读；选中中文按英文热键自动译英并朗读；自动过滤已读对勾、Emoji、Markdown 符号与冗长 URL。
   - **Windows 讲述人（OneCore）离线多音色**：下拉框自动枚举本机讲述人中英文音色（如 `Huihui / Kangkang / Yaoyao / David / Mark / Zira`），支持一键试听、语速与音量滑块调节；朗读期间自动静默暂停实时字幕采集防止回声死循环。
   - **双语同步逐词高亮进度浮窗**：支持在**选区上方 / 选区下方 / 屏幕居中**展示翻译文本与实时朗读进度，译文与原文双语同步高亮推进（已读微信绿 + 当前词柔绿底块 + 邮箱/数字精准锚点对齐 + 底部进度条）。
7. **单 DLL 自动加载，零修改原文件**：
   `ktmw32.dll` 以标准系统 DLL 代理方式转发 `C:\Windows\System32\ktmw32.dll` 的全部 44 个原生导出函数，并静态链接运行库（无额外第三方 DLL 依赖）。放置到微信输入法目录即可随宿主进程自动启动，不覆盖、不修改微信输入法自身任何原文件。

```mermaid
flowchart LR
    U["用户键盘打字"] --> W["wetype_renderer.exe (候选框显示第 1~4 词)"]
    W --> R["ktmw32.dll 渲染端 (读取候选词与列坐标 + ImGui 悬浮栏)"]
    R -->|"本地命名管道 (InFuseWeTypeKtmSvc)"| S["ktmw32.dll 服务端 (wetype_server.exe 内)"]
    S -->|"进程内调用"| L["libwxhld.dll (wxime_independent_cloud_general_search)"]
    L -->|"返回英文译文"| R
    R -->|"按下 Ctrl+1..4 (清拼音后上屏英文)"| A["当前前景应用输入框"]
```

---

## 2. 适用微信输入法版本与文件清单

### 2.1 已实测验证版本

| 项目 | 实测基线 | 说明 |
|---|---|---|
| 微信输入法版本 | **WeType 3.0.4.27 / 3.0.4.16 / 3.0.3.11** (Windows x64) | 已完整端到端实测候选提取、16 语种云端翻译、设置窗叠加、系统音频单句识别字幕与 `Ctrl+1~4` 上屏 |
| 操作系统 | Windows 10 / Windows 11 (x64) | 需 x64 桌面版微信输入法 |
| 宿主核心进程 | `wetype_renderer.exe`、`wetype_server.exe`、`wetype_update.exe` | 静态依赖 `ktmw32.dll`，随启动自动加载本插件 |
| 版本兼容性说明 | 支持多版本预设 + 启动时自动特征码定位 `NativeCandidateWindow::Impl` 偏移 | 微信输入法小版本升级时自动适配；若大版本结构重构导致失效，请使用「版本适配申请」Issue 模板反馈新版本号 |

### 2.2 仓库文件清单与校验值

| 文件名 | 作用 | 备注 |
|---|---|---|
| `ktmw32.dll` | 单 DLL 核心插件（x64） | 大小 `3,267,072` 字节；SHA256: `5ED6BEB72F62DD4EBE5E7FD31E53EA9AB41E374BEF42ED1D5A69C87A0C62958E` |
| `安装到微信输入法.bat` | 一键安装脚本 | 自动提权 + 定位版本目录 + 结束占用进程 + 复制 `ktmw32.dll` |
| `重启微信输入法.bat` | 一键重启脚本 | 清理旧渲染/服务/更新进程，切出打字即可重新加载插件 |
| `从微信输入法卸载.bat` | 一键卸载脚本 | 自动结束占用进程并删除各版本目录内的 `ktmw32.dll` |
| `使用说明.txt` | 离线纯文本快速说明 | 方便直接随压缩包发给非技术用户查看 |

---

## 3. 安装方式与安装步骤

### 方式一：一键脚本安装（推荐）

1. 前往本仓库 **[Releases 页面](https://github.com/AmaniBey/WeType-Llive-Ime-Translate/releases)** 下载最新版发布压缩包（如 **`WeType-Live-IME-Translate-v1.2.0-win-x64.zip`**），或点击仓库主页右上角绿色 **`Code` -> `Download ZIP`**，并**完整解压**到一个普通文件夹中（勿直接在压缩包预览窗口内双击运行）。
2. 双击运行 **`安装到微信输入法.bat`**。
3. 当 Windows 弹出 UAC 用户账户控制提示时，点击 **「是」** 授予管理员权限（因为目标目录位于 `C:\Program Files\Tencent\WeType\`，需要写入权限且需结束后台驻留进程）。
4. 脚本会自动查找包含 `wetype_renderer.exe` 的版本目录、关闭占用进程并将 `ktmw32.dll` 复制到位，看到 `[成功] 插件已安装！` 后按任意键关闭窗口。
5. 点击任意可打字区域（记事本、微信聊天框、浏览器地址栏），按 `Shift` 或 `Ctrl + Space` 切换到微信输入法中文状态并敲一个拼音字母，系统即自动拉起新版进程并加载插件。

### 方式二：手动复制安装

如果微信输入法安装在自定义路径（或便携环境），可手动完成以下 4 步：

1. 找到微信输入法版本号子目录（默认在 **`C:\Program Files\Tencent\WeType\<版本号>\`**，如 `3.0.4.16` 或 `C:\Program Files (x86)\Tencent\WeType\<版本号>\`）。
   > **重要确认**：正确目录内必须能同时看到 `wetype_renderer.exe`、`wetype_server.exe`、`libwxhld.dll`。**切勿放到同级的 `WetypeCore_<版本号>` 文件夹中**（该目录下放置不会生效）。
2. 以管理员身份运行命令提示符，结束当前正在占用旧句柄的微信输入法进程：
   ```bat
   taskkill /f /im wetype_renderer.exe
   taskkill /f /im wetype_server.exe
   taskkill /f /im wetype_update.exe
   ```
3. 将本仓库中的 `ktmw32.dll` 复制到上述目录中：
   ```text
   C:\Program Files\Tencent\WeType\3.0.4.16\ktmw32.dll
   ```
4. 重新激活微信输入法并输入中文，即可看到译文悬浮栏。

---

## 4. 微信输入法重启方式

Windows 动态链接库仅在进程启动阶段加载，因此在**首次安装、替换更新新版 `ktmw32.dll`、修改环境变量配置，或卸载移除插件**之后，必须让微信输入法进程重新启动。

注意：`wetype_service.exe`（Windows 服务 `WeType Management Service`）本身**不加载** `ktmw32.dll`，真正加载它的是 `wetype_renderer.exe`、`wetype_server.exe` 和 `wetype_update.exe`。任选以下一种方式即可完成重启：

- **方式 A（最简单，推荐）**：
  1. 双击仓库自带的 **`重启微信输入法.bat`**（自动提权结束旧进程；支持 `--nopause` 参数非交互调用）。
  2. 点击任意文本输入框，按 `Ctrl + Space` 或 `Shift` 切出微信输入法打一个字母，`WeType Management Service` 与 Windows TSF 会立即拉起全新的 `wetype_server.exe` 和 `wetype_renderer.exe`。
- **方式 B（命令行手动重启）**：以管理员身份打开 CMD / PowerShell 执行：
  ```cmd
  taskkill /f /im wetype_renderer.exe
  taskkill /f /im wetype_server.exe
  taskkill /f /im wetype_update.exe
  ```
  之后点击任意输入框敲击拼音即可自动恢复运行并完成加载。
- **方式 C（任务管理器重启）**：
  按 `Ctrl + Shift + Esc` 打开任务管理器 → 切换到 **「详细信息」** 选项卡 → 分别右键结束 `wetype_renderer.exe`、`wetype_server.exe`、`wetype_update.exe` → 切换回输入框打字。
- **方式 D（兜底方式）**：注销当前 Windows 账号或重启电脑。

---

## 5. 职责边界与运行接口

### 5.1 职责边界

- **Windows 原生事务接口**：由本模块在首次调用或工作线程初始化时，懒加载 `C:\Windows\System32\ktmw32.dll` 并通过 44 路零状态汇编跳板无损转发承担；`wetype_update.exe` 等非翻译/渲染宿主仅执行纯转发，不启动额外插件线程。
- **内置翻译接口调度**：由注入 `wetype_server.exe` 内的服务端角色承担，序列化提交 `libwxhld.dll!wxime_independent_cloud_general_search`（最多 32 路并发回调槽位，超时 3000ms，失败自动重试 1 次），不直接访问外部未授权第三方翻译接口。
- **候选采集、绘制与热键拦截**：由注入 `wetype_renderer.exe` 内的渲染端角色承担，负责读取候选窗状态、`45ms` 防抖调度、ImGui 渲染悬浮窗与 `WH_KEYBOARD_LL` 热键替换，不改写微信输入法原生窗口逻辑与磁盘文件。

### 5.2 快捷键与可选环境变量接口

| 配置项 / 接口 | 可选值 / 格式 | 默认行为与说明 |
|---|---|---|
| 上屏快捷键 | `Ctrl + 1` ~ `Ctrl + 4`（含小键盘 `Numpad 1~4`） | 仅在候选栏可见且对应槽位英文译文非空时拦截；若 `Alt`/`Win` 同时按下或译文未就绪，则自动放行给原软件 |
| `INFUSE_WETYPE_POSITION` | `auto` / `above` / `below` | 控制悬浮栏位置。默认 `auto`（优先候选框正下方，接近屏幕工作区底边时自动翻至上方） |
| `INFUSE_WETYPE_LOG` | 绝对路径，如 `C:\temp\wetype_plugin.log` | 设置后记录服务端与渲染端关键状态日志及 `Ctrl+1..4` 提交记录，便于提 Issue 附带排查 |
| `INFUSE_WETYPE_STATE_JSON` | 绝对路径，如 `C:\temp\state.json` | 每次候选/译文变更时原子写入当前对齐矩形与译文 JSON 快照 |
| 跨进程命名管道 | `\\.\pipe\InFuseWeTypeKtmSvc` | 24 字节包头（`magic = 0x52545457`）+ UTF-8 词条；带当前用户 SID DACL 与 `S:(ML;;NW;;;LW)` 以兼容 `uiAccess="true"` 进程 |
| 只读状态共享内存 | `Local\InFuseWeTypeOverlayState` | 固定 `8192` 字节 UTF-8 JSON 视图，可供外部监控/验收脚本只读采集状态 |

---

## 6. 常见问题与失败模式排查（FAQ）

| 现象 / 失败模式 | 常见原因 | 定位与解决方法 |
|---|---|---|
| 安装或删除 `ktmw32.dll` 提示「拒绝访问」或「文件正在被另一程序使用」 | 1. 未使用管理员权限写 `Program Files`<br>2. 只关了 `renderer`/`server`，漏关同样加载了 `ktmw32.dll` 的 `wetype_update.exe` | 右键 **「以管理员身份运行」** `安装到微信输入法.bat`；若手动替换，务必先同时结束 `wetype_renderer.exe`、`wetype_server.exe` 和 `wetype_update.exe` |
| 打字出现了中文候选框，但完全不显示英文悬浮栏 | 1. `ktmw32.dll` 放错目录（例如放进了 `WetypeCore_<版本号>`）<br>2. 放置后未重启输入法进程<br>3. 微信输入法大版本升级重构了候选窗内部结构且特征码扫描未命中 | 用第 7 节命令确认进程是否已加载 `ktmw32.dll`；可设置 `INFUSE_WETYPE_LOG=C:\temp\wt.log` 检查 `[PluginRenderer] Layout:` 输出的解析掩码与偏移，若特征码未命中请提交「新版本适配申请」Issue |
| 悬浮栏出现了，但始终显示 `...` 或 `-` | 1. 当前第 1~4 项为纯英文/数字/符号（插件仅翻译含 CJK 汉字候选词）<br>2. `wetype_server.exe` 尚未完成管道监听或当前网络无法连通微信在线翻译 | 按第 4 节执行一次重启；设置 `INFUSE_WETYPE_LOG=C:\temp\wt.log` 后重启输入法，检查日志是否出现 `[PluginServer] Ready` 或 `Failed to resolve` |
| 悬浮栏遮挡屏幕下方内容，或高分屏下位置偏差 | 任务栏占用工作区边界计算差异或特殊多显示器 DPI 缩放 | 默认随 `MONITORINFO.rcWork` 自动翻转；如需固定上方/下方显示，添加用户环境变量 `INFUSE_WETYPE_POSITION=above`（或 `below`）并重启输入法 |
| 按 `Ctrl + 1~4` 变成了浏览器切标签页，未上屏英文 | 当该槽位还处于 `...` 加载中或暂无译文时，插件会主动放行 `Ctrl+1~4` 不拦截 | 待译文展示出来后再按 `Ctrl + 1~4`；若某特定应用截获底层热键（如部分管理员权限全屏程序/游戏），可确认当前是否以同级别或更高权限运行 |
| 杀毒软件 / Windows Defender 误报拦截 | 插件包含系统 DLL 导出转发、`WH_KEYBOARD_LL` 键盘钩子与宿主进程内状态读取逻辑，易触发启发式告警 | 运行第 7 节 `Get-FileHash` 命令核对本机 `ktmw32.dll` SHA256 是否与发布页完全一致，核对无误后再自行决定是否放行 |
| 如何彻底恢复原版微信输入法？ | 不需要重装微信输入法，删除 `ktmw32.dll` 即可完全移除插件全部逻辑 | 双击 **`从微信输入法卸载.bat`**，或结束 3 个进程后直接删除 `C:\Program Files\Tencent\WeType\<版本号>\ktmw32.dll` |

---

## 7. 本地验证方法

安装并打出至少一个中文字符触发进程拉起后，可执行以下命令验证插件工作状态：

### 验证 1：核对 `ktmw32.dll` 哈希一致性

```powershell
Get-FileHash "C:\Program Files\Tencent\WeType\3.0.4.27\ktmw32.dll" -Algorithm SHA256
```

期望输出中的 `Hash` 应与仓库版本一致：

```text
5ED6BEB72F62DD4EBE5E7FD31E53EA9AB41E374BEF42ED1D5A69C87A0C62958E
```

### 验证 2：确认微信输入法进程已自动加载插件

```powershell
Get-Process wetype_renderer,wetype_server,wetype_update -ErrorAction SilentlyContinue |
  ForEach-Object {
    $mods = ($_.Modules | Where-Object { $_.ModuleName -ieq 'ktmw32.dll' }).FileName -join '; '
    "{0} ({1}): {2}" -f $_.Name, $_.Id, $mods
  }
```

期望输出（`wetype_renderer` 与 `wetype_server` 均同时加载安装目录下的 `ktmw32.dll` 与系统 `System32\ktmw32.dll`）：

```text
wetype_renderer (<PID>): C:\Program Files\Tencent\WeType\3.0.4.16\ktmw32.dll; C:\Windows\system32\ktmw32.dll
wetype_server (<PID>): C:\Program Files\Tencent\WeType\3.0.4.16\ktmw32.dll; C:\Windows\system32\ktmw32.dll
wetype_update (<PID>): C:\Program Files\Tencent\WeType\3.0.4.16\ktmw32.dll
```

### 验证 3：读取当前悬浮栏实时共享状态（正在打字显示候选框时运行）

```powershell
python -c "import ctypes, ctypes.wintypes as w; k=ctypes.windll.kernel32; k.OpenFileMappingW.restype=w.HANDLE; k.MapViewOfFile.restype=ctypes.c_void_p; h=k.OpenFileMappingW(4,False,'Local\\InFuseWeTypeOverlayState'); p=k.MapViewOfFile(h,4,0,0,8192); print(ctypes.string_at(p).decode('utf-8'))"
```

期望输出（包含当前候选栏与悬浮栏坐标及 `text`/`trans` 对照列表）：

```json
{"seq":12,"visible":true,"cand_rect":[...],"overlay_visible":true,"overlay_rect":[...],"placed_above":false,"items":[{"text":"你好","trans":"hello",...}]}
```

---

## 8. 卸载与还原

1. **推荐方式**：双击仓库中的 **`从微信输入法卸载.bat`**，授予管理员权限后等待自动清理完成。
2. **手动卸载**：结束 `wetype_renderer.exe`、`wetype_server.exe`、`wetype_update.exe` 后，删除 `C:\Program Files\Tencent\WeType\<版本号>\ktmw32.dll` 即可恢复原状。

---

## 9. Issue 提问模板与后续功能规划

为了减少无效沟通、快速定位版本变更并沉淀高质量新功能需求，本仓库已配置结构化 Issue 表单模板（禁用无内容空白 Issue）：

| 场景 | 请选择的 GitHub Issue 模板 | 核心必填信息 |
|---|---|---|
| 插件不生效、闪退、对齐异常或键位冲突 | **1. Bug / 异常排查反馈** | 微信输入法版本号、Windows 版本、`ktmw32.dll` 路径、现象、`INFUSE_WETYPE_LOG` 日志 |
| 微信输入法自动更新至新版后失效 | **2. 微信输入法新版本适配申请** | 新版版本号（如 `3.0.x.x`）、目录结构、新版下具体现象 |
| 希望增加新语言、自定义热键或界面皮肤 | **3. 新功能建议 / 体验增强** | 所属模块方向、使用场景痛点、期望交互细节 |

### 后续演进方向（欢迎在功能建议模板中补充具体细节）

- [x] 已实现：基于特征码扫描自动定位新版本 `wetype_renderer.exe` 候选结构偏移（兼容 `3.0.3.11` 与 `3.0.4.16` 及常规小版本更新）。
- 支持配置文件切换目标翻译语种（如 中→日、中→韩、自动双语）与自定义上屏热键组合。
- 支持浅色/深色主题跟随系统或微信输入法皮肤风格自动切换，以及第 1~9 候选项扩展或中英混排上屏模式。

---

## 10. 更新日志

详细版本变更记录请查阅 [CHANGELOG.md](CHANGELOG.md)：

- **`v1.2.0`**：新增微信输入法设置第 3 标签「划词朗读配置」、自定义全局快捷键录制（默认 `F10` 中文 / `F9` 英文）、Windows 讲述人离线多音色下拉选择与试听、跨应用无痕划词智能翻译朗读、原文/译文双语同步逐词高亮进度浮窗（支持选区上方/下方/屏幕居中），并彻底修复配置页偶发缺字乱码及勾选开关卡顿问题。
- **`v1.1.0`**：新增微信输入法设置窗原生风格配置入口（候选词 16 语种自由切换 + 系统音频实时字幕）、双引擎乒乓零盲区 WASAPI 采集、英翻中生词精翻滑动条（整句/基础/进阶/四级/六级）、口头语气词过滤、微信风格桌面字幕右键快捷浮窗，以及 WeType `3.0.4.27` 完整适配与性能优化。
- **`v1.0.1`**：新增微信输入法 `3.0.4.16` 适配与运行期特征码动态偏移解析（同步兼容 `3.0.3.11`），优化一键安装脚本的版本目录探测逻辑。
- **`v1.0.0`**：首次发布单 DLL 自动加载插件（基于 WeType `3.0.3.11`）。
