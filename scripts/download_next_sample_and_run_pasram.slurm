#!/bin/bash -l        
#SBATCH --time=48:00:00
#SBATCH --ntasks=24
#SBATCH --mem=256g
#SBATCH --tmp=128g
#SBATCH --mail-type=ALL  
#SBATCH --mail-user=chaco001@umn.edu
#SBATCH -p msismall


# point is in the title. this will just download and run one sample, then delete the download.
# When it starts, it creates a zero-byte file called
# <sample>.DONE in the results_path. This is because we also don't want multiple
# jobs starting the same sample, just because the final results file hadn't been
# made yet. Be aware it doesn't mean the sample is actually done. 

# downloads data from SRA and puts it into hard-coded directories
#set -euo pipefail

echo "sleeping a random amount of time up to 20s to prevent simultaneous analysis of one sample..."
sleep $((RANDOM % 20))
echo "awake now!"

accession_list=/home/moriarity_27289/chaco001/input/SRR_Acc_List_AllHisat2000.txt

results_path=/home/moriarity_27289/chaco001/output/reliables/
bams_path=/home/moriarity_27289/chaco001/output/bams/
tmp=/home/moriarity_27289/chaco001/tmp
outdir=/home/moriarity_27289/chaco001/input/TARGET
keyfile=/home/moriarity_27289/chaco001/input/prj_27289_D37603.ngc
PASRAM_outdir=/home/moriarity_27289/chaco001/output/target_osteo


# this loop grabs the next sample that doesn't have any matching files in the reliables results dir
while read -r sample; do
  existing_results=$(find "$results_path" -name "*$sample*")

  if [ ! "$existing_results" ]; then
    echo "Analyzing sample $sample"
    break
  fi
  
done < $accession_list

# if no un-analyzed samples were found, exit the script
if [ "$existing_results" ]; then
    echo "no un-analzyed samples found, exiting early with code 1"
    exit 1
fi

echo "making sample .done file here: ${results_path}${sample}.done"
touch "${results_path}${sample}.done"


# download step
module load sratoolkit/3.0.0

cd $outdir

if [ ! -e "${sample}"*_1*.fastq ] || [ ! -e "${sample}"*_2*.fastq ]; then
    echo "downloading fastqs"
    prefetch $sample --ngc $keyfile -t $tmp -X 100g
    fasterq-dump $sample --ngc $keyfile -t $tmp -e 8 -m 128g --disk-limit 1000g
else
    echo "skipping fastqs, already found. delete and restart to redownload"
fi



# now make the file list for this sample
list_path="$outdir/$sample.list"
echo "$sample" >  $list_path

# run the actual pipeline
cd /home/moriarity_27289/chaco001/IPA-neoantigen-prediction
./run_target_osteo.sh $list_path

# copy the reliables to the results path
cd $PASRAM_outdir
cp *reliables* $results_path
cp *.bam $bams_path

# delete the SRA and fastqs
cd $outdir
rm -R "$sample" # removes the SRA directory
rm "*$sample*" # removes the fastqs

echo "done!"
