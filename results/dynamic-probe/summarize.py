"""Validate paired measurements before calculating mean times and ratios."""
import csv
import io
import math
from pathlib import Path
import statistics
import sys

CASES = {(kb, label, 0 if label == "no_work" else work): rounds
         for kb, work, rounds in [(16384, 1072000, 128), (64, 80000, 2000)]
         for label in ("separate", "same", "no_work")}
VARIANTS = ["original", "mpiso", "prototype"]
COLUMNS = "kib layout async variant repeat bytes rounds work state rank0_s rank1_s faults padding_faults".split()
# Single prior measurement of analysis + transformation, not repeated at replay.
OFFLINE = 11.128356


def summarize(path, measure=True):
    samples = {}
    states = {}
    repeats = 5 if measure else 1
    with path.open() as src:
        rows = csv.DictReader(src, delimiter="\t")
        if rows.fieldnames != COLUMNS:
            raise ValueError("Unexpected header")
        for row in rows:
            key = (int(row["kib"]), row["layout"], int(row["work"]))
            mode, i = int(row["async"]), int(row["repeat"])
            name = row["variant"]
            rounds = CASES[key] if measure else 8
            a, b = float(row["rank0_s"]), float(row["rank1_s"])
            faults, padding = int(row["faults"]), int(row["padding_faults"])
            sample = (key, mode, name, i)
            if (sample in samples or mode not in (0, 1) or name not in VARIANTS
                or i not in range(1, repeats+1) or int(row["bytes"]) != 1024*key[0]-64
                or int(row["rounds"]) != rounds or not all(0 < v < math.inf for v in [a,b])
                or not 0 <= padding <= faults or (key[1] != "same" and padding)
                or (name != "prototype" and faults)
                or states.setdefault((key[2], rounds), row["state"]) != row["state"]):
                raise ValueError(f"Invalid measurement: {row}")
            samples[sample] = max(a,b), padding
    output = io.StringIO()
    tab = csv.writer(output, delimiter="\t", lineterminator="\n")
    tab.writerow(["kib", "layout", "async", "rounds"] + [v+"_"+suffix for v in VARIANTS
                  for suffix in ("ms_per_round", "sd_ms_per_round")] +
                 ["original_over_mpiso", "original_over_prototype", "prototype_over_mpiso",
                  "padding_faults_min", "padding_faults_max", "break_even_runs"])
    for case, rounds in CASES.items():
        n = rounds if measure else 8
        for mode in [0,1]:
            metrics = []
            times = []
            for variant in VARIANTS:
                data = [samples[case,mode,variant,i] for i in range(1, repeats+1)]
                secs = [t for t, _ in data]
                times.append(statistics.mean(secs))
                metrics.extend([f"{1000*times[-1]/n:.6f}",
                                f"{1000*statistics.stdev(secs)/n:.6f}" if measure else ""])
            orig, so, proto = times
            k = math.floor(OFFLINE / (proto-so))+1 if measure and proto > so else "-"
            events = [p for _, p in data]
            tab.writerow([*case[:2], mode, n, *metrics, f"{orig/so:.6f}", f"{orig/proto:.6f}",
                          f"{proto/so:.6f}", min(events), max(events), k])
    return output.getvalue()


if __name__ == "__main__":
    print(summarize(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name("runs.tsv")), end="")
