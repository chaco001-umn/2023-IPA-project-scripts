#!/bin/bash -l        
#SBATCH --time=8:00:00
#SBATCH --ntasks=24
#SBATCH --mem=256g
#SBATCH --tmp=128g
#SBATCH --mail-type=ALL  
#SBATCH --mail-user=chaco001@umn.edu
#SBATCH -p msismall


# point is in the title. this will just download and run one sample, then delete the download.
# it works in a directory structure based on the basename of the accession list given as the argument
# When it starts, it creates a zero-byte file called
# <sample>.DONE in the results_path. This is because we also don't want multiple
# jobs starting the same sample, just because the final results file hadn't been
# made yet. Be aware it doesn't mean the sample is actually done. 

# downloads data from SRA and puts it into hard-coded directories
set -euo pipefail


#accession_list=$1
accession_list=/home/moriarity_27289/chaco001/input/top5_test.txt

echo "accession list $accession_list"
# run the actual pipeline
cd /home/moriarity_27289/chaco001/IPA-neoantigen-prediction
./run_pasram_on_group.sh $accession_list

echo "done!"