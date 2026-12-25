# title2doi · 标题DOI批量检索

USTC Lib · Han · 查收查引辅助工具

输入文章标题（粘贴或上传 Word/Excel），AI 自动提取标题并批量查询 DOI。

## 使用

访问地址：<https://hantongxue9.github.io/title2doi/>　完整说明见 [guide.md](guide.md) 或页面「查看说明」。

AI 解析需在「高级设置」填入自己的 API Key，推荐使用校内免费平台 [llm.ustc.edu.cn](https://llm.ustc.edu.cn)。基础解析与 DOI 查询零配置可用。

内网 Flask 版为备选方案，当前未启用，见 [docs/DEPLOY-INTRA.md](docs/DEPLOY-INTRA.md)。

使用流程：

1. 粘贴标题或上传文件 →「解析标题」（或 Ctrl+Enter）
2. 确认标题列表（可编辑增删）→「批量查询 DOI」
3. 查看结果，复制高置信度 DOI 或下载 Excel

## 置信度

DOI 匹配按标题文本相似度分为两档：

| 等级 | 阈值 | 说明 |
|------|------|------|
| 高 | ≥ 90% | 标题完全一致或仅标点差异，可直接使用 |
| 低 | < 90% | 需人工核实。可点击 ↻ 单条重试或批量重试 |

导出 Excel 含「高置信度DOI结果」与「需人工核对」两个 sheet；「复制全部 DOI」只复制高置信度条目。支持「复制检索式前往 WoS 检索」（复制 `DO=(...)` 检索式并打开高级检索）、结果搜索、同一 DOI 重复匹配提醒；输入行中已含 DOI 时直接采用。解析结果中的中文标题会自动去除（Crossref 暂不支持中文文献，确认页会短暂提示）。中文匹配使用二元组算法，比英文更严格（封顶 50 分）。英文匹配忽略大小写及 a/an/the 停用词。

**DOI 修正规则**（命中时会在结果「来源」列标注）：
- 预印本（SSRN/arXiv/bioRxiv 等）自动跳过，优先正式发表版本
- 去除补充材料后缀（`.S001` 等）
- 德文版转国际版（`ange.xxx` → `anie.xxx`，Angewandte Chemie，年份 ≥1956）

## 部署

### GitHub Pages（公网演示）

push master 自动部署。**部署产物不含任何 API Key**——config.js 只写公共默认值（apiBase/model），不注入 Secrets。

- 基础解析 + DOI 查询：零配置可用
- AI 智能解析：用户在页面「高级设置」填自己的 key（存浏览器 localStorage，不公开）

> 公开静态站点无法安全承载默认 key（任何访问者可见），因此此处刻意不注入。

### 内网服务器（备选，当前未启用）

一台内网机器运行 Flask 服务（`server/` 目录），key 配在服务端 `server/.env`，浏览器经服务端代理调用 LLM，无需用户自备 key。

```bash
cd server
pip install -r requirements.txt
cp .env.example .env   # 填入 LLM_API_KEY 等三项
python run.py          # 或双击 start_server.bat
```

启动机制（开机自启、快捷方式位置、日志、常见操作）见 **[docs/DEPLOY-INTRA.md](docs/DEPLOY-INTRA.md)**；给老师的访问指引见 **[docs/TEACHER-GUIDE.md](docs/TEACHER-GUIDE.md)**。

### Key 配置优先级

```
前端高级设置（用户自填，存浏览器） > 后台默认（内网 .env，服务端持有） > 代码默认值
```

## 测试

```bash
# 单元测试（40 项，覆盖核心函数）
python tests/run.py

# 手动测试清单
cat tests/CHECKLIST.md
```

CI 会在每次 push 时自动运行单元测试。

## 技术栈

纯静态 SPA · Crossref API · DeepSeek LLM · SheetJS · Mammoth.js · marked.js · abacus（访问统计）

## 访问统计

页脚显示「本页今日访问量」与「累计访客」（abacus 计数；访客按浏览器本地标记去重，同一设备计一次）。

- 今日访问量：按北京日期分 key
- 累计访客：`visitors` key，首次访问该浏览器的用户 +1
- 累计访问量（不显示）：<https://abacus.jasoncameron.dev/get/ustc-lib-title2doi/total>
