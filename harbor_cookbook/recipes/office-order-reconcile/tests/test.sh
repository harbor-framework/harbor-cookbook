#!/bin/bash
set -e
mkdir -p /logs/verifier
R=0
[ -f /workspace/reconcile.json ] || { echo 0 > /logs/verifier/reward.txt; echo "missing reconcile.json"; exit 0; }
python3 - <<'PY'
import json, sys
got = json.load(open('/workspace/reconcile.json'))
exp = {"matched_orders": 9, "unpaid_orders": 4, "refunded_orders": 2, "total_fees_usd": 4.87,
       "issues": [
         {"type":"status_mismatch","order_id":"EB-261229-0003","detail":"expected paid, got quoted"},
         {"type":"status_mismatch","order_id":"EB-261229-0007","detail":"expected refunded, got paid"},
         {"type":"paid_without_payment","order_id":"EB-261229-0010","detail":"no matching payment found"},
         {"type":"paid_without_payment","order_id":"EB-261229-0012","detail":"no matching payment found"}
       ]}
checks = [
  ("matched_orders", got.get("matched_orders") == exp["matched_orders"]),
  ("unpaid_orders", got.get("unpaid_orders") == exp["unpaid_orders"]),
  ("refunded_orders", got.get("refunded_orders") == exp["refunded_orders"]),
  ("total_fees_usd", abs(float(got.get("total_fees_usd", -1)) - exp["total_fees_usd"]) < 0.005),
  ("issues_count", len(got.get("issues", [])) == len(exp["issues"])),
  ("issue_1_type", len(got.get("issues",[]))>0 and got["issues"][0].get("type")=="status_mismatch"),
  ("issue_1_order", len(got.get("issues",[]))>0 and got["issues"][0].get("order_id")=="EB-261229-0003"),
  ("issue_4_type", len(got.get("issues",[]))>3 and got["issues"][3].get("type")=="paid_without_payment"),
  ("issues_sorted", [i.get("order_id") for i in got.get("issues",[])] == sorted(i.get("order_id") for i in got.get("issues",[]))),
]
passed = sum(1 for _, ok in checks if ok)
for n, ok in checks: print(f"  {'PASS' if ok else 'FAIL'} {n}")
reward = round(passed / len(checks), 3)
open('/logs/verifier/reward.txt','w').write(str(reward))
print(f"reward={reward}")
PY
