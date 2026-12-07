## Test datasets

This directory contains a small test dataset created from a control run containing BVDV2 and HVC-1 cell-culture controls. 

These datasets include:

| Barcode | Expected Agent |
| ------- | -------- |
| barcode1 | BVDV2 |
| barcode9 | BVDV2 |
| barcode33 | Mule Deer Herpes (HVC-1) |

These datasets were created using seqtk and subseting for 10000 reads. 

Because of the seqtk subsetting, it is expected that certain samples are 'Suspect' for expected targets. Additionally, more stringent demultiplexing filtering was applied to produce cleaner demonstration results.

These datasets are used as input when using the test profile:

```
nextflow run main.nf -profile test -resume 
```

This should take ~1-2 minutes to run to completion.

Expected output from test dataset:
| Sample | Target | RefSeq_Length | Consensus_Length | Reads_Aligned | Genome_Coverage | Conclusion | Blast_Hit | Blast_Bitscore | Blast_Evalue |
| ------- | -------- | ------- | -------- | ------- | -------- | ------- | ------- | ------- | ------- |
| ML2100ON_barcode1_demux.fastq | PV541660_BVDV2_OV853 | 12273 | 11332 | 108 | 99.72 | Yes | PV541660_BVDV2_OV853 | 11169 | 0 |
| ML2100ON_barcode9_demux.fastq | PV541660_BVDV2_OV853 | 12273 | 11656 | 320 | 303.91 | Yes | PV541660_BVDV2_OV853 | 11169 | 0 |
| ML2100ON_barcode33_demux.fastq | KY748207_Mule_deer_alphaherpesvirus_B_gene | 2820 | 2186 | 22 | 17.05| Suspect | KY748207_Mule_deer_alphaherpesvirus_B_gene | 1624 | 0 |

All samples detected the expected agent. 
- Again, because of the seqtk subsetting, it is expected that barcode33 is 'Suspect' for expected target (HVC-1). With the full dataset this barcode produces a Yes conclusion with 643 reads aligned and 551.34x genome coverage. 
