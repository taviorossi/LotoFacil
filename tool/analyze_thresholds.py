"""Reads tool/history_sample.json (from fetch_history.py) and computes
empirical distributions for the metrics in BalanceCriteria. Prints
p5/p25/p50/p75/p95 plus a recommended threshold window (p5..p95) for each.
"""
import json
import statistics
from pathlib import Path

HERE = Path(__file__).resolve().parent
IN = HERE / "history_sample.json"

PRIMES = {2, 3, 5, 7, 11, 13, 17, 19, 23}
FIB = {1, 2, 3, 5, 8, 13, 21}


def pcts(values, ps=(5, 25, 50, 75, 95)):
    s = sorted(values)
    n = len(s)
    out = {}
    for p in ps:
        if n == 0:
            out[p] = None
            continue
        idx = max(0, min(n - 1, int(round((p / 100) * (n - 1)))))
        out[p] = s[idx]
    return out


def consecutive_run(nums):
    nums = sorted(nums)
    longest = run = 1
    for i in range(1, len(nums)):
        if nums[i] == nums[i - 1] + 1:
            run += 1
            longest = max(longest, run)
        else:
            run = 1
    return longest


def main():
    rows = json.loads(IN.read_text())
    rows.sort(key=lambda r: r["contest"])
    print(f"sample: {len(rows)} contests "
          f"({rows[0]['contest']}..{rows[-1]['contest']})\n")

    odd_diffs = []
    sums = []
    prime_counts = []
    fib_counts = []
    runs = []
    repeats = []

    for i, r in enumerate(rows):
        nums = r["numbers"]
        odd = sum(1 for n in nums if n % 2)
        even = len(nums) - odd
        odd_diffs.append(abs(odd - even))
        sums.append(sum(nums))
        prime_counts.append(sum(1 for n in nums if n in PRIMES))
        fib_counts.append(sum(1 for n in nums if n in FIB))
        runs.append(consecutive_run(nums))
        if i > 0:
            prev = set(rows[i - 1]["numbers"])
            repeats.append(sum(1 for n in nums if n in prev))

    def report(name, values, note=""):
        p = pcts(values)
        mean = statistics.fmean(values)
        print(f"{name}: mean={mean:.2f}  p5={p[5]} p25={p[25]} p50={p[50]} "
              f"p75={p[75]} p95={p[95]}  {note}")

    report("odd/even |diff|", odd_diffs)
    report("sum            ", sums)
    report("prime count    ", prime_counts)
    report("fib count      ", fib_counts)
    report("max consec run ", runs)
    report("repeats vs prev", repeats)

    # Recommend windows that cover ~90% of historical draws.
    print("\nRecommended BalanceCriteria (covers p5..p95 of history):")
    print(f"  maxOddEvenDiff        = {pcts(odd_diffs)[95]}")
    print(f"  sum range (per game)  = [{pcts(sums)[5]}, {pcts(sums)[95]}]  "
          f"(current heuristic: [180, 240] for 15-num)")
    print(f"  prime count           = [{pcts(prime_counts)[5]}, "
          f"{pcts(prime_counts)[95]}]")
    print(f"  fibonacci count       = [{pcts(fib_counts)[5]}, "
          f"{pcts(fib_counts)[95]}]")
    print(f"  repeats from latest   = [{pcts(repeats)[5]}, "
          f"{pcts(repeats)[95]}]")
    print(f"  maxConsecutiveRun     = {pcts(runs)[95]}")


if __name__ == "__main__":
    main()
