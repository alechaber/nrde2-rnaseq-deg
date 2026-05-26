# RNA-seq Differential Expression: NRDE2 Knockdown in Breast Cancer

An end-to-end RNA-seq differential expression analysis examining the transcriptional effects of knocking down **NRDE2** in MDA-MB-231 breast cancer cells. Raw reads were processed with the [nf-core/rnaseq](https://nf-co.re/rnaseq) pipeline on an HPC cluster, and differential expression was analyzed in R with DESeq2.

NRDE2 is involved in nuclear RNA interference and transcriptional silencing, but its role in cancer is not well characterized. This analysis asks which genes change when NRDE2 is silenced, as a window into the pathways it regulates in breast cancer cells.

## Data

- **Source:** European Nucleotide Archive, study accession [PRJNA490376](https://www.ebi.ac.uk/ena/browser/view/PRJNA490376)
- **Design:** 6 single-end libraries, 3 control vs. 3 NRDE2 knockdown (RNAi), MDA-MB-231 cells, Illumina NextSeq
- **Reference:** GRCh38 primary assembly with gene annotation, Ensembl release 111

## Pipeline

```
FASTQ (ENA)
   │
   ▼
nf-core/rnaseq 3.14.0  ──  TrimGalore (trim)  ──  Salmon (pseudoalign + quantify, --gcBias)  ──  MultiQC (QC)
   │
   ▼
quant.sf  ──  tximport  ──  DESeq2 (Wald test, BH correction, apeglm shrinkage)
   │
   ▼
Differentially expressed genes + diagnostics
```

Read processing was run with nf-core/rnaseq v3.14.0 (Nextflow 24.04.6), using TrimGalore for adapter and quality trimming and Salmon v1.10.1 for mapping-based quantification with GC-bias correction. Alignment-based quantification was skipped. Transcript-level counts were imported into R with tximport and summarized to gene level for DESeq2.

## Key Results

- All 6 libraries quantified cleanly, with Salmon mapping rates of **90.9–93.1%**.
- DESeq2 identified **3,560 significantly differentially expressed genes** at FDR < 0.05: **1,909 upregulated** and **1,651 downregulated** in the knockdown.
- More genes went up than down after knockdown, consistent with NRDE2's known role in transcriptional silencing.
- Several top upregulated genes have established cancer links (MET, NRAS, JAG1, STMN1), suggesting NRDE2 may help restrain oncogenic expression programs in these cells.

### Sample mapping statistics

| Sample | Total Reads | Mapping Rate |
|--------|------------:|-------------:|
| control1 | 55,663,891 | 90.90% |
| control2 | 58,717,637 | 92.09% |
| control3 | 52,054,034 | 93.06% |
| treated1 | 53,290,204 | 92.39% |
| treated2 | 54,595,800 | 92.68% |
| treated3 | 42,975,036 | 92.66% |

### Top 10 differentially expressed genes

| Gene | Ensembl ID | log2FC | padj |
|------|-----------|-------:|-----:|
| BANF1 | ENSG00000175334 | 1.656 | 5.87e-132 |
| H3-3A | ENSG00000163041 | 1.664 | 1.35e-113 |
| PTPN1 | ENSG00000196396 | 1.149 | 3.69e-94 |
| MET | ENSG00000105976 | 1.568 | 4.73e-91 |
| CALU | ENSG00000128595 | 1.481 | 3.38e-90 |
| JAG1 | ENSG00000101384 | 1.311 | 1.42e-82 |
| VAMP7 | ENSG00000124333 | 1.483 | 1.98e-82 |
| STMN1 | ENSG00000117632 | 1.340 | 8.55e-77 |
| NRAS | ENSG00000213281 | 1.180 | 4.84e-64 |
| BOD1 | ENSG00000145919 | 1.285 | 4.62e-63 |

## Figures

**Principal component analysis.** PC1 (41% of variance) separates control from knockdown; the treated replicates spread along PC2 (22%), likely reflecting variation in knockdown efficiency.

![PCA plot](figures/pca_plot.png)

**MA plot (after apeglm shrinkage).** Significant genes span a range of expression levels; low-count genes are shrunk toward zero to reduce noise.

![MA plot](figures/ma_plot.png)

**Dispersion estimates.** Gene-wise dispersions scatter around the fitted trend and decrease with mean expression, a healthy fit for RNA-seq count data.

![Dispersion plot](figures/dispersion_plot.png)

**Raw p-value histogram.** A strong spike near zero indicates many truly differentially expressed genes. (DESeq2 filtered ~54% of genes as low-count.)

![P-value histogram](figures/pvalue_hist.png)

## Repository structure

```
.
├── README.md
├── ENVIRONMENT.md          # tool + R package versions and install notes
├── config/
│   ├── samplesheet.csv     # nf-core/rnaseq input samplesheet
│   ├── rnaseq.config       # Nextflow executor config (SLURM)
│   └── rnaseq.json         # pipeline parameters (Salmon, --gcBias, etc.)
├── scripts/
│   ├── download.sh         # fetch FASTQs from ENA (SLURM)
│   ├── run_rnaseq.sh       # launch nf-core/rnaseq (SLURM)
│   └── deseq2_analysis.R   # tximport + DESeq2 + diagnostic plots
└── figures/
    ├── pca_plot.png
    ├── ma_plot.png
    ├── dispersion_plot.png
    └── pvalue_hist.png
```

## Reproducing the analysis

1. **Download the reads** from ENA (`scripts/download.sh`) into your working directory.
2. **Get the reference** GRCh38 primary assembly FASTA and Ensembl release 111 GTF.
3. **Run the pipeline** with `scripts/run_rnaseq.sh`, pointing `--fasta` and `--gtf` at your reference files and the config files in `config/`.
4. **Run the analysis** with `scripts/deseq2_analysis.R` against the Salmon output in `results/salmon/`.

> Raw FASTQs, the reference genome, and pipeline output are intentionally excluded from version control (see `.gitignore`); they are large and publicly available from the sources above.

## Notes

This project began as a graduate NGS analysis course assignment and has been organized here as a standalone, reproducible workflow. The dataset is from Jiao et al. (2019), who characterized NRDE2 as an RNA splicing factor whose loss causes intron retention and genomic instability.
