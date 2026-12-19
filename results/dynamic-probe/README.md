# MPI progress and page protection

## Results

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact) | [All 12 settings](summary.tsv) | [180 measurements](runs.tsv)

Two MPICH ranks run [Ping-Pong](ping.c) on one host. We independently implemented two mechanisms from [CommMama](https://doi.org/10.1109/HPCC-SmartCity-DSS50907.2020.00097) in our [dynamic prototype](runtime.c): page protection and a communication thread.

After each send or receive, a rank writes one byte **outside** the message, computes, then accesses the message. For 16 MiB messages with MPICH progress on, moving the write onto the message page triggered 512 protection faults per run. A fault can force the prototype to wait before computation. MPI-SO distinguishes byte ranges and waits after computation. With progress off and separate pages, the prototype was fastest.

**16 MiB messages.** Times are five-run means in ms/round. Faults are counted across both ranks per run.

| Page | MPICH progress | Original | MPI-SO | Prototype | Faults |
| --- | --- | ---: | ---: | ---: | ---: |
| Separate page | Off | 8.148 | 8.145 | 4.873 | 0 |
| Separate page | On | 10.023 | 4.935 | 6.889 | 0 |
| Same page | Off | 8.200 | 8.225 | 8.390 | 512 |
| Same page | On | 10.170 | 5.061 | 10.381 | 512 |

## Reproduction

Run all 12 settings on x86-64 Linux with six available logical CPUs and 4 KiB pages:

```bash
mkdir -p runs
docker run --rm --user "$(id -u):$(id -g)" --shm-size=1g \
  -v "$PWD/runs:/results" mpisoartifact/mpiso-artifact:v3 from-source ping
```

This rebuilds both LLVM modules, checks them against the archive and runs eight timed rounds per setting. Append `--measure` for five repetitions (180 measurements). See `runs/ping-*/native/summary.tsv`.

<details>
<summary>Timing, page layout and offline cost</summary>

Each rank sends and receives once per round. For a page-aligned message of `n` bytes, the independent write is at offset `n` (same page) or `n+4096` (separate). Four writes per round give 512 or 8,000 potential faults. The no-work control uses separate pages and zero iterations.

| Nominal size | Bytes | Timed rounds | Iterations per work segment |
| --- | ---: | ---: | ---: |
| 16 MiB | 16,777,152 | 128 | 1,072,000 |
| 64 KiB | 65,472 | 2,000 | 80,000 |

[Replay](replay.py) rotates variant order and alternates MPICH progress. Timing takes the slower rank, including the final barrier and excluding ten warm-up rounds. The prototype handles one contiguous request per rank. Its worker polls `PMPI_Test` in both modes.

Analysis and transformation took 11.128356 s (two ranks, 64 bytes, two rounds, eight iterations, offset zero). For positive savings of `s` seconds per run over the prototype, `floor(11.128356 / s) + 1` runs recover that cost. A dash in [the summary](summary.tsv) denotes no savings. With 16 MiB, progress on and same-page writes, MPI-SO saved 0.681 s per run, giving 17 runs.

</details>

<details>
<summary>Native build and data verification</summary>

From this directory, use Python 3, MPICH 4.0 with development headers, Clang and LLVM 15. The reference host was an Ubuntu 22.04 VM on a Xeon Gold 6258R.

```bash
python3 -B summarize.py | diff -u summary.tsv -
python3 -B replay.py check
python3 -B replay.py measurement --measure
```

[async_abi.c](async_abi.c) adapts the Open MPI declarations in [original.ll](original.ll) and [mpiso.ll](mpiso.ll) to MPICH. The default `--cores 0,1,4,2,3,5` assigns the main thread, MPICH helper and worker for rank 0, then rank 1. Override it on either command line as needed.

</details>
