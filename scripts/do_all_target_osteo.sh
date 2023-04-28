#!/bin/bash

# basically just submits $1 of the same job

for (( i=1; i<=$1; i++ )); do
    sbatch /home/moriarity_27289/chaco001/scripts/download_next_sample_and_run_pasram.slurm
done