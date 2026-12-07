# ![tdunham19/CSU_ML_Respiratory_Panel](docs/images/CSU_ML_Nanopore_Pipeline_Subway_no_tsv.png)

[![Nextflow](https://img.shields.io/badge/Nextflow%20DSL2-=24.10.6-2B3B5C?logo=nextflow&logoColor=fff&style=flat-square&labelColor=0DC09D)](https://www.nextflow.io/)
[![Singularity](https://img.shields.io/badge/Singularity-%E2%89%A53.8.6-1d355c.svg?labelColor=9966ff)](https://sylabs.io/docs/)

# Colorado State University Molecular Loop Respiratory Pathogen Pipeline
The CSU_ML_Respiratory_Panel Nextflow pipeline is meant to analyze long read sequences produced by the 'CSU Molecular Loop Nanopore Workflow'. 
This workflow screens for 13 different respiratory pathogens covering 17 different gene targets. 

## Contents
- [CSU Molecular Loop Nanopore Workflow](#CSU-Molecular-Loop-Nanopore-Workflow)
- [Assay Targets](#Assay-Targets)
- [Pipeline Overview](#Pipeline-Overview)
- [Input Files](#Input-Files)
- [Output Files](#Output-Files)
- [Workflow Steps](#Workflow-Steps)
- [Running the Pipeline](#Running-the-Pipeline)
- [Test Pipeline](#Test-Pipeline)
- [Stopping and Resuming](#Stopping-and-Resuming)
- [Software Versions](#Software-Versions)
- [Dependencies](#Dependencies)
- [Troubleshooting](#Troubleshooting)

## CSU Molecular Loop Nanopore Workflow

- Step 1: [RNA Extraction with MagMax CORE kit](docs/CSU_Molecular_Loop_Nanopore_Workflow/RNA_Extraction/MagMAX_Core_KingFisher_Simple_Extraction_Protocol.xlsx) 

- Step 2: [Molecular Loop Multiplex Viral Target Capture Kit for Nanopore Technologies](docs/CSU_Molecular_Loop_Nanopore_Workflow/ML_Multiplex_Viral_Target_Capture_ONT_User_Guide_v1.1.pdf)
	- [Molecular Loop Index Primer Kit for Nanopore Technologies](docs/CSU_Molecular_Loop_Nanopore_Workflow/ML_Index_Primer_Kit_Nanopore_ML2100-ON_v1.pdf)

- Step 3: [SQK-LSK114 Nanopore Sequencing Protocol](docs/CSU_Molecular_Loop_Nanopore_Workflow/ligation-sequencing-amplicons-sqk-lsk114-document-document-GridION-24Sep2025.pdf)


## Assay Targets 
### CSU Custom Respiratory Pathogen Panel

1. Mycobacterium bovis 
	- Mycobacterium tuberculosis variant bovis chromosome RvD1Rv2031c
	- Mycobacterium bovis insertion element IS6110 DNA
2. While-tailed deer coronavirus
	- Spike protein CDS
	- ORF1a polyprotein CDS
3. Influenza D virus
	- Segment 5 NP Gene
	- Segment 4 HE gene
4. Deerpox virus
	- DNA polymerase CDS
	- Variola virus B22R-like protein CDS
5. Cervid alphaherpesvirus 4 (uracil-DNA glycosylase gene)
6. Mycoplasma bovis (uvrC gene)
7. Mule deer alphaherpesvirus (envelope glycoprotein B gene)
8. Deer Mastadenovirus B (DNA polymerase CDS)
9. Odocoileus adenovirus 1 (DNA polymerase CDS)
10. Type 2 ruminant rhadinovirus of mule deer (glycoprotein B and DNA polymerase genes)
11. Bovine viral diarrhea virus 2 (complete genome)
12. New Kent County Virus (complete genome)
13. Ovine herpesvirus 2 (glycoprotein B gene)

GenBank Accessions for each of the target sequences can be found here: [Assay Targets Metadata](docs/assay_targets_metadata.pdf)


## Pipeline Overview
The CSU_ML_Respiratory_Panel is a nextflow pipeline that will perform demultiplexing, trimming, alignment, and consensus generation of Nanopore sequence data generated using the [CSU Molecular Loop Nanopore Workflow](#CSU-Molecular-Loop-Nanopore-Workflow). 
- Demultiplexing is necessary in this workflow as there is no way to demultiplex the custom ML2100 indexes during Nanopore sequencing.
	- Demultiplexed files are filtered and only barcodes with 5 reads or more are kept for downstream analysis. 
	- If users want demultiplexing to be more or less stringent they can modify these settings in the nextflow.config file (params.min_demux_reads). 
	- One input *.fastq.gz should be used at a time unless unique ML2100 indexes are used across runs.
	- To reduce the chance of misclassification during demultiplexing, one barcode file containing ONLY THE USED/EXPECTED barcodes should be used. 
- Preprocessing via trimming of the Nanopore adapters (porechop), molecular loop UMIs (cutadapt), and molecular loop arms (cuadapt) is also necessary. Final trimmed reads are provided for any further analysis.
- Reference based alignment is performed against 17 different gene targets (See [Assay Targets](#Assay-Targets)) and consensus sequences are generated from each individual target alignments. 
	- The pipeline generates consensus sequences using the following thresholds: minimum quality score of 5, depth of 2, and frequency of 0.25. Users can modify these settings in the nextflow.config file (nanopore_min_qual, nanopore_min_depth, & nanopore_min_freq).
- BLASTN is used to query each consensus sequence against a BLAST database generated from the 17 different gene targets to validate the consensus. A custom reference database is used instead of the full NCBI nucleotide database to reduce storage and computational requirements. 


## Input Files
Nanopore long reads generated using the [CSU Molecular Loop Nanopore Workflow](#CSU-Molecular-Loop-Nanopore-Workflow)
- **IMPORTANT**
	- One input *.fastq.gz should be used at a time unless unique ML2100 indexes are used across runs. Demultiplexing cannot identify re-used barcodes across runs.
	- Input files must be contained in a directory where it is the ONLY *.fastq.gz (it is recommended to create a new directory for the input raw reads).

Barcode file containing ML2100 indexes that are used.
- **IMPORTANT**
	- To reduce the chance of misclassification during demultiplexing, one barcode file containing ONLY THE USED/EXPECTED barcodes should be used. 
	- The pipeline provides a file containing [all 96 barcodes](/barcode/ML_custom_sequences_withRC.fasta), the user can subset this based on the barcodes that were used. 


## Output Files
- quality_control
	- *.html containing NanoPlot reports (pre and post trimming)
- final_trimmed_reads
	- *.fastq.gz containing preprocessed reads (demultiplexed & trimmed adapters, UMIs, and arms)
- individual_references
	- *.fa containing individual reference sequences used for each gene target
- aligned_to_ref
	- *.bam containing reads aligned to each gene target (refseq)
- consensus_sequences
	- *.fa containing consensus sequence generated for each gene target
- blast
	- *.txt containing BLASTN alignment report
- final_summary.tsv
# ![tdunham19/CSU_ML_Respiratory_Panel](docs/images/CSU_ML_Nanopore_Pipelipeline_TSV_Output.png)


## Workflow Steps
1. Demultiplex reads into individual barcode files: Cutadapt
2. Quality assessment of demultiplexed input reads: NanoPlot
3. Trimming of Nanopore adapters: Porechop
4. Trimming of Molecular Loop UMIs and arms: Cutadapt
5. Quality assessment of trimmed reads: NanoPlot
6. Alignment against all gene targets (n=17): Minimap2
7. Filter out empty alignments & separate into one alignment per barcode and target: Samtools
8. Call consensus sequences for each individual target: ViralConsensus
9. Build a BLAST database from all gene targets (n=17): blast_makeblastdb
10. Query BLAST database with each consensus sequence: blast_blastn
11. Calculate genome coverage and collate results table: Samtools


## Running the Pipeline
1. Clone the pipeline from GitHub
```
git clone https://github.com/tdunham19/CSU_ML_Respiratory_Panel.git
```

2. Test the pipeline to ensure that it is working correctly: [Test Pipeline](#Test-Pipeline)

3. Set the required version of Nextflow (v24.10.6):
```
export NXF_VER=24.10.6
```

**Note:** When processing larger data files it is recommended to run the pipeline in the background through `screen`.

4. Run the pipeline: The user MUST specify which barcode file to use and where the input fastq files are located. The user has the option to specify the output directory.
```
nextflow run main.nf --fastq_dir --barcode --outdir
```


## Test Pipeline

To test if the pipeline is working properly the pipeline is provided with a [test file](/test/). 

The testing is successful if the pipeline completes all steps with no errors. Results are located in the /test/results/ directory.

Before testing, set Nextflow to the supported version (v24.10.6):
```
export NXF_VER=24.10.6
```
Run test profile:
```
nextflow run main.nf -profile test
```


## Stopping and Resuming 
- To stop the run
```
control(^) C
```

- To resume the run add the -resume option
```
nextflow run main.nf --fastq_dir --barcode --outdir -resume
```


## Software Versions
| Software  | Version |
| ------------- | ------------- |
| NanoPlot  | 1.48.0  |
| Porechop  | 0.2.4  |
| Cutadapt  | 5.2  |
| Minimap2  | 2.30-r1287  |
| Samtools  | 1.25  |
| Bamtools  |2.5.2  |
| ViralConsensus  | 0.0.6  |
| blast  | 2.17.0 |


## Dependencies
To run the pipeline the user will need to be working on a computer that has nextflow and singularity installed. It is recommended to install nextflow and singularity in a conda environment. 
- This pipeline requires Nextflow v24.10.6 [Installation - Nextflow Documentation](https://www.nextflow.io/docs/latest/install.html). 
- The pipeline requires singularity v3.8.6 or newer [Installation - conda-forge/singularity](https://anaconda.org/channels/conda-forge/packages/singularity/overview). 


## Troubleshooting
Potential issues and recommended solutions are detailed below. 

| Issue  | Solution | Description |
| ------------- | ------------- | ------------- |
| Missing or extra barcodes  | Increase `params.min_demux_reads` in the nextflow.config file | Forces the pipeline to require more reads within each barcode for downstream analysis |
| Unexpected or off-target sequences  | BLAST output against full nucleotide database [NCBI BLASTN](https://blast.ncbi.nlm.nih.gov/Blast.cgi?PROGRAM=blastn&PAGE_TYPE=BlastSearch&LINK_LOC=blasthome) | Querying against the full NCBI nucleotide database can help identify unexpected or off-target amplification products that are not represented in the assay target database |
| 'Suspect' detections | Inspect alignments and consensus sequences produced | Suspect detections may result from target homology, non-specific amplification, or PCR artifacts. Low read counts and limited genome coverage should be interpreted cautiously. Review alignment statistics and coverage metrics to assess confidence. Confirmation by a target-specific PCR assay is recommended | 