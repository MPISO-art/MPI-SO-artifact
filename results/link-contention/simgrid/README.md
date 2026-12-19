# SimGrid 4.0 changes

Start from SimGrid revision [3714440fcf](https://github.com/simgrid/simgrid/tree/3714440fcf). Apply [common.patch](common.patch) for the shared SMPI and network changes, then apply one solver patch to select the bandwidth policy. The separate option `network.modify-weights` remains disabled in all three builds.

- [submission.patch](submission.patch) sets an absolute penalty.
- [equal.patch](equal.patch) retains the upstream solver behavior.
- [priority.patch](priority.patch) temporarily scales penalties for newly enabled transfers on shared links.

The image includes the three shared libraries. To examine a source tree corresponding to one setting, run the following from this directory, using a fresh checkout for each setting:

```bash
policy=priority
git clone https://github.com/simgrid/simgrid.git simgrid-4.0
git -C simgrid-4.0 switch --detach 3714440fcf
patch -d simgrid-4.0 -p1 < common.patch
patch -d simgrid-4.0 -p1 < "$policy.patch"
```

The measured build used CMake and Ninja in Release mode, with SMPI, Fortran and compiler optimizations enabled and Python bindings disabled. Only the solver object was changed between the three libraries. The [SimGrid notices](COPYING) and [LGPL 2.1 license](LICENSE-LGPL-2.1) apply. The runtime also uses the Ubuntu 22.04 builds of [Graphviz](https://launchpad.net/ubuntu/+source/graphviz/2.42.2-6ubuntu0.1) libraries libcgraph and libcdt. Their notices are in `/opt/mpiso/simgrid/lib/Graphviz-COPYING` in the image.
