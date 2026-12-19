# Offline analysis times

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact) | [Timing table](analysis-times.tsv)

The six programs have seven analysis inputs, including Data Traffic S and W.

- **Symbolic execution (SE).** The original logs show 18–335 s for five inputs and 3,995 s for Data Traffic S. Data Traffic W reached the 28,800 s limit and retained the strategies found so far.
- **Static analysis (SA).** Mean times range from 138 to 625 ms. Five runs per input on the same server measured SVF analysis, reporting and strategy extraction from archived bitcode. All 35 runs reproduced the archived reports and strategies byte for byte.

Check the archived records and recompute the SA means and sample standard deviations:

```bash
docker run --rm mpisoartifact/mpiso-artifact:v3 verify-data
```
