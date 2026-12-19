# SimGrid 4.0 changes

[Quick Start](https://github.com/MPISO-art/MPI-SO-artifact#quick-start) | [Docker image](https://hub.docker.com/r/mpisoartifact/mpiso-artifact) | [Bandwidth contention results](../)

The image includes all three policies. Test one with three staggered transfers:

```bash
docker run --rm -e MPISO_POLICY=priority mpisoartifact/mpiso-artifact:v3 policy-check
```

- [submission.patch](submission.patch) sets an absolute penalty.
- [equal.patch](equal.patch) retains the upstream solver behavior.
- [priority.patch](priority.patch) temporarily scales penalties for newly enabled transfers on shared links.

<details>
<summary>Inspect the solver changes</summary>

Use a fresh [SimGrid checkout](https://github.com/simgrid/simgrid/tree/3714440fcf) for each policy. From this directory, apply [common.patch](common.patch) and one solver patch:

```bash
policy=priority
git clone https://github.com/simgrid/simgrid.git simgrid-4.0
git -C simgrid-4.0 switch --detach 3714440fcf
patch -d simgrid-4.0 -p1 < common.patch
patch -d simgrid-4.0 -p1 < "$policy.patch"
```

All builds use CMake and Ninja in Release mode with SMPI, Fortran and compiler optimizations enabled. Python bindings and `network.modify-weights` are disabled. Only the solver object differs.

</details>

The [SimGrid notices](COPYING) and [LGPL 2.1 license](LICENSE-LGPL-2.1) apply. The runtime also uses the Ubuntu 22.04 builds of [Graphviz](https://launchpad.net/ubuntu/+source/graphviz/2.42.2-6ubuntu0.1) libraries libcgraph and libcdt. Their notices are in `/opt/mpiso/simgrid/lib/Graphviz-COPYING` in the image.
