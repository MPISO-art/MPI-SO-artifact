# Bandwidth Contention in SimGrid

Under equal priority, MPI-SO ran faster on average than both Original and Petal in all 31 completed configurations. The geometric mean speedups were 1.2733x over Original and 1.2732x over Petal.

| Setting | Original / MPI-SO | Petal / MPI-SO | Lower mean than Original | Lower mean than Petal |
| --- | ---: | ---: | ---: | ---: |
| Submission | 1.2701x | 1.2525x | 31/31 | 30/31 |
| Equal priority | 1.2733x | 1.2732x | 31/31 | 31/31 |
| Lower penalty for new transfers | 1.2803x | 1.2700x | 31/31 | 31/31 |

## Settings

A lower penalty gives a transfer more weight when sharing a bottleneck. For example, we observed a default penalty of 0.00001955 in the simulated network. The setting used in the paper raised this value to 0.1. The `priority` setting instead multiplies the default by 0.1.

- `submission`: Assign 0.1 to the first enabled variable of each constraint in the max-min solver. The assignment can persist across solves and is not restricted to contended links.
- `equal`: Remove this assignment and retain SimGrid's default allocation without any preference based on when a transfer was enabled.
- `priority`: On each network link shared by at least two active transfers, select the most recently enabled transfer. Multiply its default penalty by 0.1 once per solve, even if several links select the same transfer. Restore the penalty afterwards. CPU constraints keep their default settings.

SimGrid applies these policies to individual transfers. Comparing `equal` with `priority` isolates the preference for new transfers.

## Data and calculation

- [Times and speedups](rq2-contention-three-policies.tsv): each of the 93 rows covers one configuration and policy. Each measured variant has five simulated times in seconds, their arithmetic mean and their sample standard deviation. Manual was measured for 24 configurations under `submission`. Blank cells indicate unmeasured variants.
- [Geometric means](rq2-contention-three-geomeans.tsv): each speedup divides the mean time of Original or Petal by that of MPI-SO under the same policy. The overall geometric mean gives each configuration equal weight.

All three settings use the same application binaries, inputs, process counts, 128-host platform and SMPI host speed (6.643 Gflop/s). Congrad 2048 with 64 ranks exceeded the simulation time limit in the original evaluation, leaving 31 configurations for comparison. Each additional setting contributes 465 measurements (31 configurations, three variants, five repetitions). All outputs matched the reference.

For Congrad, switching from `equal` to `priority` increased simulated time by 14.14% for Original, 15.13% for Petal and 8.54% for MPI-SO (geometric means of time ratios across five configurations). MPI-SO's speedup over Original rose from 1.0973x to 1.1539x because Original slowed down more.

## Replay

Run the following commands in Bash from the repository root. The [two-rank test](probe.c) posts one, two and three staggered transfers of 4 MB each. It reports the number of transfers, the zero-based request index and the completion time in seconds. With three transfers, the receiver observes indices 0, 1, 2 under equal priority and 2, 1, 0 with the lower penalty. A single transfer takes the same time under all three policies.

```bash
image=mpisoartifact/mpiso-artifact:v3
mkdir -p runs
for policy in submission equal priority; do
    docker run --rm -e MPISO_POLICY="$policy" "$image" policy-check
done
```

For a short application test, run Data Traffic S once per policy. Check the library checksum in each `settings.tsv` file against the output of `policy-check`.

```bash
for policy in submission equal priority; do
    docker run --rm --user "$(id -u):$(id -g)" -v "$PWD/runs:/results" \
        -e MPISO_CONTENTION=1 -e MPISO_POLICY="$policy" \
        "$image" run dt-s S-SH-np12 1
done
column -t -s $'\t' runs/contention-run-dt-s-*/summary-rq2.tsv
```

To run all 31 configurations, replace `run dt-s S-SH-np12 1` with `full` in the loop. This schedules 465 launches per setting and may take several days. `MPISO_CONTENTION=1` selects the common subset and omits Manual. Without this option, `full` includes Manual where available and attempts Congrad 2048 with 64 ranks. The choice of `MPISO_POLICY` is independent of this subset. The default is `submission`.

The [SimGrid patches](simgrid/) document the three settings. For reference data alone, run `sha256sum -c SHA256SUMS` in this directory or `python3 -B verify.py` from the repository root.

In the simulation logs, `[ker_platform/ERROR] Network_SMPI` prints the selected network model at startup. The archived build uses the error logging channel for this diagnostic. Check the exit status and output comparison in `runs.tsv` to determine whether a run succeeded.
