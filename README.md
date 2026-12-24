# Causal association of mitochondrial MRPL43 with gestational diabetes mellitus: insights from genetic evidence and in silico gene perturbation

**Authors:** Fengfu Luo; Dong He

This repository contains reproducible R and command-line workflows for the
genetic, transcriptomic, and in silico perturbation analyses of mitochondrial
MRPL43 in gestational diabetes mellitus (GDM). The workflow integrates FinnGen
Release 12, IEU OpenGWAS, a validation GDM genome-wide association study,
GSE212309 single-cell RNA sequencing data, MitoCarta3.0, and AstraZeneca PheWAS
Portal exports.

## Analysis modules

| Directory | Analysis |
| --- | --- |
| `code/01_smr/` | FinnGen R12 formatting, SMR/HEIDI, filtering, and genome-wide plots |
| `code/02_colocalization/` | eQTL-GDM colocalization with `coloc` |
| `code/03_two_sample_mr/` | Instrument extraction, forward and reverse MR, and forest plot |
| `code/04_mr_validation/` | Independent-outcome MR validation with GCST90841457 |
| `code/05_phewas/` | Visualization of MRPL43 PheWAS Portal exports |
| `code/06_cell_annotation/` | GSE212309 quality control, clustering, Harmony, and SingleR annotation |
| `code/07_cellchat/` | CellChat comparison between GDM and control samples |
| `code/08_aucell/` | MitoCarta3.0 AUCell scoring and group comparisons |
| `code/09_virtual_knockout/` | MRPL43 virtual knockout and GO/KEGG enrichment |
| `code/10_virtual_overexpression/` | MRPL43 virtual overexpression |
| `data/manifests/` | Public FinnGen manifest used to retrieve sample sizes |
| `docs/` | Data sources, expected files, and software versions |
| `environment/` | R dependency installation script |
| `tests/` | R syntax checks used by the GitHub Actions workflow |

## Data sources

Raw and large input datasets are not redistributed here. The accession numbers,
URLs, sample sizes, expected filenames, and local placement are documented in
[`docs/data_sources.md`](docs/data_sources.md).

Principal inputs:

- FinnGen Release 12 `finngen_R12_GEST_DIABETES`: 18,581 GDM cases and 263,483 controls.
- GWAS Catalog `GCST90841457`: validation GDM GWAS with 29,640 cases and 736,610 controls.
- IEU OpenGWAS cis-eQTL datasets for MRPL33, MRPL43, SUPV3L1, and TWNK.
- GEO `GSE212309`: single-cell RNA sequencing from 4 GDM cases and 3 healthy controls.
- MitoCarta3.0: 1,136 mitochondrial-related genes.
- AstraZeneca PheWAS Portal: gene-level MRPL43 binary and continuous trait exports.
- 1000 Genomes EUR reference panel for linkage-disequilibrium operations.

## Software

The reported analysis environment and package versions are listed in
[`docs/software_versions.md`](docs/software_versions.md). R dependencies can be
installed with:

```bash
Rscript environment/install_dependencies.R
```

SMR 1.3.1, PLINK, and the 1000 Genomes EUR reference panel are external tools
and are not bundled. Install each from its official distribution and keep local
executables in ignored directories such as `tools/` and `1000G.EUR/`.

## Running the workflow

Run each module from a directory containing its required inputs, or set the
environment variables described below. On Windows PowerShell, set an
environment variable with `$env:NAME = "value"`. On Unix-like systems, use
`export NAME="value"`.

### 1. SMR and HEIDI

Place `finngen_R12_GEST_DIABETES.gz`, `finngen_R12_manifest.tsv`, the SMR
executable, the eQTLGen reference files, and `1000G_EUR` data in the working
directory.

```bash
cd code/01_smr
Rscript 01_prepare_finngen_gwas.R
# Run the command in 02_run_smr.command.txt with local executable paths.
Rscript 03_filter_smr_results.R
Rscript 04_plot_smr_results.R
```

### 2. Colocalization

```bash
cd code/02_colocalization
FINNGEN_GWAS=/path/to/finngen_R12_GEST_DIABETES.gz \
FINNGEN_MANIFEST=/path/to/finngen_R12_manifest.tsv \
IEU_REFERENCE=/path/to/IEU.refer.txt \
Rscript colocalization.R
```

The working directory must contain the cis-eQTL VCF files as `<dataset-id>.vcf.gz`.

### 3. Two-sample MR

```bash
cd code/03_two_sample_mr
Rscript 01_prepare_exposure_data.R
Rscript 02_run_two_sample_mr.R
Rscript 03_plot_forest.R

# Reverse MR
PLINK_BIN=/path/to/plink \
LD_REF_BFILE=/path/to/1000G_EUR \
Rscript 04_reverse_mr.R
```

### 4. Independent-outcome MR validation

```bash
cd code/04_mr_validation
MR_VALIDATION_EXPOSURE=../03_two_sample_mr/exposure.F10.csv \
MR_VALIDATION_OUTCOME=/path/to/GCST90841457.h.tsv.gz \
Rscript mr_validation.R
```

### 5. PheWAS

```bash
cd code/05_phewas
Rscript plot_phewas.R
```

The directory must contain the ASTRAZENECA PheWAS Portal binary and continuous
exports matching the patterns listed in `docs/data_sources.md`.

### 6. Single-cell annotation

```bash
export SCRNA_DATA_DIR=/path/to/GSE212309/10x_samples
cd code/06_cell_annotation
Rscript cell_annotation.R
```

The output `seurat_obj.rds` contains the `batch`, `group`, and `SingleR_labels`
metadata fields used by the downstream modules.

### 7. CellChat

```bash
cd ../07_cellchat
SEURAT_OBJECT=../06_cell_annotation/seurat_obj.rds \
Rscript cellchat_analysis.R
```

### 8. AUCell

```bash
cd ../08_aucell
SEURAT_OBJECT=../06_cell_annotation/seurat_obj.rds \
MITO_GENE_SET=/path/to/Mito-RGs.csv \
Rscript aucell_scoring.R
```

### 9. Virtual knockout and enrichment

```bash
cd ../09_virtual_knockout
SEURAT_OBJECT=../06_cell_annotation/seurat_obj.rds \
Rscript virtual_knockout.R
Rscript enrichment_analysis.R
```

### 10. Virtual overexpression

```bash
cd ../10_virtual_overexpression
SEURAT_OBJECT=../06_cell_annotation/seurat_obj.rds \
Rscript virtual_overexpression.R
```

## Outputs

Scripts write intermediate tables, figures, RDS objects, and `sessionInfo()`
files to the current working directory or module-specific output directories.
Generated files, downloaded datasets, local executables, reference panels, and
credentials are intentionally excluded by `.gitignore`.

## Verification

Parse all R source files without running the analyses:

```bash
Rscript tests/test_syntax.R
```

The same check runs in the GitHub Actions workflow under `.github/workflows/`.

## Citation

Citation metadata are provided in [`CITATION.cff`](CITATION.cff). The archived
version DOI is [10.5281/zenodo.25589286](https://doi.org/10.5281/zenodo.25589286).
The concept DOI for all versions is
[10.5281/zenodo.25589285](https://doi.org/10.5281/zenodo.25589285).

## License

The project code is released under the GNU General Public License v3.0 only
(`GPL-3.0-only`). Third-party packages, data resources, and executables retain
their original licenses and terms of use; see
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

## Contact

Please use the GitHub issue tracker for questions about running the code.
