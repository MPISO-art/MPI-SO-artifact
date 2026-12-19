# Wait counts and code size

[Wait counts](waits.tsv) come from five instrumented executions of each representative configuration. All 35 runs executed waits attributed to symbolic execution (SE). In 15 of those runs, waits attributed to static analysis (SA) also executed.

Across all runs, SE accounted for 2,227,730 waits (99.88%) and SA for 2,700 (0.12%). To reproduce the SE share, divide the sum of `se_waits` by the sum of `se_waits + sa_waits`. This gives each executed wait equal weight. The calculation excludes unattributed requests (`other`): 30 per run in Parallel Heat and 24 in PRACE Heat.

[Code size](ir-size.tsv) measures static LLVM instructions before and after transformation. We used LLVM 15's function properties analysis on all defined functions, excluding profiling and debug instructions. The branch columns count conditional branches and switches. Across the seven analysis inputs, instruction counts increased by 9.27% to 121.25%, with a median of 19.91%. RQ1 measures the instructions executed inside each window.
