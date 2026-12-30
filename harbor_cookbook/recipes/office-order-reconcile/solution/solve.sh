#!/bin/bash
set -e
cat > /workspace/reconcile.py <<'PY'
import csv, json
from collections import defaultdict
def load(p):
    with open(p, newline='', encoding='utf-8') as f: return list(csv.DictReader(f))
orders = load('/workspace/orders.csv'); pays = load('/workspace/payments.csv'); refunds = load('/workspace/refunds.csv')
refunded = {r['original_txn'] for r in refunds}
pays_by_key = defaultdict(list)
for p in pays: pays_by_key[(p['email'].lower(), round(float(p['amount_usd']), 2))].append(p)
for k in pays_by_key: pays_by_key[k].sort(key=lambda x: x['timestamp'])
matched = {}; used = set()
for o in orders:
    key = (o['customer_email'].lower(), round(float(o['total_usd']), 2))
    for p in pays_by_key.get(key, []):
        if p['txn_id'] in used: continue
        matched[o['order_id']] = p; used.add(p['txn_id']); break
issues = []; fees = 0.0; n_ref = 0; n_unpaid = 0
for o in sorted(orders, key=lambda x: x['order_id']):
    p = matched.get(o['order_id'])
    if p:
        fees += float(p['fee_usd'])
        if p['txn_id'] in refunded:
            n_ref += 1
            if o['status'] != 'refunded': issues.append({'type':'status_mismatch','order_id':o['order_id'],'detail':f"expected refunded, got {o['status']}"})
        elif o['status'] != 'paid':
            issues.append({'type':'status_mismatch','order_id':o['order_id'],'detail':f"expected paid, got {o['status']}"})
    else:
        n_unpaid += 1
        if o['status'] == 'paid': issues.append({'type':'paid_without_payment','order_id':o['order_id'],'detail':'no matching payment found'})
out = {'matched_orders': len(matched), 'unpaid_orders': n_unpaid, 'refunded_orders': n_ref, 'total_fees_usd': round(fees, 2), 'issues': sorted(issues, key=lambda x: x['order_id'])}
json.dump(out, open('/workspace/reconcile.json','w'), indent=2, ensure_ascii=False)
print(json.dumps(out, ensure_ascii=False))
PY
python3 /workspace/reconcile.py
