# Runtime comparison: MPI progress and page protection

This experiment compares blocking MPI, MPI-SO and a dynamic prototype on a single host running MPICH. We independently implemented two mechanisms from [CommMama](https://doi.org/10.1109/HPCC-SmartCity-DSS50907.2020.00097): page protection and a communication thread.

## What changes?

In [Ping-Pong](ping.c), each of two ranks sends once and receives once per round. After each call, it writes one byte **outside** the message, does independent work, then accesses the message. We move that byte from a separate page to the last page of the message without changing the work, payload or communication schedule. The no-work control uses the separate page and zero arithmetic iterations.

- **Original:** blocking send and receive.
- **MPI-SO:** the transformed program posts nonblocking operations and checks the wait guards after the independent work.
- **Dynamic prototype:** [runtime.c](runtime.c) intercepts blocking calls at link time. The application sees the buffer pages as read-only during sends and inaccessible during receives. A worker on each rank posts requests using a second mapping of the buffer and polls `PMPI_Test` for completion. A write elsewhere on the protected page can therefore block the application before computation begins. The prototype uses fixed peers and handles one outstanding contiguous `MPI_BYTE` request per rank.

We test all three variants with MPICH's internal progress thread off and on, keeping the CPU budget fixed. The dynamic prototype uses its own worker in both settings.

## Results

Times are means in milliseconds per round over five runs. The *Faults* column counts protection faults at the independent writes across both ranks in one run. The *Runs* column estimates how many runs MPI-SO needs to recover its offline cost relative to the dynamic prototype.

| Payload (nominal) | Layout | MPICH progress | Original | MPI-SO | Prototype | Faults | Runs |
|---|---|---|---:|---:|---:|---:|---:|
| 16 MiB | Separate page | Off | 8.148 | 8.145 | 4.873 | 0 | - |
| 16 MiB | Separate page | On | 10.023 | 4.935 | 6.889 | 0 | 45 |
| 16 MiB | Same page | Off | 8.200 | 8.225 | 8.390 | 512 | 528 |
| 16 MiB | Same page | On | 10.170 | 5.061 | 10.381 | 512 | 17 |
| 16 MiB | No work | Off | 4.627 | 4.581 | 4.926 | 0 | 253 |
| 16 MiB | No work | On | 6.489 | 6.503 | 6.926 | 0 | 206 |
| 64 KiB | Separate page | Off | 0.283 | 0.277 | 0.280 | 0 | 2135 |
| 64 KiB | Separate page | On | 0.308 | 0.287 | 0.288 | 0 | 4143 |
| 64 KiB | Same page | Off | 0.283 | 0.277 | 0.310 | 8,000 | 171 |
| 64 KiB | Same page | On | 0.315 | 0.286 | 0.344 | 8,000 | 96 |
| 64 KiB | No work | Off | 0.021 | 0.021 | 0.045 | 0 | 234 |
| 64 KiB | No work | On | 0.040 | 0.039 | 0.075 | 0 | 156 |

For 16 MiB messages with the write on a separate page, the prototype was fastest with MPICH progress off (4.873 ms per round). Enabling progress reduced MPI-SO's time from 8.145 to 4.935 ms. With progress enabled, moving the write onto the message page increased the prototype's time from 6.889 to 10.381 ms and MPI-SO's from 4.935 to 5.061 ms. With no work to overlap, enabling progress increased the time for all three variants at this message size.

[Raw timings](runs.tsv) contain 180 measurements. [Summary](summary.tsv) includes sample standard deviations, ratios of means and fault ranges. Each measurement takes the larger rank time including the final barrier, excluding initialization, 10 warm-up rounds and shutdown. We alternate the progress setting and rotate variant order within each case. Payloads are 64 bytes below the nominal size: 16,777,152 bytes (128 rounds; 1,072,000 arithmetic iterations per work segment) or 65,472 bytes (2,000 rounds; 80,000 iterations). The buffer is page-aligned. The independent write is at offset n+4096 or n for a message of n bytes. Four such writes per round account for 512 or 8,000 potential faults. Actual counts can vary if a transfer finishes before the write.

The archived code was generated once using two ranks, 64 bytes, two rounds, eight work iterations and offset zero. Offline analysis and transformation took **11.128356 s** in one run. This includes strategy extraction and checks but excludes input compilation, final verification, ABI adaptation and linking.

Let *s* be the prototype's mean time per run minus MPI-SO's, in seconds. For positive savings, `floor(11.128356 / s) + 1` gives the first run at which cumulative savings exceed the offline cost. A dash indicates zero or negative savings. With 16 MiB, progress on and same-page writes, MPI-SO saved 0.681 s per 128-round run, giving 17 runs. The calculation uses unrounded means.

## Verify and replay

Run from this directory. Checking the tables needs only Python 3 and standard Unix tools.

```sh
sha256sum -c SHA256SUMS
python3 -B summarize.py | diff -u summary.tsv -
```

The [Docker commands](../../README.md#native-mpi-comparison) build and run this experiment inside the image. Use `dynamic` for a short check or `dynamic --measure` for five repetitions. These commands use MPICH, independently of the image's SMPI network settings.

For native replay we used an Ubuntu 22.04 x86-64 VM on a Xeon Gold 6258R, 4 KiB pages, Python 3, Clang/LLVM 15 and MPICH 4.0 (ch4:ofi, with development headers). To run outside Docker, install mpicc.mpich, mpiexec.mpich, mpichversion, clang-15 and llvm-objcopy-15. Use six available logical CPUs and a new output directory for each run.

```sh
python3 -B replay.py check
python3 -B replay.py measurement --measure
python3 -B summarize.py measurement/runs.tsv
```

The default `--cores 0,1,4,2,3,5` assigns the main thread, MPICH helper and prototype worker for rank 0 and then rank 1. Supply a different list if required. [replay.py](replay.py) sets MPIR_CVAR_ASYNC_PROGRESS to 0 and 1 and requests MPI_THREAD_MULTIPLE in both cases. It verifies affinities, payload endpoints, computation state, prototype completions and an untimed MPI-SO request audit. Independent-write faults are counted in the timed prototype. The short check uses eight timed rounds per case and is not part of the reported means.

[original.ll](original.ll) and [mpiso.ll](mpiso.ll) contain the original and transformed workloads without debug information. Their MPI declarations use the Open MPI ABI. [async_abi.c](async_abi.c) adapts the predefined handles, request slots and unused statuses of this specific test to MPICH. Both progress settings use identical binaries. [`from-source ping`](../../README.md#native-mpi-comparison) regenerates both modules from C, checks them against the archived files, and runs the comparison. [`analyze-ping`](../../README.md#running-mpi-so) instead reuses the static analysis records and checks the transformation alone.
