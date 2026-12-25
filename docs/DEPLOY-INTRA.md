# title2doi 内网服务器部署说明

> ⚠️ **当前状态：未启用。** 对外推广走 GitHub Pages 版，本文件保留以备将来内网部署。
>
> 更新日期：2026-09-04
> 服务器：本机（DESKTOP-RMTMNVR）· 校园网 IP：222.195.79.170

## 原访问地址（已停用）

**http://DESKTOP-RMTMNVR:5000**

用机器名而非 IP —— 机器名在同网段可解析，IP 变化不影响访问。

## 启动机制（已配置开机自启）

| 组件 | 位置 | 作用 |
|------|------|------|
| 启动文件夹快捷方式 | `C:\Users\Admin\...\Startup\title2doi.lnk` | 登录时自动触发 |
| PowerShell 启动器 | `C:\title2doi_autostart\start.ps1` | 后台启动 python（UTF-8 BOM 处理中文路径） |
| Python 入口 | `G:\...\v1\title2doi\server\run.py` | Flask 服务 |
| LLM 配置 | `G:\...\v1\title2doi\server\.env` | API key（不入 git） |

**为什么放在 C:\title2doi_autostart**：项目路径含中文，schtasks/VBS 读取会乱码。start.ps1 放英文路径 + 带 BOM，PowerShell 才能正确解析其中的中文项目路径。

## 手动操作

```bat
:: 手动启动（前台，看到日志）
start_server.bat

:: 停服务
taskkill /F /IM python.exe
:: 或任务管理器结束 python.exe

:: 改 API key 后重启
:: 1) taskkill /F /IM python.exe
:: 2) 双击 Startup 里的 title2doi.lnk，或运行 start.ps1
```

## 服务器配置

- API：硅基流动（api.siliconflow.cn + deepseek-ai/DeepSeek-V3.2）
- 防火墙：Python 入站已放行 5000 端口
- Python 3.7（Anaconda），依赖见 `requirements.txt`
- LLM 调用链路：Flask 提供 `/config.js`（`serverProxy: true` 标记，不含 key）→ 前端智能解析走 `/api/parse-llm` 服务端代理 → key 只在 `.env`，不落浏览器

## 注意事项

1. **API key 曾公开在 GitHub Pages**，内网用的这个 key 应尽快在硅基流动后台更换，改 `server/.env` 后重启
2. 服务依赖**这台电脑保持开机 + 用户登录**（启动文件夹方案）。若需无人值守，改用 schtasks /RU SYSTEM（需管理员一次性注册）
3. 页面直接服务根目录 `index.html`，改前端无需动 server
4. 日志：`server/server.log`
