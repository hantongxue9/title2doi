# title2doi · 标题DOI批量检索

USTC Lib · Han · 查收查引辅助工具

纯静态 SPA，主部署 GitHub Pages（无 key，用户自填）+ 内网 Flask（备选，key 在服务端）。输入文章标题（粘贴或上传文件）→ AI 提取标题 → Crossref 查 DOI → 复制导出。

## 项目结构

```
├── index.html             # 完整 SPA（唯一前端，两种部署共用）
├── guide.md / guide.html  # 使用说明（md 为唯一来源，guide.html 用 marked.js 渲染）
├── config.example.js      # Pages 版 config.js 模板（无 key）
├── .github/workflows/     # pages.yml 自动部署 + test.yml 自动测试
├── tests/                 # run.py 单元测试 + CHECKLIST.md 手动清单
├── docs/case-notes/       # 工作案例笔记（论文/参赛素材）
├── docs/DEPLOY-INTRA.md   # 内网服务器部署与运维说明
├── docs/TEACHER-GUIDE.md  # 给老师的访问指引
└── server/                # Python Flask（内网部署，key 在 server/.env）
```

## 核心功能

- **智能解析**：换行切分 → 短行合并 → 编号批量送 LLM → 按编号解析
- **智能检测**：≥70% 行为干净标题时跳过 LLM，零 token
- **基础解析**：正则 + Word/Excel（SheetJS + Mammoth.js）
- **DOI 查询**：Crossref API（25s 超时），失败/无结果时 OpenAlex 兜底；最多 3 条并发；会话级缓存；词级匹配 + LCS 词序约束
- **DOI 修正规则**（命中时来源列标注）：预印本跳过、去 `.S001` 后缀、`ange→anie` 德文版转国际版（年份≥1956）
- **置信度**：完全一致 100，仅标点差异 98，去停用词 97，其他 ≤70（中文二元组 ≤50）
- **访问统计**：abacus 计数；页脚「本页今日访问量」（PV）+「累计访客」（浏览器本地标记去重 UV）
- **结果处理**：复制检索式前往 WoS 检索（复制检索式并打开高级检索）、需人工核对 sheet、结果搜索、重复 DOI 提醒；输入含 DOI 直接采用（`extractDoi`）
- **中文过滤**：解析后中文标题自动去除（含 DOI 的保留），确认页提示

## 关键函数（index.html）

| 函数 | 用途 |
|------|------|
| `doParse()` | 解析入口，路由：文件提取→文本检测→LLM/正则 |
| `llmParse()` | 调 LLM API，groupEntries→buildNumberedPrompt→parseNumberedResponse |
| `lookupDOI()` | Crossref 查询，自动重试 1 次 |
| `matchScore()` | 中英文分治：中文二元组 Jaccard，英文词级 F1+LCS |
| `renderResults()` | 渲染统计卡片 + 表格 + DOI 输出 |
| `retrySingleQuery()` | 单条重试，≥90 自动入高置信度 |
| `batchRetry()` | 批量重试，逐行转圈动画 |

## 配置

Key 优先级：前端高级设置（用户自填） > 后台默认（内网 `server/.env`） > 代码默认值

- **内网版**：`server/.env` 配 key，Flask 的 `/config.js` 返回 `serverProxy: true`，前端智能解析走 `/api/parse-llm` 服务端代理
- **Pages 版**：config.js 无 key（workflow 不注入任何 secret），AI 解析需用户自填，基础解析/DOI 查询零配置

默认 API：`https://api.llm.ustc.edu.cn/v1` / `deepseek-flash`（校内平台）

## 验证

```bash
python tests/run.py            # 单元测试（49 项，CI 自动跑）
cat tests/CHECKLIST.md         # 手动测试清单
python -m http.server 8080     # 本地预览
```

## 红线

- 前端是唯一来源，**不要**再建 server/templates 副本
- 改 DOI 匹配逻辑后必须跑 `tests/run.py` 并补断言
- **Pages 部署产物严禁包含真实 key**——公开静态站点上任何 key 都等于公开。默认 key 只配在内网 `server/.env`
