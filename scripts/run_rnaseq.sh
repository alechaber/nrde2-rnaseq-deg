#!/bin/bash
#SBATCH --nodes=1
#SBATCH --tasks-per-node=1
#SBATCH --cpus-per-task=4
#SBATCH --time=24:00:00
#SBATCH --mem=16GB
#SBATCH --job-name=nfcore_rnaseq
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=<your_email>
#SBATCH --account=<your_hpc_account>

module purge
module load nextflow/24.04.6

cd "$PROJECT_DIR"

# Runs the nf-core/rnaseq pipeline (v3.14.0) with Salmon pseudoalignment.
# Reference FASTA/GTF are Ensembl GRCh38, release 111.
# Adjust the paths below to point at your own working directory and reference files.

nextflow run nf-core/rnaseq \
    -revision 3.14.0 \
    -profile singularity \
    -params-file "$PROJECT_DIR/config/rnaseq.json" \
    -c "$PROJECT_DIR/config/rnaseq.config" \
    --input "$PROJECT_DIR/config/samplesheet.csv" \
    --outdir "$PROJECT_DIR/results" \
    --fasta "$REF_DIR/Homo_sapiens.GRCh38.dna_sm.primary_assembly.fa.gz" \
    --gtf "$REF_DIR/Homo_sapiens.GRCh38.111.gtf.gz" \
    --igenomes_ignore \
    -resume
