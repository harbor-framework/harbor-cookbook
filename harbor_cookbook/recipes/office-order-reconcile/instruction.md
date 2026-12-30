# 订单-付款对账

你在一家代购公司的运营岗位。`/workspace` 下有三份今天的导出文件：

- `orders.csv` — 订单表：`order_id,customer_email,total_usd,status,paid_at`
- `payments.csv` — PayPal 收款流水：`txn_id,email,amount_usd,fee_usd,timestamp`
- `refunds.csv` — 退款流水：`txn_id,original_txn,amount_usd,timestamp`

请写 `/workspace/reconcile.py` 并运行它，产出 `/workspace/reconcile.json`，规则如下：

1. **匹配**：一笔 payment 匹配一个订单当且仅当 `email` 相同（不区分大小写）且 `amount_usd == total_usd`（精确到分）且订单尚未被匹配。同一订单只能匹配一笔付款；若有多笔候选，取 `timestamp` 最早的一笔。
2. **退款**：若一笔 payment 的 `txn_id` 出现在 `refunds.original_txn`，该订单状态应为 `refunded`，无论原 status 是什么。
3. **状态核对**：
   - 已匹配且无退款 → 期望 `paid`；若订单原 status 不是 `paid`，记一条 `status_mismatch`
   - 已退款 → 期望 `refunded`；原 status 不是 `refunded` 记 `status_mismatch`
   - 未匹配任何付款且原 status 为 `paid` → 记 `paid_without_payment`
   - 未匹配且原 status 为 `quoted` 或 `pending_payment` → 正常，不记问题
4. **手续费**：所有已匹配付款的 `fee_usd` 求和，保留两位小数。

输出 JSON 结构：
```json
{
  "matched_orders": <int>,
  "unpaid_orders": <int>,
  "refunded_orders": <int>,
  "total_fees_usd": <float>,
  "issues": [
    {"type": "status_mismatch" | "paid_without_payment", "order_id": "...", "detail": "..."}
  ]
}
```
`issues` 按 `order_id` 升序。不要修改输入文件。
