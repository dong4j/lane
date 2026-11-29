# LESSONS

> Lane 可复用的开发规则。最近核对日期为 2026-11-29。

## 维护规则

每条记录保留稳定编号，并填写 **Rule / Reason / Evidence / Seen / Status**。`Evidence` 指向 Lane 的代码、提交或验收文档；`Seen` 记录问题或决定出现的日期。`active` 表示规则已采用，真机验收结果另行记录。规则被替代时，保留旧编号并注明后继条目。

## 折叠行与菜单

### L-UI-001 点击整行即可展开或收起

- Rule: 标题、摘要、中间空白和右侧箭头共用一个折叠按钮。点击任一处只切换一次。行内的复制、连接和断开按钮独立响应，并保持当前展开状态。
- Reason: 只让箭头响应会让用户反复瞄准小图标；把整行手势盖在操作按钮上，复制地址时又会意外收起列表。
- Evidence: `2db105c`；`Sources/Lane/Views/LaneDisclosureRow.swift`；`Sources/Lane/Views/LaneMenuBar.swift`
- Seen: 2026-11-28, 2026-11-29
- Status: active

### L-UI-002 折叠行的留白放在高亮区域内

- Rule: 在按钮标签内部给左侧标题和右侧箭头留出水平内边距。通用折叠行默认两侧各 8 pt，留白属于点击区域。指针停留时持续显示底色，Tab 聚焦时保持焦点可见，内容位置保持稳定。
- Reason: 「高级选项」和「诊断与日志」共用同一行组件。默认内边距为零时，标题和箭头贴住高亮底色的圆角；给按钮加外边距只会把整块高亮移开。
- Evidence: `Sources/Lane/Views/LaneDisclosureRow.swift`；`Sources/Lane/Views/TunnelEditor.swift`；`Sources/Lane/Views/TunnelDetail.swift`
- Seen: 2026-11-29
- Status: active

### L-UI-003 菜单面板从状态栏图标打开验收

- Rule: Lane 常驻菜单栏，连接和复制地址在面板完成，配置和排障进入主窗口。实测空列表、多规则展开、长列表滚动和再次打开。检查原生圆角、不透明背景、固定页脚、滚动条与按钮的间距，以及打开时的短淡入。
- Reason: 内容预览无法复现系统窗口四周的透明缝，也容易漏掉展开后页脚被裁切、滚动条遮挡「断开」的问题。
- Evidence: `555dbad`；`f8fe3d5`；`0cedae8`；`docs/09-release-verification.md`
- Seen: 2026-11-28, 2026-11-29
- Status: active

## 状态与信息展示

### L-UI-004 连接圆点和状态文字使用同一运行状态

- Rule: 侧栏和菜单的已连接隧道、已核实本机监听使用绿色，断开使用中性色，失败或远端未核实使用警示色并显示各自的文字。按实际尺寸检查浅色、深色和选中行。
- Reason: 浅色选中背景上的小绿点难以辨认。外部 SSH 进程存在，也不足以证明它声明的远端端口正在监听。
- Evidence: `0cedae8`；`Sources/Lane/Views/MainWindow.swift`；`Sources/Lane/Views/LaneMenuBar.swift`
- Seen: 2026-11-29
- Status: active

### L-UI-005 转发方向同时用动效和文字表达

- Rule: 详情和新增隧道预览复用同一套路径图。用流动动画表示 `-L`、`-R`、`-D` 的发起方向，省去轨道上的静态箭头。开启「减少动态效果」时保留方向说明；外部远端入口继续标注核实状态。
- Reason: 只在编辑器播放动画，用户回到详情页仍分不清方向。把路径示意与监听状态分别标明，也能避免把动画误读成实时流量。
- Evidence: `49df9d4`；`Sources/Lane/Views/RouteDiagram.swift`
- Seen: 2026-11-28
- Status: active

### L-UI-006 紧凑布局要在中英文最窄窗口检查

- Rule: 设置按钮按同组统一尺寸，侧栏品牌与开关同排，编辑器的四个复选项同排。侧栏导入入口用 `Import…`；导入预览先列可选隧道与规则，提示单列，底部保留选择数量和操作。
- Reason: 中文能放下的按钮在英文下可能换行。警告堆在待选隧道之前，会让用户先读一屏提示才看到导入对象。
- Evidence: `555dbad`；`4b56830`；`2244096`；`bdb502a`
- Seen: 2026-11-28
- Status: active

## Agent 接入

### L-MCP-001 一个总开关完成接入，每次使用可追溯

- Rule: 总开关默认关闭。开启后可复制 Codex、Claude Code 命令或通用 stdio JSON，后台处理身份。活动页提供当前使用、历史和人工结束。引用外部监听时，释放只结束该次引用。
- Reason: 手动命名、选择客户端、重复授权和逐次审批给同一操作增加了多个入口。用独立的使用记录可以追溯谁用了什么隧道，也能在多个 Agent 共用监听时分别释放。
- Evidence: `49771c6`；`b35bad1`；`5b21454`；`217b229`；`docs/06-agent-mcp.md`
- Seen: 2026-11-28
- Status: active

### L-MCP-002 工具契约变化要走完整的使用流程

- Rule: 修改 MCP 时从通用配置启动助手，依次验证 `lane_list`、`lane_request`、`lane_status`、`lane_release`，并同步说明输入或行为变化。审计保留管理事件，排除凭据和业务流量。
- Reason: 工具能列出只证明握手成功。还要确认返回了正确的可用地址，释放后外部或手动保持的连接仍然可用。
- Evidence: `7d61216`；`docs/06-agent-mcp.md`；`docs/09-release-verification.md`
- Seen: 2026-11-28
- Status: active

## 文档与交付

### L-DOC-001 双语 README 共用截图排版规则

- Rule: 英文 README 为默认入口，中文同步。主窗口和菜单截图居中，主窗口按主题切图，菜单截图保留自然宽度。用演示数据截图，删除旧图前查仓库引用。
- Reason: 只改一份 README，另一种语言就可能继续显示旧图或固定宽度。深色图片还可能通过 `srcset` 被引用。
- Evidence: `0c16970`；`ef534db`；`README.md`；`README.zh-CN.md`
- Seen: 2026-11-29
- Status: active

### L-DOC-002 项目改名要核对用户入口和许可归属

- Rule: 一并检查本地目录、应用名、包标识、启动命令和文档示例。历史来源与许可文件按实际复用的代码和素材保留署名。
- Reason: 遗留的旧名称会让用户复制错误的启动路径；全局替换又可能改掉应当保留的上游名称。
- Evidence: `9e2c216`；`CONTRIBUTING.md`；`docs/Porthole-MIT.txt`；`docs/design/Lucide-LICENSE.txt`
- Seen: 2026-11-28
- Status: active

### L-VERIFY-001 分开记录构建、界面验收与公开发布

- Rule: 先确认方案和验收范围，再改代码。报告实际执行的构建、测试和人工检查。维护者要求自行验收时，将真机交互列为待验。正式发布核对标签、包内版本、Developer ID 签名、公证和公开下载包的 SHA-256。
- Reason: `make build` 后仍可能运行旧进程；预览图也无法证明真实菜单的点击与焦点行为。用户下载到的归档还需单独校验。
- Evidence: `Makefile`；`AGENTS.md`；`docs/09-release-verification.md`
- Seen: 2026-11-28, 2026-11-29
- Status: active
