# MPI-SO Artifact

MPI-SO converts blocking MPI calls to nonblocking operations so that
communication can overlap with independent computation.

[Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact) |
[Benchmark sources](benchmarks/) | [Paper results](results/reference/) |
[Supplementary experiments](results/)

## Quick Start

Run PRACE Heat on a 1024 × 1024 grid with 16 ranks using the prebuilt
benchmarks. On x86-64 Linux with Docker, paste this block into Bash.
No checkout, local MPI installation or compilation is needed.

```bash
mkdir -p results
mpiso() {
  docker run --rm --user "$(id -u):$(id -g)" --shm-size=1g \
    -v "$PWD/results:/results" mpisoartifact/mpiso-artifact:v3 "$@"
}
mpiso run prace 1024x1024-steps100-np16 1
latest=$(ls -dt results/run-prace-*/ | head -n 1)
column -t -s $'\t' "$latest/summary-rq2.tsv" 2>/dev/null || cat "$latest/summary-rq2.tsv"
```

The RQ2 table shows simulated execution times for Original, Petal, MPI-SO
and Manual. A speedup above 1 means a shorter run than Original. This example
runs once; the paper reports five repetitions.

The `mpiso` shortcut saves results under `./results/`. Use it in the same
Bash session for the examples below. To inspect the [archived RQ1 and RQ2
results](results/reference/) without running another simulation, use `mpiso reference`.

## Running RQ2 with Prebuilt Benchmarks

Choose one command to rerun the SMPI simulations without analysis,
compilation or RQ1 profiling.

| Goal | Command |
| --- | --- |
| List available configurations | `mpiso list` |
| Run Poisson 1024 on 32 ranks once (4–8 min) | `mpiso quick` |
| Run Poisson 1024 on 16 ranks five times | `mpiso run poisson n1024-np16 5` |
| Run all six Adept configurations five times | `mpiso program adept 5` |
| Run all 32 configurations five times (2–3 days) | `mpiso full` |

<details>
<summary>View mean times, standard deviations and speedups</summary>

```bash
latest=$(ls -dt results/{quick,run,program,full}-*/ 2>/dev/null | head -n 1)
column -t -s $'\t' "$latest/summary-rq2.tsv"
```

Individual measurements are in `runs.tsv`.

</details>

The network setting defaults to the one used in the paper. See
[bandwidth contention](results/link-contention/) for the other two settings.

## Reproducing RQ1 and RQ2 from Benchmark Sources

**Optional.** Use this workflow to regenerate the optimized programs and
measure the overlapping windows. The PRACE Heat example takes a few minutes.
**Allow several days for all 32 configurations**: the simulations alone can
take two to three days, and symbolic execution for Data Traffic W can take
another eight hours. See [runtime estimates](#requirements-and-runtime).

The Docker image includes prebuilt MPI-SO and SVF tools. For each analysis
input, `from-source` compiles the benchmark C code, runs static analysis
and symbolic execution, and builds the SMPI executables. It reuses them
across RQ2 configurations, then profiles one representative configuration
per input for RQ1.

| Goal | Command |
| --- | --- |
| Rebuild and run the quick start configuration once | `mpiso from-source prace` |
| Run all six Adept configurations five times | `mpiso from-source adept 5 --full` |
| Run all 32 configurations five times | `mpiso from-source all 5 --full` |

For PRACE Heat, look for **8 communication calls and 9,600 instances** in
the RQ1 table. MPI-SO exposes about 11 million instructions per window,
compared with zero for Petal. The terminal also prints the RQ2 table.

Programs: `adept`, `parallel`, `prace`, `congrad`, `poisson`, `dt-s`, `dt-w`.
Congrad and Parallel Heat download two upstream files. For offline runs or
local edits, see [benchmark inputs](benchmarks/#obtaining-the-inputs).

<details>
<summary>View the saved TSV files</summary>

```bash
latest=$(ls -dt results/source-????????/ | head -n 1)
column -t -s $'\t' "$latest/summary/suite-summary-rq1-dynamic-5run-programs.tsv"
column -t -s $'\t' "$latest/summary/suite-summary-rq2-5run-means.tsv"
```

</details>

## Native MPI Comparison

This [two-rank experiment](results/dynamic-probe/) measures wall-clock time
under MPICH for blocking MPI, MPI-SO and a dynamic prototype that uses page
protection and a communication thread. It requires six available logical CPUs
and 4 KiB pages.

| Goal | Command |
| --- | --- |
| Build from C and try all 12 settings | `mpiso from-source ping` |
| Run five repetitions per variant and setting (180 measurements) | `mpiso from-source ping --measure` |

The command prints the comparison and saves `native/summary.tsv` under
`results/ping-*/`. To reuse the archived LLVM modules, run `mpiso dynamic`.

## Requirements and Runtime

The image includes Ubuntu 22.04, LLVM/Clang 15 and SimGrid 4.0
(`smpi/host-speed=6.643Gf`). For a short run, allow 4 CPU threads, 8 GiB RAM
and a few GiB of disk. For the full suite, we recommend 16 CPU threads,
32 GiB RAM and at least 20 GiB of disk for replay, with extra space for
bitcode and traces when rebuilding.

Allow **two to three days** for a full RQ2 replay. SMPI simulates all ranks
on the host, so wall time can far exceed the simulated time. Rebuilding
from source adds the analysis and profiling stages.

<details>
<summary>Approximate wall times on the reference server</summary>

| Program | MPI-SO symbolic execution | One SMPI variant run | Notes |
| --- | ---: | ---: | --- |
| Adept Stencil | about 48 s | less than 1 s to 4 s | Six runtime configurations |
| Parallel Heat | about 36 s | 1-6 s | Six runtime configurations |
| PRACE Heat | about 18 s | 2-9 s | Six runtime configurations |
| Congrad | about 18 s | 42 s-27 min | 2048/NP64 may reach the 6 h limit |
| Poisson | about 5 min 35 s | 56 s-14 min | Six runtime configurations |
| Data Traffic S | about 1 h 7 min | less than 1 s | One runtime configuration |
| Data Traffic W | 8 h timeout | less than 1 s | Strategies found before timeout are retained |

</details>

Each SMPI launch has a six-hour limit. Both full runs attempt Congrad
2048/64, which timed out in the paper. A timeout stops the remaining
repetitions of the affected run and leaves the completed results on disk.

## Evaluation Results

We evaluate six programs: Congrad, Data Traffic, Poisson, Adept Stencil,
Parallel Heat, and PRACE Heat. Data Traffic contributes separate S and W
configurations. Petal is our implementation of the static baseline using SVF.
Original is the unoptimized program used to calculate end-to-end speedup, while
Manual denotes the original hand-written nonblocking implementation when available.

Each completed runtime configuration is simulated five times with SimGrid/SMPI.
Speedup is the ratio of the Original mean time to the corresponding variant's
mean time. RQ1 values are weighted by the number of executed request instances.

### RQ1: Overlapping Windows

Each RQ1 row summarizes five profiling runs of one representative configuration
drawn from the corresponding program's RQ2 runtime configurations.

The first table reports mean instructions per window. MPI-SO exposes more
instructions than Petal in all seven configurations. For PRACE Heat, Petal's
mean is zero, so the ratio is undefined. The second table reports times in
microseconds. Estimated window speedups over Petal range from 1.014x to 1.385x.

![RQ1 instruction windows](fig/rq1-instruction-windows.png)

![RQ1 window times](fig/rq1-window-times.png)

### RQ2: End-to-End Performance

The evaluation contains 32 runtime configurations. Thirty-one complete with
five valid repetitions; Congrad 2048/NP64 reaches the documented host-side SMPI
timeout. MPI-SO improves all 31 completed configurations over Original, with
speedups from 1.017x to 6.430x, and outperforms Petal in 30 of them. Among the
24 configurations with a Manual implementation, MPI-SO is faster in 16.

Petal is slightly faster on the 2048 × 2048 Parallel Heat grid with 64 ranks.
Manual is fastest in all six PRACE Heat configurations. It completes each
halo exchange with one `MPI_Waitall`. MPI-SO waits for individual requests,
which can defer some waits but adds overhead when requests complete together.

![RQ2 end-to-end performance](fig/rq2-end-to-end.png)

## Benchmark Sources and Compilation

Use the [benchmark guide](benchmarks/) to inspect inputs, compile with MPICH
or run a modified source tree. These commands use the shortcut above:

```bash
mpiso sources
mpiso build-benchmarks              # Native builds of the four bundled programs
mpiso build-benchmarks all          # Include Congrad and Parallel Heat
```

## Running MPI-SO

```bash
mpiso tool --help
mpiso analyze-ping                  # Transform the supplied Ping-Pong bitcode
```

## Packaged Reference Data

[Paper tables](results/reference/) include individual runs, means, standard
deviations and per-call windows. Supplementary data cover
[analysis cost](results/analysis-times/), [strategy use and code size](results/strategies/),
[bandwidth contention](results/link-contention/) and the [MPICH comparison](results/dynamic-probe/).
