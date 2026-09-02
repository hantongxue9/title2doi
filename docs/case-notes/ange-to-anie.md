# 案例：Angewandte Chemie 德文版（ange）转国际版（anie）

> 记录日期：2026-07-29
> 关联功能：DOI 修正规则 · 来源列标注
> 状态：✅ 已上线

## 1. 背景

查收查引需要提供正式发表版本的 DOI。Angewandte Chemie 有两个语言版本，同一篇文章会分配两个 DOI：

- `10.1002/ange.xxx` — 德文版 *Angewandte Chemie*
- `10.1002/anie.xxx` — 国际版 *Angewandte Chemie International Edition*

WOS（Web of Science）收录查收查引用的主要是**国际版（anie）**。但 Crossref 有时返回德文版（ange），导致老师拿到的 DOI 不是目标版本。

## 2. 现象

真实案例：文章 `Hexavalent Iridium Sites Drive Highly Efficient and Selective Chlorine Evolution...`

- Crossref 返回：`10.1002/ange.202524546`（德文版）
- WOS 检索确认正式 DOI：`10.1002/anie.202524546`（国际版）

两个 DOI 指向同一篇文章，仅前缀不同，注册号一致。

## 3. 调研

对 WOS 中 ANGEWANDTE CHEMIE INTERNATIONAL EDITION 抽查约 10 个年份、1000 条记录，规律：

| 版本 | DOI 前缀 | 年份范围 |
|------|---------|---------|
| Angewandte Chemie（无 International Edition） | `ange` | 1955 年前 |
| Angewandte Chemie International Edition | `anie` | 1956 年起 |
| Angewandte Chemie International Edition in English | `anie` | — |

结论：**1956 年起国际版一律是 anie**，ange 仅存于 1955 年前的老文章（无 anie 对应）。

## 4. 解决方案

在 DOI 修正规则中加自动转换，用年份保护老文章：

```
命中 DOI 是 10.1002/ange.xxx 且 年份 ≥ 1956 → 替换为 10.1002/anie.xxx
命中 DOI 是 10.1002/ange.xxx 且 年份 < 1956  → 不替换（老文章只有 ange）
年份拿不到 → 不替换（保守）
```

命中时在结果「来源」列标注 `德文版转国际版`，老师能看到发生了转换。

## 5. 验证

单元测试覆盖 4 种情形（见 `tests/run.py`）：

- 现代年份 ange→anie 转换 ✓
- 1940 年老文章保留 ange ✓
- anie 原样保留 ✓
- 年份未知保留 ange ✓

## 6. 对业务的启示

1. **同一个文章多语言版本是真实存在的坑**，不止 Angewandte Chemie，Wiley 旗下还有类似模式，可排查补充
2. **规则的依据必须来自业务侧验证**（这次靠 WOS 抽查 1000 条），不能只凭直觉
3. **自动转换要保留边界保护**（年份阈值 + 来源标注），宁可保守不换，不可换错
