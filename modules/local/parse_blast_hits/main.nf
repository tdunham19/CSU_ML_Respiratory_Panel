process PARSE_BLAST_HITS {

    tag "$meta.id"
    label 'process_single'
    // label "no_publish"

    input:
    tuple val(meta), path(blast_report)

    output:
    tuple val(meta), path("${meta.id}_blast_hits.tsv"), emit: blast_hits

    script:
    """
    awk '
    BEGIN {
        OFS="\\t"
        print "Blast_Hit","Blast_Bitscore","Blast_Evalue"
    }

    /Sequences producing significant alignments:/ {
        getline
        getline

        while (NF >= 3) {
            evalue=\$NF
            bitscore=\$(NF-1)

            hit=\$1
            for(i=2;i<=NF-2;i++)
                hit=hit" "\$i

            print hit,bitscore,evalue

            getline
            if (NF == 0) break
        }
        exit
    }
    ' ${blast_report} > ${meta.id}_blast_hits.tsv
    """
}