> **封闭语法，开放词汇，最小语义歧义，最大信息密度。封闭语法，开放词汇；简洁直观 > 形式严谨，允许适度歧义。**

## 1. 核心原则

1. **函数式压缩**：用直观的预设原语（`map`、`fold`、`groupBy`、`partition`、`paginate`、`dedup`、`backoff` 等开放词汇）压缩循环和临时变量，不逐行翻译源码。
2. **省略常规错误**：`->` 默认含 Result 短路，常规 `if err != nil { return err }` 一律不写。
3. **纯符号流，无标签前缀**：不写 `Flow:`、`Guard:`、`State:`、`Error:`、`reject:` 等标签，不用自然语言描述流程。
4. **有损压缩，而非无损还原**：注释只保留主干数据流、关键分支与易踩坑边界；允许适度省略中间细节，避免为了“形式严谨”把代码重新写一遍。
5. **函数式压缩**：用直观的预设原语（`map`、`fold`、`groupBy`、`partition`、`paginate`、`dedup`、`backoff` 等开放词汇）压缩循环和临时变量，不逐行翻译源码。
6. **省略常规错误**：`->` 默认含 Result 短路，常规 `if err != nil { return err }` 一律不写。
7. **纯符号流，无标签前缀**：不写 `Flow:`、`Guard:`、`State:`、`Error:`、`reject:` 等标签，不用自然语言描述流程。

## 2. 符号系统

| 符号          | 语义                         | 说明                                                |
| ------------- | ---------------------------- | --------------------------------------------------- |
| `->`          | 顺序变换与数据传递           | 默认含 Result 短路（可选 `>>=` 强调 Monad 绑定）    |
| `<-`          | 数据来源绑定                 | 不隐含并发；并发显式写 `parallel(...)`              |
| `?(cond)`     | **强制校验**                 | 不满足一定返回错误；禁止用于正常提前返回            |
| `[cond]`      | **集合过滤**                 | 静默跳过不满足项，不报错                            |
| `cond => act` | **条件分支 / 正常提前返回**  | 垂直对齐，自上而下首匹配（如 `complete => return`） |
| `@tx { }`     | **数据库事务边界**           | 成功提交、错误回滚；事务外 IO 不自动回滚            |
| `// !`        | **陷阱 / 边界 / 非默认失败** | 触发编辑器红色高亮（行内简写可用 `!>`）             |

- 状态变更优先采用编程习惯：`x = v`、`x += v`、`S.add(x)`（兼容 `S ∪ {x}`），按真实执行顺序书写。
- 编辑器高亮补充：`// TODO`（橙色，已知局限/待办）、`// *`（亮色，极关键不变量），克制使用。

## 3. 标准示例

### 3.1 线性流水线 + 准入条件 + 过滤

```go
// fetchSub2APILedger 拉取消费账单（USD）。
//
//	paginate(UTC dates)
//	  -> ?(id > 0, unique id, cost >= 0)
//	  -> [created_at ∈ [start, end)]
//	  -> []charge
//
// ! 出错时仍返回已累计的部分 ledger
```

### 3.2 条件分支 / 分流归并

```go
// openUpstreamSession 建立上游账号连接。
//
//	newapi && token != "" => connection
//	sub2api               => Sub2APILogin
//	_                     => Err
```

```go
// fetchNewAPILedger 拉取消费与退款账单（quota）。
//
//	paginate(Charge | Refund, [start, end))
//	  -> ?(type == kind, created_at ∈ [start, end), quota >= 0)
//	  -> Charge => charges += charge
//	   | Refund => refund  += quota
//
// ! 出错时仍返回已累计的部分 ledger
```

### 3.3 多源合流（DAG）

```go
// reconcileWindow 对 [w.Start, w.End) 执行全量上游对账。
//
//	ReconciliationIsComplete => return
//	exactLogs <- site_log_rows[w]
//	matchLogs <- site_log_rows[w ± 60s]
//	history   <- channelHistory[w ± 60s]
//	accounts  -> map(acc => (fetchLedger, siteCharges) -> summarizeAccount + priceVersions)
//	          -> saveReportAndQueueAnomalies(verified && allBillsRead)
```

### 3.4 事务边界与状态变更

```go
// saveReportAndQueueAnomalies 落库对账报告、入队告警并推进游标。
//
//	@tx {
//	  SaveReconciliation
//	  -> saved > 0 => accounts[Unmatched > 0] -> RecordAnomaly -> EnqueueNotification
//	  -> complete  => SaveReconcileCursor(window.End)
//	}
```

```go
// accept 校验分页一致性并判断是否读完。
//
//	page
//	  -> ?(total == page[1].total, read <= total, unique sha256)
//	  -> read += len(items), hashes.add(sha256)
//	  -> last (read == total)
//
// ! 校验失败时 read / total 可能已被部分修改
```

## 4. 密度与反例

- **按语义复杂度决定密度**：不按行数一刀切；符号块通常 2～6 行，简单函数只需一行职责或直接靠签名。
- **Type / Field**：Type 写领域语义，Field 仅标单位、特殊取值或空值语义。
- **反例 vs 正例**：
  - ✗ `Flow: validate -> guard(a) -> guard(b)` → ✓ `?(a, b)`
  - ✗ `-> ?(complete) => updateCursor` → ✓ `-> complete => updateCursor`
  - ✗ `json.Marshal -> sha256.Sum256 -> map lookup` → ✓ `?(unique sha256)`
  - ✗ `if err != nil => return err` → ✓ 省略（`->` 已隐含）
- 代码变更时同步更新符号块，禁止注释漂移。
