# Reference measurements

The reference tables contain the measurements used for the paper. Running a new experiment writes to /results and leaves these tables unchanged.

- paper-rq2-configurations.tsv lists the 31 completed configurations and the reported timeout for Congrad 2048 with 64 ranks.
- suite-summary-rq2.tsv and suite-summary-rq2-comparisons.tsv contain individual observations. The five-run means, sample standard deviations and speedup ratios are in suite-summary-rq2-5run-means.tsv.
- suite-summary-rq1-dynamic-5run-programs.tsv and suite-summary-rq1-dynamic-5run-windows.tsv describe the profiled programs and individual communication sites. The program averages weight each site by its number of executed requests.
- suite-summary-pse-psa-coverage.tsv records coverage by repetition.

The default RQ2 speedup divides the mean Original time by the mean time of the variant. The simulator reports these times in seconds.
