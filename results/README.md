# Supplementary Results

The six application benchmarks report simulated time in SimGrid. The two-rank
comparison reports wall-clock time under MPICH.

| Experiment | Data | Unit |
| --- | --- | --- |
| [Paper results](reference/) | [RQ1 windows](reference/suite-summary-rq1-dynamic-5run-windows.tsv) and [RQ2 configurations](reference/paper-rq2-configurations.tsv) | Instructions, times and ratios |
| [Offline analysis](analysis-times/) | [SE and SA times](analysis-times/analysis-times.tsv) for seven inputs | SE: seconds; SA: milliseconds |
| [Bandwidth Contention](link-contention/) | [Individual runs and standard deviations](link-contention/rq2-contention-three-policies.tsv) and [speedup summaries](link-contention/rq2-contention-three-geomeans.tsv) for 31 configurations | Simulated seconds; speedup ratios |
| [Native MPI comparison](dynamic-probe/) | [180 measurements](dynamic-probe/runs.tsv) and [12 comparisons](dynamic-probe/summary.tsv) with MPICH progress off and on | Seconds per run; milliseconds per round |
| [Strategy use and code size](strategies/) | [Executed waits](strategies/waits.tsv) and [static LLVM instructions](strategies/ir-size.tsv) | Counts and percentages |

For the RQ2 results reported in the paper, select `submission` in the `policy`
column of the bandwidth contention table. The other two settings use the same
31 completed configurations. [The Docker image](../README.md#packaged-reference-data)
also provides the complete RQ1 tables and the RQ2 timeout record.

## Verification

Run from the repository root with Python 3.10 or later. No simulation is needed.

```bash
sha256sum --quiet -c SHA256SUMS
python3 -B verify.py
```

The first command checks the distributed files. The second recomputes the
statistics from the measurements. For example, to view the speedups by program:

```bash
column -t -s $'\t' results/link-contention/rq2-contention-three-geomeans.tsv
```
