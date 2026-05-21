---
tags:
  - mcp
  - stocks
  - lynxdi
  - ta-lib
  - options
  - gex
  - mlops
date: 2026-05-20
related:
  - "obsidian"
  - "hermes-agent"
---

# Stocks Intelligence MCP — 完整指南

> LynxDI Stocks Intelligence MCP Server — 80+ tools for TA-Lib analysis, options analytics, macro regime, sector rotation, and systematic multi-ticker workflows.

## 快速索引

- [[01-连接与验证|01-连接与验证]] — 设备码认证流程、Token 管理、SSE 连接、自动刷新
- [[02-API工具大全|02-API工具大全]] — 全部 80+ API 工具分类索引、参数说明、返回值格式
- [[03-分析工作流|03-分析工作流]] — 单股分析、多股扫描、多到期日 GEX 扫描、事件驱动分析、三向一致性分析
- [[04-常见问题与陷阱|04-常见问题与陷阱]] — 认证失败、GEX 数据缺失、工具超时、YAML 损坏等问题排查

## 核心概念速查

| 概念 | 说明 |
|------|------|
| **GEX (Gamma Exposure)** | 每行权的 Gamma × OI × Spot × 100，衡量做市商对冲强度 |
| **DEX (Delta Exposure)** | 每行权的 Delta × OI × Spot × 100，衡量方向性暴露 |
| **Gamma Flip** | 做市商 Gamma 符号翻转的行权价，跨越 =  regime 改变 |
| **Iron Condor** | 基于 GEX 支撑/阻力位的期权策略，适合长伽马 regime |
| **TA-Lib Score (-10 to +10)** | 综合 RSI、MACD、BB、ATR、ADX、OBV、Stoch 的牛熊评分 |

## 架构概览

```
Hermes Agent → config.yaml → MCP Configuration → LynxDI Stocks Intelligence Server (Azure)
                                                       ↓
                                            SSE WebSocket (stock-mcp-sse.azurewebsites.net)
                                                       ↓
                                            80+ MCP Tools (mcp_stocks_*)
```

### 文件存储路径

| 文件/目录 | 用途 |
|-----------|------|
| `~/.hermes/config.yaml` | MCP 服务器配置（token、headers） |
| `~/.hermes/.env` | `MCP_STOCKS_API_KEY={full_token}` |
| `~/.stock-intelligence/session.json` | Token 持久化 `{sessionToken, email}` |
| `~/.hermes/scripts/stocks_refresh.py` | 自动刷新脚本 |
| `~/.hermes/skills/finance/stocks-intelligence-analysis/` | 工作流技能文档 |
| `~/.stock-intelligence/preview/` | HTML 图表输出目录 |

## 适用场景

- ✅ 单股技术分析 + 期权 GEX 综合判断
- ✅ 多股扫描找出 RSI 超卖 / MACD 金叉 / 金叉穿越
- ✅ 事件驱动分析（政治访问、政策变化、财报等）
- ✅ 板块轮动 + 宏观经济 regime 判断
- ✅ 财报前波动率收缩检测 + 期权定价检查
- ✅ Iron Condor / 期权策略构建

## 不适用场景

- ❌ 实时新闻（用 `web_search`）
- ❌ 非美股（工具只覆盖美国股票/ETF）
- ❌ 深度基本面分析（如完整 DCF 模型、3-statement model）
- ❌ 个股财报摘要（用 `earnings-preview` 技能）
