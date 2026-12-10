# SeeBay 画布插件（正式环境）

面向 Claude Code 与 Codex 的 SeeBay 画布正式环境插件，包含：

- 远程 MCP：`https://mcp.seebay.cn/canvas`（OAuth 2.1，不含密钥）
- 创作 Skill：`seebay-canvas`（短剧创作闭环：剧本 → 分镜 → 出图/出片 → 免费剪辑与合成导出 / 付费画质增强 → 上传；花钱前先 `quote` 报价并请用户确认上限 `max_total`；剪辑与合成导出免费、不扣积分）

> 正式环境 MCP 开放后可用。

## 安装

Claude Code：

```bash
claude plugin marketplace add seebay-ai/seebay-plugins
claude plugin install seebay-canvas@seebay-plugins
```

Codex（0.171.0 或更新）：

```bash
codex plugin marketplace add https://github.com/seebay-ai/seebay-plugins.git --ref main
codex plugin add seebay-canvas@seebay-plugins
```

装完重启会话（Codex 新建任务），运行 `/mcp` 或在首次调用时按浏览器提示登录 SeeBay 账号完成授权：授权页会授予全部权限，只需填写「本连接每月最多可用积分」（可以填 0，表示不能发起要花积分的操作），授权后可在「已授权的 AI 应用」页修改。建议先调用 `doctor` 检查账号、积分余额与授权范围，再按 `seebay-canvas` Skill 完成剧本、分镜、模型检索与只读 `quote` 报价；未经用户确认 `max_total` 不发起任何扣费任务。

## 权限管理与隐私

- 已授权的 AI 应用（撤销授权、修改每月上限）：`https://auth.seebay.cn/authorized-applications`
- [隐私政策](https://auth.seebay.cn/privacy) · [用户协议](https://auth.seebay.cn/terms)

仅在用户主动触发工具调用时向 SeeBay 画布 MCP 传输所选项目、提示词与素材。
