"""Check the measurements and recompute the summary statistics without Docker."""
import csv
import math
from pathlib import Path
import statistics as stats
import subprocess
import sys

RESULTS = Path(__file__).resolve().parent / "results"


def table(name):
    with (RESULTS / name).open(newline="") as f:
        return list(csv.DictReader(f, delimiter="\t"))


def check(test, field):
    if not test:
        raise ValueError(f"Inconsistent data: {field}")


def compare(a, b, field):
    check(math.isclose(float(a), float(b), rel_tol=1e-11, abs_tol=1e-14), field)


def verify_analysis():
    times = table("analysis-times/analysis-times.tsv")
    keys = {r["analysis"] for r in times}
    check(len(times) == len(keys) == 7, "analysis inputs")
    for r in times:
        values = [float(r[f"sa_r{i}_ms"]) for i in range(1, 6)]
        check(min(values) > 0 and int(r["se_elapsed_s"]) > 0, r["analysis"])
        compare(stats.mean(values), r["sa_mean_ms"], r["analysis"])
        compare(stats.stdev(values), r["sa_sample_sd_ms"], r["analysis"])
    print("Analysis: 7 inputs, 35 static analysis measurements")
    ir = table("strategies/ir-size.tsv")
    check(len(ir) == 7 and {r["analysis"] for r in ir} == keys, "IR inputs")
    for r in ir:
        growth = 100 * (int(r["after"]) / int(r["before"]) - 1)
        compare(round(growth, 2), r["growth_pct"], r["analysis"])
    print(f"Static IR: median growth {stats.median(float(r['growth_pct']) for r in ir):.2f}%")
    waits = table("strategies/waits.tsv")
    check(len(waits) == 35 and {(r["analysis"], int(r["repeat"])) for r in waits}
          == {(a, i) for a in keys for i in range(1, 6)}, "profile repetitions")
    se = sa = 0
    for r in waits:
        x, y = int(r["se_waits"]), int(r["sa_waits"])
        check(x + y + int(r["other"]) == int(r["profiled_requests"]), r["configuration"])
        compare(round(100*x/(x+y), 4), r["se_percent"], r["configuration"])
        se += x
        sa += y
    print(f"Attributable waits: SE {se} ({100*se/(se+sa):.2f}%), SA {sa} ({100*sa/(se+sa):.2f}%)")


def verify_contention():
    policies = ("submission", "equal", "priority")
    groups = {"adept-": "Adept Stencil", "congrad-": "Congrad", "dt-": "Data Traffic",
              "parallel-": "Parallel Heat", "poisson-": "Poisson", "prace-": "PRACE Heat"}
    rows = table("link-contention/rq2-contention-three-policies.tsv")
    configs = {r["configuration"] for r in rows}
    check(len(rows) == 93 and len(configs) == 31 and
          {(r["configuration"], r["policy"]) for r in rows} ==
          {(c, p) for c in configs for p in policies}, "policy coverage")
    manual = 0
    for r in rows:
        name = r["configuration"]
        means = {}
        for v in ("Original", "Petal", "MPI-SO", "Manual"):
            fields = [r[f"{v}_r{i}_s"] for i in range(1, 6)]
            if v == "Manual":
                if r["policy"] != "submission" or name.startswith(("dt-", "congrad-")):
                    check(not any(fields + [r[v+"_mean_s"], r[v+"_sd_s"]]), name)
                    continue
                manual += 1
            values = list(map(float, fields))
            check(min(values) > 0 and all(map(math.isfinite, values)), name)
            means[v] = stats.mean(values)
            compare(means[v], r[v+"_mean_s"], name)
            compare(stats.stdev(values), r[v+"_sd_s"], name)
        for v in ("Original", "Petal"):
            compare(means[v]/means["MPI-SO"], r[v+"_over_MPI-SO"], name)
    check(manual == 24, "manual configurations")
    summary = table("link-contention/rq2-contention-three-geomeans.tsv")
    check(len(summary) == 7 and {r["program"] for r in summary}
          == set(groups.values()) | {"Overall"}, "programs")
    for s in summary:
        for p in policies:
            sample = [r for r in rows if r["policy"] == p and (s["program"] == "Overall"
                      or any(r["configuration"].startswith(k) and v == s["program"]
                             for k, v in groups.items()))]
            check(len(sample) == int(s["configurations"]), s["program"])
            values = []
            for ref in ("Original", "Petal"):
                key = ref+"_over_MPI-SO"
                mean = stats.geometric_mean(float(r[key]) for r in sample)
                compare(mean, s[p+"_"+key], p)
                values.append(f"{ref}/MPI-SO {mean:.4f}x")
            if s["program"] == "Overall":
                print(p + ": " + ", ".join(values))


def verify_probe():
    probe = RESULTS / "dynamic-probe"
    data = subprocess.check_output([sys.executable, "-B", probe/"summarize.py"], text=True)
    check(len(table("dynamic-probe/runs.tsv")) == 180, "native measurements")
    check(data == (probe/"summary.tsv").read_text(), "native timings")
    print("Native MPICH: 180 measurements, 12 comparisons")


if __name__ == "__main__":
    verify_analysis()
    verify_contention()
    verify_probe()
