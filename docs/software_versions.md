# Software Versions

The analysis used the following primary software versions:

| Software | Version |
| --- | --- |
| R | 4.4.3 |
| SMR | 1.3.1 |
| TwoSampleMR | 0.6.29 |
| coloc | 5.2.3 |
| Seurat | 5.2.1 |
| Harmony | 1.2.4 or later |
| SingleR | 2.8.0 |
| CellChat | 1.6.1 |
| AUCell | 1.28.0 |
| Nebulosa | 1.16.0 |
| scTenifoldKnk | 1.0.2 |
| scTenifoldNet | 1.3 |
| clusterProfiler | 4.14.6 |
| ggplot2 | 3.5.2 |
| dplyr | 1.1.4 |

Bioconductor package versions should match the Bioconductor release compatible
with the selected R version. `environment/install_dependencies.R` installs
dependencies from CRAN, Bioconductor, and GitHub. It is an installer rather
than a complete lockfile because the workflow spans several package ecosystems.

Long-running scripts write or can write an R `sessionInfo()` result so the exact
environment used for a rerun can be retained with its outputs.
