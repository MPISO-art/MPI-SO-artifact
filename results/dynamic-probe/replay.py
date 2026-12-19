"""Replay a native, single-node MPI test with the archived LLVM modules."""
import argparse
import csv
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys

from summarize import CASES, VARIANTS, COLUMNS, summarize

HERE = Path(__file__).resolve().parent
SYMBOLS = ("Comm_rank", "Comm_size", "Barrier", "Send", "Recv", "Isend", "Irecv", "Wait")


def build(out):
    version = subprocess.check_output(["mpichversion"], text=True)
    (out / "mpich.txt").write_text(version)
    includes = subprocess.check_output(["mpicc.mpich", "-compile-info"], text=True)
    flags = ["clang-15", "-O2", "-pthread", *(s for s in includes.split() if s.startswith("-I"))]
    hashes = []
    for name in ("original", "mpiso"):
        obj = out / (name + ".o")
        subprocess.run(["clang-15", "-O2", "-c", HERE / (name + ".ll"), "-o", obj], check=True)
        remap = [f"--redefine-sym=MPI_{s}=probe_MPI_{s}" for s in SYMBOLS]
        subprocess.run(["llvm-objcopy-15", *remap, obj], check=True)
        for label, mode in [(name, []), (("audit", ["-DAUDIT"]) if name == "mpiso"
                                        else ("prototype", ["-DDYNAMIC"]))]:
            binary = out / label
            subprocess.run([*flags, *mode, obj, HERE / "async_abi.c", HERE / "runtime.c",
                            "-Wl,--wrap=MPI_Init_thread", "-lmpich", "-o", binary], check=True)
            hashes.append(f"{hashlib.sha256(binary.read_bytes()).hexdigest()}  {label}\n")
    (out / "SHA256SUMS").write_text("".join(hashes))


def run(out, cpus, case, rounds, mode, name, i):
    kib, layout, work = case
    size = kib * 1024 - 64
    env = {k: v for k, v in os.environ.items()
           if not k.startswith(("MPICH_", "MPIR_", "I_MPI_", "OMPI_", "LD_PRELOAD"))}
    env.update(PROBE_CORES=",".join(map(str, cpus)), MPIR_CVAR_ASYNC_PROGRESS=str(mode),
               MPIR_CVAR_PROGRESS_THREAD_AFFINITY=f"{cpus[1]},{cpus[4]}")
    cmd = ["mpiexec.mpich", "-bind-to", f"user:{cpus[0]},{cpus[3]}", "-n", "2",
           str(out/name), str(size), str(rounds), str(work), "0" if layout == "same" else "4096"]
    log = out / f"{kib}-{layout}-{mode}-{name}-{i}.log"
    p = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=90)
    log.write_text(f"cores={env['PROBE_CORES']} progress={mode}\n" +
                   " ".join(cmd) + "\n" + p.stdout + p.stderr)
    def check(condition, event):
        if not condition:
            raise RuntimeError(f"{event}: {log}\n{p.stdout[-800:]}\n{p.stderr[-800:]}")

    check(p.returncode == 0, "MPI launch")
    placement = re.findall(r"placement rank=(\d) main=1 helper=(\d+) threads=\d+ level=3", p.stdout)
    check(sorted(placement) == [("0", str(mode)), ("1", str(mode))], "progress affinity")
    rows = sorted(re.findall(r"rank=(\d) bad=0 state=(\d+) seconds=([0-9.]+)", p.stdout))
    check([r[0] for r in rows] == ["0", "1"] and rows[0][1] == rows[1][1], "payload/state")
    count = 2 * (rounds + 10)
    faults = padding = 0
    if name == "audit":
        check(p.stdout.count(f"issued={count} waited={count}\n") == 2, "MPI-SO requests")
    if name == "prototype":
        workers = re.findall(r"worker_rank=(\d) cpu=(\d+)", p.stdout)
        check(sorted(workers) == [("0", str(cpus[2])), ("1", str(cpus[5]))], "worker affinity")
        events = re.findall(r"faults=(\d+) padding_faults=(\d+) completed=(\d+)", p.stdout)
        check(len(events) == 2 and all(int(e[2]) == count for e in events), "prototype requests")
        faults, padding = (sum(int(e[j]) for e in events) for j in [0, 1])
        check(padding <= faults and (layout == "same" or padding == 0), "protection faults")
    return [kib, layout, mode, name, i, size, rounds, work, rows[0][1],
            rows[0][2], rows[1][2], faults, padding]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="new directory, never overwrites earlier data")
    parser.add_argument("--cores", default="0,1,4,2,3,5",
                        help="main,MPICH,worker for rank 0 then rank 1")
    parser.add_argument("--measure", action="store_true", help="five runs; default: functional test")
    args = parser.parse_args()
    cores = list(map(int, args.cores.split(",")))
    if len(cores) != 6 or len(set(cores)) != 6 or not set(cores) <= os.sched_getaffinity(0):
        sys.exit("Use --cores to select six distinct available CPUs")
    if os.sysconf("SC_PAGE_SIZE") != 4096:
        sys.exit("This test requires 4096-byte pages")
    out = args.output.resolve()
    out.mkdir()
    build(out)
    states = {}
    with (out / "runs.tsv").open("x") as log:
        w = csv.writer(log, delimiter="\t", lineterminator="\n")
        w.writerow(COLUMNS)
        for case, n in CASES.items():
            rounds = n if args.measure else 8
            for i in range(6 if args.measure else 2):
                for mode in ([1, 0] if i % 2 else [0, 1]):
                    start = (i - 1 + mode) % 3
                    order = VARIANTS[start:] + VARIANTS[:start] if i else ["audit"]
                    for name in order:
                        row = run(out, cores, case, rounds, mode, name, i)
                        if row[8] != states.setdefault((rounds, case[2]), row[8]):
                            raise RuntimeError("State mismatch across variants or cases")
                        if i:
                            w.writerow(row)
                            log.flush()
            print(case, "passed", flush=True)
    (out / "summary.tsv").write_text(summarize(out / "runs.tsv", measure=args.measure))
    print((out / "summary.tsv").read_text(), end="")


if __name__ == "__main__":
    main()
