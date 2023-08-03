#!/bin/bash -l        
#SBATCH --time=24:00:00
#SBATCH --ntasks=24
#SBATCH --mem=256g
#SBATCH --tmp=128g
#SBATCH --mail-type=ALL  
#SBATCH --mail-user=chaco001@umn.edu
#SBATCH -p msismall

# this simple script just runs run_pasram_on_group on the supplied accession list
# in a job. NOte, you will need to have previously run run_pasram_on_accessionlist
# (which runs run_pasram_single_sample) for this to work, as it uses bams 
# and other files from that run

set -euo pipefail


accession_list=$1
#accession_list=/home/moriarity_27289/chaco001/input/top5_test.txt

echo "accession list $accession_list"
# run the actual pipeline
cd /home/moriarity_27289/chaco001/IPA-neoantigen-prediction
./run_pasram_on_group.sh $accession_list

echo "done!"