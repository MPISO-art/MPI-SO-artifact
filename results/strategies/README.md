# Wait counts and code size

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact) | [Wait counts](waits.tsv) | [LLVM instruction counts](ir-size.tsv)

**Executed waits.** Across five runs of each of seven inputs, symbolic execution accounted for 2,227,730 waits (99.88%) and static analysis for 2,700 (0.12%). Each attributed wait has equal weight. The totals exclude `other`: 30 requests per run in Parallel Heat and 24 in PRACE Heat.

**Code size.** Static instruction counts grew by 9.27% to 121.25% (median 19.91%). LLVM 15's function properties analysis counts instructions in all defined functions, excluding profiling and debug instructions. Branch counts include conditional branches and switches. [RQ1](../reference/) measures executed instructions inside windows instead.

Recompute the wait shares and median code growth:

```bash
docker run --rm mpisoartifact/mpiso-artifact:v3 verify-data
```
