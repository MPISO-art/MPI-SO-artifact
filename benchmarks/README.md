# Benchmark sources

Petal and MPI-SO generate optimized variants from the same blocking input. Congrad and Data Traffic already use blocking calls. For the other four applications, `manual` denotes the original nonblocking implementation and `blocking` its blocking counterpart.

| Application | Sources | Input or build options |
| --- | --- | --- |
| [Adept Stencil](https://github.com/EPCCed/adept-kernel-mpi) | [Manual](adept/manual/) and [blocking](adept/blocking/) | Double precision, five-point stencil. Arguments: grid size and repetitions. |
| [Congrad, Example 25](https://www.cse.iitd.ac.in/~dheerajb/MPI/Document/hos_cont.html) | `generated/congrad/test.c` | Reads `data/mdatcg.inp` and `data/vdatcg.inp` in the working directory. |
| [NAS Data Traffic](https://www.nas.nasa.gov/software/npb.html) | [DT](dt/) | The build creates class S and W headers separately. The SH graph uses 12 and 32 ranks, respectively. |
| [Parallel Heat](https://github.com/MohamadRachid/parallel-2d-heat-simulation) | `generated/parallel/{manual,blocking}/heat2d_mpi.c` | Arguments: rows, columns and steps. Grid CSV output is disabled in both variants. |
| [Poisson](https://people.sc.fsu.edu/~jburkardt/c_src/poisson_mpi/poisson_mpi.html) | [Manual](poisson/manual/) and [blocking](poisson/blocking/) | Arguments: grid size and convergence tolerance. |
| [PRACE Heat](https://repository.prace-ri.eu/git/CodeVault/training-material/parallel-programming/MPI/-/tree/master/heat-equation) | [Shared source](prace/prace_heat.c) | `PRACE_HEAT_BLOCKING=0` selects Manual; `1` selects blocking calls. Both versions pack columns into contiguous buffers and omit image and checkpoint I/O. |

## Using Docker

Run `docker run --rm mpisoartifact/mpiso-artifact:v3 sources` to
list the inputs. The [container commands](../README.md#benchmark-sources-and-compilation)
compile the programs with MPICH and save the binaries on the host.
To generate the Petal and MPI-SO variants from these C inputs and measure
both RQ1 and RQ2, use [`from-source`](../README.md#reproducing-rq1-and-rq2-from-benchmark-sources).

## Obtaining the inputs

Four applications are included directly. For Congrad and Parallel Heat, run [restore.py](restore.py) from `benchmarks/` with Python 3.10 or later. It downloads the two upstream files, checks their SHA-256 digests, applies [edits.json](edits.json) and verifies the resulting sources. It preserves local edits.

```bash
python3 -B restore.py
```

For an offline build, place [congrad.c](https://www.cse.iitd.ac.in/~dheerajb/MPI/codes/day-3/c/congrad.c) and [heat2d_mpi.c](https://github.com/MohamadRachid/parallel-2d-heat-simulation/blob/e7da7187a4a8d41e78fa55cbb1129c7585fd5d7b/src/heat2d_mpi.c) in a directory named `upstream` and run `python3 -B restore.py --upstream upstream` instead. The Congrad changes include the input parser and suppression of the matrix dump. The reconstructed sources preserve statement locations; comments and line endings may differ.

To use your local sources in Docker, run this from `benchmarks/` after
restoring the inputs. Replace `parallel` with another program or `all 5 --full`.

```bash
mkdir -p ../results
docker run --rm --network none --user "$(id -u):$(id -g)" \
  -v "$PWD:/benchmarks:ro" -v "$PWD/../results:/results" \
  mpisoartifact/mpiso-artifact:v3 from-source parallel
```

## Native builds

Use MPICH to compile and test the benchmark inputs locally. For the Petal and MPI-SO transformations and SMPI measurements, use [`from-source`](../README.md#reproducing-rq1-and-rq2-from-benchmark-sources).

```bash
MPICC=mpicc.mpich python3 -B build.py
mpiexec.mpich -n 4 build/prace-blocking 32 32 2
mpiexec.mpich -n 4 build/prace-manual 32 32 2
mpiexec.mpich -n 12 build/dt-s SH
```

Set `MPICC` to the compiler wrapper for the MPI installation in use (default `mpicc`). Use the corresponding launcher. With `--bundled-only`, the build skips the two downloads and compiles only the four applications distributed directly. The two Adept builds use `-fcommon` for the signal flag declared in the original header.

For Congrad, copy a matrix and vector from the image. From `benchmarks/`:

```bash
mkdir -p build/data
docker run --rm --user "$(id -u):$(id -g)" \
  -v "$PWD/build/data:/results" mpisoartifact/mpiso-artifact:v3 \
  shell -c 'cp /opt/mpiso/reproduction/data/congrad-1024/*.inp /results/'
(cd build && mpiexec.mpich -n 16 ./congrad -s 1)
```

The `congrad-2048` directory in the image contains the other matrix size. The number of rows must be divisible by the process count.

## Source notices

The Adept driver selects the double precision kernel and accepts size and repetition arguments. The blocking variants of Adept, Poisson and Parallel Heat order neighboring exchanges to avoid cyclic waits. The [Adept license](adept/LICENSE) and [notice](adept/NOTICE), [NAS permission notice](dt/dt.c), [Poisson license](poisson/LGPL-2.1) and [PRACE notice](prace/LICENSE.txt) and [license](prace/GPL-3) accompany their respective sources. Congrad and Parallel Heat are obtained directly from their upstream projects.
