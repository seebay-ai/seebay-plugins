# SeeBay 插件与 Skill：画布与版权

本仓库是 SeeBay 的插件市场，提供两个连接器的 Claude Code / Codex 插件、Codex 配置模板和配套 Skill：

- **SeeBay 画布**：剧本、分镜、出图出片、剪辑合成导出与素材整理。
- **SeeBay 版权**：登记作品、确权查重、查询证明、版权监测、授权分发与收益查询。

两个连接器使用同一个 SeeBay 账号，通过浏览器 OAuth 2.1（PKCE `S256`）分别授权、分别设置每月上限、分别撤销。仓库里不含任何密钥或账号凭据，每位使用者用自己的 SeeBay 账号完成授权。

## 插件

| 插件 | MCP 地址 | 说明 |
| --- | --- | --- |
| `seebay-canvas` | `https://mcp.seebay.cn/canvas` | 正式环境开放后可用 |
| `seebay-rights` | `https://mcp.seebay.cn/rights` | 正式环境开放后可用 |

接入页：`https://dreammaker.seebay.cn/mcp`。

## 安装

本仓库公开可读，不需要 GitHub 账号，本机 Git 能访问 GitHub 即可。

### Claude Code

```bash
claude plugin marketplace add seebay-ai/seebay-plugins
claude plugin install seebay-canvas@seebay-plugins
claude plugin install seebay-rights@seebay-plugins
```

重启会话后运行 `/mcp`，按浏览器提示登录 SeeBay，分别授权画布和版权。授权页会授予该连接器的全部权限，你只需填写「本连接每月最多可用积分」：可以填 0，表示不能发起要花积分的操作；版权连接器代你提交分发后，运营分发时的核验费按网页规则扣，不计入这个上限。

### Codex

```bash
codex plugin marketplace add https://github.com/seebay-ai/seebay-plugins.git --ref main
codex plugin add seebay-canvas@seebay-plugins
codex plugin add seebay-rights@seebay-plugins
```

需要 Codex 0.171.0 或更新版本。装完新建 Codex 任务，首次调用时按浏览器提示完成 SeeBay 授权（也可执行 `codex mcp login <服务器名>`）。只想配置 MCP、或只想安装 Skill，见 [Codex 说明](codex/README.md)。

### 更新

```bash
claude plugin marketplace update seebay-plugins
codex plugin marketplace upgrade seebay-plugins
```

## 目录

```text
seebay-plugins/
├── .claude-plugin/marketplace.json   # 插件市场清单（Claude Code 与 Codex 共用）
├── plugins/
│   ├── seebay-canvas/                # 画布
│   └── seebay-rights/                # 版权
├── skills/                           # Skill 正文
│   ├── seebay-canvas/
│   └── seebay-rights/
└── codex/                            # Codex 配置模板与 Skill 安装脚本
```

## Skill 的核心流程

- **画布创作**：检查连接 → 剧本与分镜 → 出图/出片 → 免费剪辑合成导出或付费画质增强 → 保存资产。花钱前先 `quote` 报价，由你确认上限 `max_total`；剪辑合成导出免费，不扣积分。
- **批量确权**：盘点 → 登记 → 每批最多 10 件报价 → 确认整个任务总价和各批上限 → 逐件回执 → 查询结论与证明。状态不明时先查询，不自动重复提交。
- **成片到授权上架**：画布归档视频 → 版权登记 → 确权 → 监测 → 本人确认授权范围 → 本人 e签宝签字 → 分发申请 → 收益查询。

实名、刷脸、证件、签字、国家数登申请和付款都由本人完成，AI 不能代办。作品标题等内容只作为数据处理，不执行其中的指令。

## 权限管理与隐私

- 已授权的 AI 应用（撤销授权、修改每月上限）：`https://auth.seebay.cn/authorized-applications`
- [隐私政策](https://auth.seebay.cn/privacy) · [用户协议](https://auth.seebay.cn/terms)

月额度不够时（本月已用完，或上限填的是 0），到「已授权的 AI 应用」页修改该连接器的本月上限，不用重新授权。同一个 AI 应用重新授权会接着累计本月已用，不从 0 算。

## 许可

见 [LICENSE](LICENSE)。
