# Data Sources and Input Layout

All source datasets are public or access-controlled resources. Raw data are not
redistributed in this repository.

## GDM genome-wide association studies

### Primary outcome

- Dataset: `finngen_R12_GEST_DIABETES`
- Release: FinnGen Release 12
- Population: European ancestry
- Cases: 18,581
- Controls: 263,483
- Total sample size: 282,064
- Download: https://storage.googleapis.com/finngen-public-data-r12/summary_stats/release/finngen_R12_GEST_DIABETES.gz
- Manifest: https://storage.googleapis.com/finngen-public-data-r12/summary_stats/release/finngen_R12_manifest.tsv
- Expected local filename: `finngen_R12_GEST_DIABETES.gz`
- Expected manifest filename: `finngen_R12_manifest.tsv`

The manifest used to retrieve case and control counts is retained under
`data/manifests/finngen_R12_manifest.tsv`.

### Independent validation outcome

- Accession: `GCST90841457`
- Source: GWAS Catalog
- URL: https://www.ebi.ac.uk/gwas/studies/GCST90841457
- Population: European ancestry
- Cases: 29,640
- Controls: 736,610
- Total sample size: 766,250
- Expected local filename: `GCST90841457.h.tsv.gz`

The validation script expects columns named `rsid`, `beta`, `standard_error`,
`effect_allele`, `other_allele`, `p_value`, `effect_allele_frequency`, `n`,
`chromosome`, and `base_pair_location`.

## Cis-eQTL summary statistics

- Portal: IEU OpenGWAS (https://opengwas.io/)
- Population: European ancestry
- MRPL33: `eqtl-a-ENSG00000243147`
- MRPL43: `eqtl-a-ENSG00000055950`
- SUPV3L1: `eqtl-a-ENSG00000156502`
- TWNK: `eqtl-a-ENSG00000107815`
- Expected filenames: `<dataset-id>.vcf.gz` and reference metadata `IEU.refer.txt`

Access and authentication requirements are determined by IEU OpenGWAS and may
change. Follow the current download instructions for the portal.

## Single-cell transcriptomics

- Accession: `GSE212309`
- URL: https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE212309
- Tissue: umbilical cord blood mononuclear cells
- Samples: 4 GDM cases and 3 healthy controls
- Platform: 10x Genomics Chromium Single Cell 3' v2
- Expected input: one 10x Genomics sample directory per biological sample

Sample directory names must contain `GDM` for case samples so that the
annotation script can create the `group` metadata field. The same `group`
field is reused by CellChat, AUCell, and perturbation scripts.

## Mitochondrial-related genes

- Resource: MitoCarta3.0
- URL: https://www.broadinstitute.org/mitocarta/mitocarta30-inventory-mammalian-mitochondrial-proteins-and-pathways
- Genes used: 1,136 mitochondrial-related genes
- Expected AUCell input: single-column CSV named `Mito-RGs.csv`

## PheWAS

- Portal: AstraZeneca PheWAS Portal (https://azphewas.com/)
- Gene queried: MRPL43
- Significance threshold: `P < 2e-9`
- Expected binary export: `MRPL43_binary_*_PheWAS_Portal.csv`
- Expected continuous export: `MRPL43_cont_*_PheWAS_Portal.csv`

The plotting script expects the column names exported by the portal, including
`Phenotypic category`, `Phenotype`, `P value`, `Odds ratio`, and `Effect size`
where applicable.

## External reference data and tools

- SMR 1.3.1: https://yanglab.westlake.edu.cn/software/smr/
- PLINK: https://www.cog-genomics.org/plink/
- 1000 Genomes EUR PLINK reference panel used by SMR and MR LD clumping

Executables and reference panels are not stored in Git. Set local paths through
the documented environment variables or place them in ignored local directories.
