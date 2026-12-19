# Offline analysis times

The [timing table](analysis-times.tsv) reports offline analysis times for six programs. Data Traffic S and W use separate inputs, giving seven inputs in total.

- Symbolic execution (SE): elapsed seconds from the original analysis log for each input. Data Traffic W reached the 28,800 s limit. The transformation retained the strategies found before the timeout.
- Static analysis (SA): wall-clock milliseconds from five additional runs per input on the same server. Each run started with archived LLVM bitcode and included the SVF analysis, report generation and strategy extraction. The table gives the five measurements, their arithmetic mean and sample standard deviation.

The SA measurements exclude input compilation, symbolic execution, transformation, simulation and validation. All 35 reports and strategy files were byte-for-byte identical to their archived counterparts.
