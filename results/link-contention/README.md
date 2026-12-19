# Bandwidth contention in SimGrid

We compare three ways of sharing bandwidth across 31 application configurations.

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact) | [Times and standard deviations](rq2-contention-three-policies.tsv) | [Speedups by program](rq2-contention-three-geomeans.tsv)

## Results

Under equal priority, MPI-SO had the lowest mean time among Original, Petal and MPI-SO in every configuration. Speedups are geometric means of ratios within each policy.

| Setting | Original / MPI-SO | Petal / MPI-SO | Lower mean than Original | Lower mean than Petal |
| --- | ---: | ---: | ---: | ---: |
| Submission | 1.2701x | 1.2525x | 31/31 | 30/31 |
| Equal priority | 1.2733x | 1.2732x | 31/31 | 31/31 |
| Lower penalty for new transfers | 1.2803x | 1.2700x | 31/31 | 31/31 |

A lower penalty gives a transfer more bandwidth at a bottleneck. The paper's setting assigned 0.1 directly, raising an observed default of 0.00001955. The third setting multiplies the default by 0.1 instead.

## Reproduction

Run Data Traffic S once per policy with Docker on x86-64 Linux:

```bash
mkdir -p runs
for policy in submission equal priority; do
    docker run --rm --user "$(id -u):$(id -g)" --shm-size=1g \
        -v "$PWD/runs:/results" -e MPISO_CONTENTION=1 -e MPISO_POLICY="$policy" \
        mpisoartifact/mpiso-artifact:v3 run dt-s S-SH-np12 1
done
cat runs/contention-run-dt-s-*/summary-rq2.tsv
```

For all 31 configurations, replace `run dt-s S-SH-np12 1` with `full`. Allow several days: each policy runs three variants five times per configuration (465 launches). To check the archived results immediately:

```bash
docker run --rm mpisoartifact/mpiso-artifact:v3 verify-data
```

<details>
<summary>Policy definitions and two-rank test</summary>

- `submission` sets the penalty of the first enabled variable in each solver constraint to 0.1. The assignment can persist across solves.
- `equal` uses SimGrid's default allocation.
- `priority` multiplies the newest transfer's penalty on each shared network link by 0.1 for one solve. Each selected transfer gets the factor once across its route.

The [two-rank test](probe.c) staggers three 4 MB transfers. Completion order changes from 0, 1, 2 under `equal` to 2, 1, 0 under `priority`. See the [SimGrid patches](simgrid/).

```bash
for policy in submission equal priority; do
    docker run --rm -e MPISO_POLICY="$policy" mpisoartifact/mpiso-artifact:v3 policy-check
done
```

</details>

<details>
<summary>Reading the timing table</summary>

All policies use the same binaries, inputs, process counts, 128-host platform and SMPI host speed (6.643 Gflop/s). `MPISO_CONTENTION=1` omits Manual and Congrad 2048 with 64 ranks, which timed out in the original evaluation. The table also reports Manual for 24 configurations under `submission`.

Each row gives five simulated times in seconds, their mean and sample standard deviation. For the paper's results, select `policy=submission`. Each configuration has equal weight in the geometric mean.

Across five Congrad configurations, moving from `equal` to `priority` increased simulated time by 14.14% for Original, 15.13% for Petal and 8.54% for MPI-SO (geometric means of time ratios). MPI-SO's speedup over Original rose from 1.0973x to 1.1539x because Original slowed down more.

The startup message `[ker_platform/ERROR] Network_SMPI` identifies the network model. Check `runs.tsv` for exit status and output matches.

</details>
