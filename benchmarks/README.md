# Benchmark sources

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact)

Petal and MPI-SO transform the same blocking input. For the four programs originally written with nonblocking calls, `manual` is the original and `blocking` is its blocking counterpart.

## Using Docker

Compile the four bundled programs with MPICH on x86-64 Linux:

```bash
mkdir -p runs
docker run --rm --user "$(id -u):$(id -g)" --shm-size=1g \
  -v "$PWD/runs:/results" mpisoartifact/mpiso-artifact:v3 build-benchmarks
```

Find the binaries in `runs/native-*/build/`. Replace `build-benchmarks` with:

- `build-benchmarks all` to download and compile Congrad and Parallel Heat as well.
- `from-source prace` to analyze PRACE Heat, generate Petal and MPI-SO variants and run [RQ1 and RQ2](../README.md#reproducing-rq1-and-rq2-from-benchmark-sources) in SimGrid.

| Application | Sources | Input or build options |
| --- | --- | --- |
| [Adept Stencil](https://github.com/EPCCed/adept-kernel-mpi) | [Manual](adept/manual/) and [blocking](adept/blocking/) | Double precision, five-point stencil. Arguments: grid size and repetitions. |
| [Congrad, Example 25](https://www.cse.iitd.ac.in/~dheerajb/MPI/Document/hos_cont.html) | `generated/congrad/test.c` | Reads `data/mdatcg.inp` and `data/vdatcg.inp` in the working directory. |
| [NAS Data Traffic](https://www.nas.nasa.gov/software/npb.html) | [DT](dt/) | The build creates class S and W headers separately. The SH graph uses 12 and 32 ranks, respectively. |
| [Parallel Heat](https://github.com/MohamadRachid/parallel-2d-heat-simulation) | `generated/parallel/{manual,blocking}/heat2d_mpi.c` | Arguments: rows, columns and steps. Grid CSV output is disabled in both variants. |
| [Poisson](https://people.sc.fsu.edu/~jburkardt/c_src/poisson_mpi/poisson_mpi.html) | [Manual](poisson/manual/) and [blocking](poisson/blocking/) | Arguments: grid size and convergence tolerance. |
| [PRACE Heat](https://repository.prace-ri.eu/git/CodeVault/training-material/parallel-programming/MPI/-/tree/master/heat-equation) | [Shared source](prace/prace_heat.c) | `PRACE_HEAT_BLOCKING=0` selects Manual; `1` selects blocking calls. Both versions pack columns into contiguous buffers and omit image and checkpoint I/O. |

## Obtaining the inputs

Docker fetches the two external inputs as needed. To prepare them locally, run `python3 -B restore.py` in `benchmarks/` with Python 3.10 or later. [restore.py](restore.py) checks the upstream files, applies [edits.json](edits.json) and verifies the resulting sources without overwriting local edits.

<details>
<summary>Offline inputs and local edits</summary>

For an offline build, place [congrad.c](https://www.cse.iitd.ac.in/~dheerajb/MPI/codes/day-3/c/congrad.c) and [heat2d_mpi.c](https://github.com/MohamadRachid/parallel-2d-heat-simulation/blob/e7da7187a4a8d41e78fa55cbb1129c7585fd5d7b/src/heat2d_mpi.c) in a directory named `upstream` and run `python3 -B restore.py --upstream upstream` instead.

From `benchmarks/`, mount your local tree to run Parallel Heat:

```bash
mkdir -p ../results
docker run --rm --network none --user "$(id -u):$(id -g)" \
  -v "$PWD:/benchmarks:ro" -v "$PWD/../results:/results" \
  mpisoartifact/mpiso-artifact:v3 from-source parallel
```

</details>

<details>
<summary>Native builds outside Docker</summary>

From `benchmarks/`, build with the MPI compiler wrapper specified by `MPICC` (default `mpicc`). Add `--bundled-only` to skip downloads.

```bash
MPICC=mpicc.mpich python3 -B build.py
mpiexec.mpich -n 4 build/prace-blocking 32 32 2
mpiexec.mpich -n 4 build/prace-manual 32 32 2
mpiexec.mpich -n 12 build/dt-s SH
```

For Congrad, copy a matrix and vector from the image. From `benchmarks/`:

```bash
mkdir -p build/data
docker run --rm --user "$(id -u):$(id -g)" \
  -v "$PWD/build/data:/results" mpisoartifact/mpiso-artifact:v3 \
  shell -c 'cp /opt/mpiso/reproduction/data/congrad-1024/*.inp /results/'
(cd build && mpiexec.mpich -n 16 ./congrad -s 1)
```

The `congrad-2048` directory in the image contains the other matrix size. The number of rows must be divisible by the process count.

</details>

## Source notices

Blocking exchanges are ordered to avoid cyclic waits. See the [Adept license](adept/LICENSE) and [notice](adept/NOTICE), [NAS permission notice](dt/dt.c), [Poisson license](poisson/LGPL-2.1) and [PRACE notice](prace/LICENSE.txt) and [license](prace/GPL-3). Congrad and Parallel Heat come from the upstream projects linked above.
