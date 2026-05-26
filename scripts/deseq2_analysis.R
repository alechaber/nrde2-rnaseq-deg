# Differential expression analysis of NRDE2 knockdown vs. control
# in MDA-MB-231 breast cancer cells.
# Input: Salmon quant.sf files produced by nf-core/rnaseq.
# Output: DESeq2 results table + diagnostic plots.

library(tximport)
library(DESeq2)
library(ggplot2)

# Point these at your nf-core/rnaseq Salmon output directory.
salmon_dir <- "results/salmon"

samples <- c("control1", "control2", "control3",
             "treated1", "treated2", "treated3")

files <- file.path(salmon_dir, samples, "quant.sf")
names(files) <- samples

# tx2gene maps transcripts to genes; produced by the pipeline.
tx2gene <- read.table(file.path(salmon_dir, "tx2gene.tsv"),
                      header = FALSE, sep = "\t")

txi <- tximport(files, type = "salmon", tx2gene = tx2gene)

coldata <- data.frame(
    condition = factor(c("control", "control", "control",
                         "treated", "treated", "treated"),
                       levels = c("control", "treated")),
    row.names = samples
)

dds <- DESeqDataSetFromTximport(txi, colData = coldata, design = ~condition)
dds <- DESeq(dds)

# Wald test, treated vs. control, BH-adjusted, alpha = 0.05.
res <- results(dds, name = "condition_treated_vs_control", alpha = 0.05)

# apeglm shrinkage for stable effect-size estimates.
res_shrunk <- lfcShrink(dds, coef = "condition_treated_vs_control", type = "apeglm")

summary(res_shrunk, alpha = 0.05)

# Diagnostics
vsd <- vst(dds, blind = TRUE)
plotPCA(vsd, intgroup = "condition")          # PCA
plotMA(res_shrunk, ylim = c(-5, 5))           # MA plot
plotDispEsts(dds)                             # dispersion-by-mean

hist(res$pvalue[!is.na(res$pvalue)],
     breaks = 50,
     main = "Raw p-value histogram",
     xlab = "p-value",
     col = "lightblue")

write.csv(as.data.frame(res_shrunk), "DESeq2_results.csv")
