# Reference measurements

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact)

- **RQ1.** [Program averages](suite-summary-rq1-dynamic-5run-programs.tsv) weight each [communication site](suite-summary-rq1-dynamic-5run-windows.tsv) by its executed requests. See [coverage by repetition](suite-summary-pse-psa-coverage.tsv).
- **RQ2.** [Configurations](paper-rq2-configurations.tsv) include 31 completed cases and the Congrad 2048/64 timeout. The [five-run table](suite-summary-rq2-5run-means.tsv) reports means and sample standard deviations in simulated seconds. Speedup divides the Original mean by the variant mean. See [individual runs](suite-summary-rq2.tsv) and [comparisons](suite-summary-rq2-comparisons.tsv).

Check the archived tables and print the RQ1 summary:

```bash
docker run --rm mpisoartifact/mpiso-artifact:v3 reference
```
