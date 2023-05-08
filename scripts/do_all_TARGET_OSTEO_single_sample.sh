#!/bin/bash

#  just submits $1 of the same job



for (( i=1; i<=$1; i++ )); do
    sbatch /home/moriarity_27289/chaco001/IPA/scripts/run_pasram_on_dbgap_accession_list.slurm /home/moriarity_27289/chaco001/input/SRR_Acc_List_AllHisat2000.txt
done