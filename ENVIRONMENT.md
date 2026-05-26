# Environment

## Pipeline (HPC)
- Nextflow 24.04.6
- nf-core/rnaseq 3.14.0 (run with `-profile singularity`)

Pipeline tool versions (managed automatically by nf-core via containers):
- FastQC 0.12.1
- TrimGalore 0.6.7 / Cutadapt 3.4
- Salmon 1.10.1
- MultiQC

## Downstream analysis (R)
- R 4.0.3
- Bioconductor packages:
  - DESeq2 1.28.0
  - tximport 1.12.0
  - apeglm (for LFC shrinkage)
- ggplot2

Install the R dependencies from Bioconductor:

```r
if (!requireNamespace("BiocManager", quietly = TRUE))
    install.packages("BiocManager")
BiocManager::install(c("DESeq2", "tximport", "apeglm"))
install.packages("ggplot2")
```
