---
tags:
  - mcp
  - stocks
  - api-reference
  - ta-lib
  - options
  - gex
  - dex
  - macro
  - sectors
date: 2026-05-20
---

# 02-API工具大全

> Stocks Intelligence MCP 全部 80+ 工具的分类索引、参数说明、返回值格式。

## 工具命名规范

所有工具均以 `mcp_stocks_` 为前缀，参数使用 **camelCase**，不用下划线。

```
✅ mcp_stocks_get_quotes(tickers="AAPL,MSFT")
❌ mcp_stocks_get_quotes(tickers="AAPL,MSFT", start_date="2024-01-01")
```

---

## 1. 行情数据 (Data & Quotes)

### mcp_stocks_get_quotes
获取当前价格、买卖价、成交量（延迟 ~5-15 分钟）。

```python
mcp_stocks_get_quotes(tickers="AAPL,MSFT,NVDA")  # 逗号分隔
# 不传参数 → 返回 top 10  movers
```

**返回：** price, bid, ask, change, change_percent, volume

### mcp_stocks_get_stock_history
获取完整历史数据 + 基本面信息 + 内部交易 + 新闻。

```python
mcp_stocks_get_stock_history(ticker="AAPL")
```

**返回：** company info, key metrics, OHLCV history (10-20 年), insider transactions, news

### mcp_stocks_get_intraday
获取 5 天盘中数据（5 分钟 K 线 + 最新新闻）。

```python
mcp_stocks_get_intraday(ticker="SPY")
```

### mcp_stocks_get_watchlist
获取 S&P 500 大盘概览（价格、板块、涨跌榜）。

```python
mcp_stocks_get_watchlist()  # 无参数
```

---

## 2. TA-Lib 技术指标 (27+ 指标)

### 动量指标

#### mcp_stocks_get_rsi
```python
mcp_stocks_get_rsi(ticker="AAPL", period=14, seriesLength=252)
```
- 参数：period（默认 14）, seriesLength（默认 252）
- 信号：RSI < 30 超卖，> 70 超买
- 返回：最新值 + 近 10 日 + 全序列 + 判断

#### mcp_stocks_get_stoch
```python
mcp_stocks_get_stoch(ticker="AAPL", period=14, signalPeriod=3, seriesLength=252)
```
- 返回：%K, %D
- 信号：> 80 超买，< 20 超卖，%K 上穿 %D 看涨触发

#### mcp_stocks_get_stochrsi
```python
mcp_stocks_get_stochrsi(ticker="AAPL", rsiPeriod=14, stochasticPeriod=14, kPeriod=3, dPeriod=3)
```
- 返回：stochRSI, %K, %D
- 比 RSI 更快的超买超卖周期

#### mcp_stocks_get_cci
```python
mcp_stocks_get_cci(ticker="AAPL", period=20)
```
- 无界指标，通常 -300 到 +300
- > +100 超买，< -100 超卖

#### mcp_stocks_get_williams_r
```python
mcp_stocks_get_williams_r(ticker="AAPL", period=14)
```
- 范围：-100 到 0（负值）
- > -20 超买，< -80 超卖

#### mcp_stocks_get_mfi
```python
mcp_stocks_get_mfi(ticker="AAPL", period=14)
```
- 资金流量指数：体积加权的 RSI
- < 20 超卖，> 80 超买
- 低波动的 volume divergence 比 RSI 更好

### 趋势指标

#### mcp_stocks_get_macd
```python
mcp_stocks_get_macd(ticker="AAPL", fastPeriod=12, slowPeriod=26, signalPeriod=9)
```
- 返回：line, signal, histogram
- 信号：line > signal + histogram > 0 = 看涨，line 上穿 signal = 金叉

#### mcp_stocks_get_adx
```python
mcp_stocks_get_adx(ticker="AAPL", period=14)
```
- 返回：adx, pdi (+DI), mdi (-DI)
- ADX > 25 = 趋势市场，ADX < 20 = 震荡
- pdi > mdi = 上升趋势偏多

#### mcp_stocks_get_aroon
```python
mcp_stocks_get_aroon(ticker="AAPL", period=14)
```
- 返回：up, down, oscillator (up - down)
- up > 70 AND down < 30 = 强上升趋势

### 波动率指标

#### mcp_stocks_get_atr
```python
mcp_stocks_get_atr(ticker="AAPL", period=14)
```
- ATR-based stop: 2× ATR trailing
- 用 NATR 做跨标的比较

#### mcp_stocks_get_natr
```python
mcp_stocks_get_natr(ticker="AAPL", period=14)
```
- 归一化 ATR = ATR / Close × 100
- > 5% 高波动，< 1% 低波动

#### mcp_stocks_get_bbands
```python
mcp_stocks_get_bbands(ticker="AAPL", period=20, stdDev=2)
```
- 返回：upper, middle, lower, %B, bandwidth
- 收盘价超出上/下轨 = 延伸
- 带宽最低 20%（过去 60 日）= 即将突破

#### mcp_stocks_get_stddev
```python
mcp_stocks_get_stddev(ticker="AAPL", period=14)
```
- 返回：stddev, mean, z-score
- |z| > 2 = 极端延伸

### 成交量指标

#### mcp_stocks_get_obv
```python
mcp_stocks_get_obv(ticker="AAPL")
```
- 累积总量：涨日加，跌日减
- 绝对值无意义，**斜率才是信号**
- 与价格背离 = 经典吸筹/派发

#### mcp_stocks_get_ad
```python
mcp_stocks_get_ad(ticker="AAPL")
```
- Chaikin 累积/分布线
- 与价格背离 = 吸筹/派发信号

#### mcp_stocks_get_adosc
```python
mcp_stocks_get_adosc(ticker="AAPL", fastPeriod=3, slowPeriod=10)
```
- Chaikin 振荡器 = EMA(3, AD) - EMA(10, AD)
- 零线穿越 + 价格背离

#### mcp_stocks_get_avgprice / mcp_stocks_get_typprice / mcp_stocks_get_wclprice
- AVGPRICE = (O+H+L+C)/4
- TYPPRICE = (H+L+C)/3
- WCLPRICE = (H+L+2C)/4

### 移动平均线

#### mcp_stocks_get_moving_average
```python
mcp_stocks_get_moving_average(ticker="AAPL", type="SMA", period=20)
```
- 类型：SMA, EMA, WMA, WEMA, DEMA, TEMA
- 金叉（SMA50 > SMA200）= 看涨

### SAR

#### mcp_stocks_get_sar
```python
mcp_stocks_get_sar(ticker="AAPL", step=0.02, max=0.2)
```
- SAR 在收盘价下方 = 上升趋势
- SAR 翻转 = 趋势反转信号

---

## 3. 期权分析 (Options Analytics) — 核心工具

### mcp_stocks_get_options
获取完整期权链（看涨+看跌 + Greeks、IV、成交量、未平仓）。

```python
mcp_stocks_get_options(ticker="AAPL", expiry="2026-06-20", strikesAroundAtm=5)
```
- 返回：每行权价的 Call/Put 数据，含 delta, gamma, vega, theta, IV, bid/ask/vol/OI
- expiry 可选，默认最近到期日
- strikesAroundAtm: ATM 附近行权价数量（默认 5）

### mcp_stocks_get_options_gex ⭐
Gamma Exposure 分析 — **核心工具**。

```python
mcp_stocks_get_options_gex(ticker="AAPL", expiry="2026-06-20", topRows=12)
```

**返回：**
| 字段 | 说明 |
|------|------|
| Net GEX | 正 = 长伽马（压制波动），负 = 短伽马（放大波动） |
| Gamma Flip | 做市商 Gamma 符号翻转的行权价 |
| Max Gamma Strike | 最大未平仓合约的行权价（价格磁铁） |
| Call Wall | 最大看涨 OI 行权价（阻力位） |
| Put Wall | 最大看跌 OI 行权价（支撑位） |
| P/C OI Ratio | 看跌/看涨未平仓比 |
| P/C Volume Ratio | 看跌/看涨成交量比 |
| Regime | 🟢 long-gamma / 🔴 short-gamma / ⚠️ mixed |

**解读：**
- 🟢 长伽马 = 做市商对冲吸收波动 = 区间震荡
- 🔴 短伽马 = 做市商对冲放大波动 = 趋势加速
- Flip 接近现价 = regime 切换风险

### mcp_stocks_get_options_greeks
查看 Delta / Vega / Theta 暴露。

```python
mcp_stocks_get_options_greeks(ticker="AAPL", greek="delta", expiry="2026-06-20")
mcp_stocks_get_options_greeks(ticker="AAPL", greek="vega", expiry="2026-06-20")
mcp_stocks_get_options_greeks(ticker="AAPL", greek="theta", expiry="2026-06-20")
```
- greek: delta (DEX), vega (VEX), theta (TEX)
- DEX = OI × delta × Spot × 100
- VEX = OI × vega × 100
- TEX = OI × theta × 100

### mcp_stocks_get_options_0dte
0DTE (零到期日) 分析 — SPY/QQQ/IWM 日内交易工具。

```python
mcp_stocks_get_options_0dte(ticker="SPY")
```

**返回：**
- Pin Gravity：最大伽马行权价 + 距现价距离
- Gamma Flip + 距 Flip 距离
- Charm Regime（delta 衰减）：supportive_close / amplifying_close / muted_close / fade_into_close
- Session Phase：pre-market / morning / midday / power_hour / post-close
- 如何交易 0DTE 的指南

### mcp_stocks_get_options_sweeps
当日最大交易扫单（大单主动流）。

```python
mcp_stocks_get_options_sweeps(ticker="NVDA", topN=20)
```

### mcp_stocks_get_options_iv_intraday
盘中 ATM 隐含波动率。

```python
mcp_stocks_get_options_iv_intraday(ticker="AAPL")
```

**返回：**
- 当前 IV、日最高/最低
- 实现波动率 (RV)
- IV - RV 利差
- 自动检测 alert：iv_spike（IV 飙升）/ iv_crush（IV 收缩）
- 反向期限结构：前月 IV > 后月 IV = 事件风险信号

### mcp_stocks_get_options_pcr
看跌/看涨比率。

```python
mcp_stocks_get_options_pcr(ticker="AAPL")
```
- PCR ≥ 1.5 = 强烈看跌定位（反向看涨信号）
- PCR ≤ 0.5 = 强烈看涨定位（反向看跌信号）

### mcp_stocks_get_options_mispricing
市场定价 vs 模型定价偏离。

```python
mcp_stocks_get_options_mispricing(ticker="AAPL", expiry="2026-06-20")
```
- slope > 0 看涨 = 市场逐渐高估（定位溢价 = 看涨）
- 按 |slope| 排序，斜率最大的前 6

### mcp_stocks_earnings_vol_crush
财报波动率收缩检测。

```python
mcp_stocks_earnings_vol_crush(ticker="NVDA")
```

**返回：**
- 下一个财报日期
- IV - RV 利差
- 风险等级：HIGH / MEDIUM / LOW / NONE
- HIGH = 财报 2 天内 + 期限溢价 > 5pt + IV-RV > 5pt
- 建议： sell premium into the print（适合卖出）

---

## 4. 综合工具 (Synthesis Tools)

### mcp_stocks_analyze_setup ⭐
单股综合分析评分。

```python
mcp_stocks_analyze_setup(ticker="AAPL", intent="swing")
```

**返回：**
- 牛熊评分：-10（强看跌）到 +10（强看涨）
- 投票：RSI、MACD、BB、ATR、ADX、SMA50/200、OBV、Stoch、K线模式
- 牛/熊理由 + 一句话解读
- intent: "auto"(swing) / "daytrade" / "long_term"

**评分解读：**

| 分数 | 信号 | 操作 |
|------|------|------|
| +7 到 +10 | 强看涨 | 高信心入场，注意超买 |
| +3 到 +6 | 看涨 | 好形态，用成交量/GEX 确认 |
| -2 到 +2 | 中性 | 等，无优势 |
| -6 到 -3 | 看跌 | 考虑做空或远离 |
| -10 到 -7 | 强看跌 | 高信心做空，用成交量确认 |

### mcp_stocks_pre_event_brief
事件前综合简报（结合 setup score + 波动率收缩 + GEX + 0DTE）。

```python
mcp_stocks_pre_event_brief(ticker="NVDA", intent="swing")
```

**返回：** 四层综合分析
1. TA-Lib setup score（技术指标）
2. 波动率收缩（期权定价）
3. 0DTE pin gravity + charm regime
4. 前周 GEX regime

### mcp_stocks_morning_briefing
大盘概览 + watchlist 综合分析。

```python
mcp_stocks_morning_briefing(tickers=["AAPL","MSFT","NVDA"], focus="tactical")
```

**返回：**
- 板块强弱（basket relative strength）
- 市场广度（breadth thrust/collapse/divergence）
- watchlist -wide 牛/熊偏置
- 强牛/强熊形态聚集

### mcp_stocks_signal_scan
多股扫描找出特定形态。

```python
mcp_stocks_signal_scan(tickers=["AAPL","MSFT","NVDA","TSLA"], condition="any")
# 或
mcp_stocks_signal_scan(condition="rsi_oversold")  # 只返回超卖股
mcp_stocks_signal_scan(condition="macd_bullish")  # 只返回 MACD 看涨
mcp_stocks_signal_scan(condition="golden_cross")  # 只返回金叉股
```

### mcp_stocks_get_beta
计算 Beta（vs SPY）。

```python
mcp_stocks_get_beta(ticker="AAPL", benchmark="SPY", period=5)
```
- Beta > 1 = 放大市场，< 1 = 弱化，≈ 0 = 市场中性

### mcp_stocks_get_correl
滚动相关性。

```python
mcp_stocks_get_correl(ticker="AAPL", otherTicker="MSFT", period=30)
```
- 范围 [-1, +1]
- > 0.8 用于成对交易判断脱钩

---

## 5. 宏观与板块 (Macro & Sector)

### mcp_stocks_get_macro_regime
整体市场 regime 判断。

```python
mcp_stocks_get_macro_regime()  # 无参数
```

**返回：** 一个分类
- 🟢 RISK ON
- 🟢 EARLY CYCLE
- 🟡 LATE CYCLE
- 🟠 TRANSITION
- 🔴 RISK OFF
- 🔴 RECESSION
- 🔴 STAGFLATION

每个 regime 附带定位建议（哪些板块偏好、什么要对冲）

### mcp_stocks_get_yield_curve
国债收益率曲线。

```python
mcp_stocks_get_yield_curve()  # 无参数
```

**返回：** Fed Funds → 30Y 各期限利率 +  inversion 信号

### mcp_stocks_get_economic_pulse
经济健康综合指标。

```python
mcp_stocks_get_economic_pulse()  # 无参数
```

**返回：** 失业率 + CPI YoY + 初请失业金 + 密歇根情绪 + 工业产出 + 建筑许可 + M2 + 违约率

### mcp_stocks_get_credit_spreads
信用利差。

```python
mcp_stocks_get_credit_spreads()  # 无参数
```
- IG 和 HY 期权调整利差
- regime 分类：tight / normal / wider / wide / distressed / crisis

### mcp_stocks_get_housing_health
房地产健康度。

```python
mcp_stocks_get_housing_health()  # 无参数
```

### mcp_stocks_get_sector_rankings
板块排名。

```python
mcp_stocks_get_sector_rankings(window="1M", sortBy="return")
```
- sortBy: return / vsSP500 / sharpe / volatility / breadth

### mcp_stocks_get_sector_breadth
板块广度。

```python
mcp_stocks_get_sector_breadth()  # 无参数
```
- 各板块 > 50 SMA / > 200 SMA / 52W 高点 5% 内 / 52W 低点 5% 内的占比

### mcp_stocks_get_sector_rotation_signals
板块轮动信号自动检测。

```python
mcp_stocks_get_sector_rotation_signals()  # 无参数
```
- 检测 7 种模式：防御轮动、周期轮动、成长到价值、获利了结、隐匿强势、全面强势、全面弱势

### mcp_stocks_get_sector_stats
板块级表现统计。

```python
mcp_stocks_get_sector_stats()  # 无参数
```
- 回报率、波动率、Sharpe 比、Beta

### mcp_stocks_get_sector_top_holdings
板块涨跌表现最好的股。

```python
mcp_stocks_get_sector_top_holdings(sector="Technology", window="1M")
# 或省略 sector → 所有板块
```
- ⚠️ 返回涨跌榜，**不是**市值权重成分股

### mcp_stocks_market_breadth
大盘广度分析。

```python
mcp_stocks_market_breadth()  # 无参数
```
- Mag7+SPY 中 > 20 SMA 的占比 + thrust/collapse/divergence

### mcp_stocks_basket_relative_strength
篮子相对强度。

```python
mcp_stocks_basket_relative_strength()  # 无参数
```
- 按 SPDR ETF 分组

---

## 6. 图表与可视化 (Charting)

### mcp_stocks_chart_indicator
单指标图表（价格 + 指标子图）。

```python
mcp_stocks_chart_indicator(ticker="AAPL", indicator="RSI", period=14, seriesLength=252)
# 保存至 ~/.stock-intelligence/preview/
```

### mcp_stocks_chart_gex
GEX 水平柱状图（带标注线）。

```python
mcp_stocks_chart_gex(ticker="AAPL", expiry="2026-06-20")
```

### mcp_stocks_chart_greeks
希腊字母暴露热力图。

```python
mcp_stocks_chart_greeks(ticker="AAPL", greek="delta", expiry="2026-06-20")
```

### mcp_stocks_chart_dex
DEX 图表（delta 暴露）。

```python
mcp_stocks_chart_dex(ticker="AAPL", expiry="2026-06-20")
```

### mcp_stocks_render_html
渲染 HTML 为公共 URL。

```python
mcp_stocks_render_html(html="<html>...</html>", title="AAPL RSI Chart")
# 返回 http://... 可分享的 URL
```

### mcp_stocks_share_html
创建可分享的公共 URL。

```python
mcp_stocks_share_html(html="<html>...</html>", title="GEX Analysis Report")
# 30 天有效，无需登录
```

---

## 7. 回测 (Backtesting)

### mcp_stocks_backtest_strategy
TA-Lib 策略回测。

```python
mcp_stocks_backtest_strategy(
    ticker="AAPL",
    indicator="RSI",
    predicate="classic_30_70",
    dateFrom="2024-01-01",
    dateTo="2026-05-20",
    capital=10000
)
```

**可用 indicator：** RSI, MACD, Stoch, StochRSI, WilliamsR, CCI, ADX, Aroon, MFI, OBV, SAR, MA, BBANDS, MIDPOINT, ATR, NATR, TRANGE, STDDEV, AD, ADOSC, AVGPRICE, TYPPRICE, WCLPRICE, CANDLE, OPTFLOW_PROXY

**可用 predicate：** 按 indicator 类别不同
- RSI: "classic_30_70", "oversold_cross", "overbought_cross"
- MACD: "bullish_cross", "bearish_cross"
- CANDLE: "any_bullish_recent"

**返回：** 权益曲线 + 交易日志 + Sharpe/CAGR/MaxDD/winRate

### mcp_stocks_historical_context
历史条件回溯分析。

```python
mcp_stocks_historical_context(ticker="AAPL", condition="rsi_oversold", horizons=[1,5,20])
```

**condition：** rsi_oversold / rsi_overbought / macd_bullish_cross / bb_lower_touch / bb_upper_touch / golden_cross

**返回：** 样本数 + 1日/5日/20日 胜率 + 均值/中位数

### mcp_stocks_detect_candlestick_patterns
K 线形态检测。

```python
mcp_stocks_detect_candlestick_patterns(ticker="AAPL", lookbackDays=20, patterns=["CDLENGULFING_BULL", "CDLHAMMER"])
```

---

## 8. 扫描工具 (Cross-Ticker Scans)

### mcp_stocks_gex_scan
跨股 GEX 扫描。

```python
mcp_stocks_gex_scan(
    tickers=["AAPL","MSFT","NVDA","SPY","QQQ"],
    filter="long_only",  # all / long_only / short_only / mixed_only
    sortBy="netGex"
)
```

### mcp_stocks_dex_scan
跨股 DEX 扫描（delta 暴露）。

```python
mcp_stocks_dex_scan(tickers=["AAPL","MSFT","NVDA"], filter="positive_only", sortBy="netExp")
```

### mcp_stocks_greeks_scan
跨股 Greeks 扫描。

```python
mcp_stocks_greeks_scan(greek="delta", tickers=["AAPL","MSFT","NVDA"])
mcp_stocks_greeks_scan(greek="vega", tickers=["AAPL","MSFT","NVDA"])
mcp_stocks_greeks_scan(greek="theta", tickers=["AAPL","MSFT","NVDA"])
```

### mcp_stocks_get_options_flow_universe
跨股期权流扫描。

```python
mcp_stocks_get_options_flow_universe(topSweeps=20, topTickers=15)
# 返回最大扫单 + 最大期权标的
```

---

## 9. 记忆 (Memory)

### mcp_stocks_save_memory
保存分析笔记。

```python
mcp_stocks_save_memory(
    title="AAPL GEX Analysis",
    content="Net GEX +5M, 🟢 long gamma...",
    category="analysis",
    tickers=["AAPL"],
    tags=["bullish", "gex"]
)
```

### mcp_stocks_list_memories
列出记忆。

```python
mcp_stocks_list_memories(category="analysis", ticker="AAPL")
```

### mcp_stocks_search_memories
搜索记忆。

```python
mcp_stocks_search_memories(query="AAPL gamma flip")
```

---

## 10. 其他工具

| 工具 | 说明 |
|------|------|
| `mcp_stocks_get_quotes` (无参数) | 返回 top 10  movers |
| `mcp_stocks_get_watchlist` | S&P 500 概览 |
| `mcp_stocks_get_stock_stats` | 个股统计（收益、波动率、Sharpe） |
| `mcp_stocks_get_aaii_sentiment` | AAII 散户情绪调查（~38 年历史） |
| `mcp_stocks_generate_script` | 生成市场分析脚本（日/周/精简） |
| `mcp_stocks_welcome` | 签到确认 + 技能列表 |
| `mcp_stocks_tour` | 所有功能 walkthrough |
| `mcp_stocks_delete_memory` | 删除记忆 |
| `mcp_stocks_update_memory` | 更新记忆 |
