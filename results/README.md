# Supplementary Results

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact)

SimGrid reports simulated time for the six applications. The two-rank MPICH comparison uses wall-clock time.

| Experiment | Data | Unit |
| --- | --- | --- |
| [Paper results](reference/) | [RQ1 windows](reference/suite-summary-rq1-dynamic-5run-windows.tsv) and [RQ2 configurations](reference/paper-rq2-configurations.tsv) | Instructions, times and ratios |
| [Offline analysis](analysis-times/) | [SE and SA times](analysis-times/analysis-times.tsv) for seven inputs | SE: seconds; SA: milliseconds |
| [Bandwidth Contention](link-contention/) | [Individual runs and standard deviations](link-contention/rq2-contention-three-policies.tsv) and [speedup summaries](link-contention/rq2-contention-three-geomeans.tsv) for 31 configurations | Simulated seconds; speedup ratios |
| [Native MPI comparison](dynamic-probe/) | [180 measurements](dynamic-probe/runs.tsv) and [12 comparisons](dynamic-probe/summary.tsv) with MPICH progress off and on | Seconds per run; milliseconds per round |
| [Strategy use and code size](strategies/) | [Executed waits](strategies/waits.tsv) and [static LLVM instructions](strategies/ir-size.tsv) | Counts and percentages |

Select `policy=submission` in the bandwidth contention table for the paper's RQ2 results. All three policies cover the same 31 completed configurations.

## Verification

Recompute the summary statistics from the archived measurements without running simulations:

```bash
docker run --rm mpisoartifact/mpiso-artifact:v3 verify-data
```

<details>
<summary>Verify a local checkout with Python 3.10 or later</summary>

From the repository root:

```bash
sha256sum --quiet -c SHA256SUMS
python3 -B verify.py
column -t -s $'\t' results/link-contention/rq2-contention-three-geomeans.tsv
```

</details>
