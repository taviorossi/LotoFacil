"""One-shot script to fetch a sample of historical Lotofácil contests
from Caixa's public API and save them to a JSON file. Used to calibrate
BalanceCriteria empirically. Re-runnable; the Dart equivalent lives in
tool/calibrate_balance.dart.

Usage: python3 tool/fetch_history.py [N]
       N = number of most recent contests to fetch (default 2000)
"""
import json
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from urllib.request import Request, urlopen

BASE = "https://servicebus2.caixa.gov.br/portaldeloterias/api/lotofacil"
OUT = Path(__file__).resolve().parent / "history_sample.json"


def fetch(n):
    url = BASE if n is None else f"{BASE}/{n}"
    req = Request(url, headers={"User-Agent": "lotofacil-calibration/1.0"})
    with urlopen(req, timeout=30) as r:
        return json.loads(r.read().decode("utf-8"))


def parse_numbers(d):
    field = d.get("listaDezenas") or d.get("dezenas") or d.get("dezenasSorteadasOrdemSorteio") or []
    return sorted(int(x) for x in field if 1 <= int(x) <= 25)


def main():
    sample = int(sys.argv[1]) if len(sys.argv) > 1 else 2000
    latest = fetch(None)
    top = int(latest["numero"])
    print(f"latest contest: {top}; fetching {sample} most recent")

    rows = []
    contests = list(range(top, max(0, top - sample), -1))

    started = time.time()
    with ThreadPoolExecutor(max_workers=16) as ex:
        futs = {ex.submit(fetch, c): c for c in contests}
        done = 0
        for fut in as_completed(futs):
            c = futs[fut]
            try:
                d = fut.result()
                nums = parse_numbers(d)
                if len(nums) == 15 and all(1 <= n <= 25 for n in nums):
                    rows.append({"contest": int(d["numero"]), "numbers": nums})
            except Exception as e:
                print(f"  fail {c}: {e}", file=sys.stderr)
            done += 1
            if done % 100 == 0:
                rate = done / (time.time() - started + 1e-6)
                print(f"  {done}/{sample}  ({rate:.1f}/s)")

    rows.sort(key=lambda r: r["contest"])
    OUT.write_text(json.dumps(rows, separators=(",", ":")))
    print(f"saved {len(rows)} rows to {OUT}")


if __name__ == "__main__":
    main()
