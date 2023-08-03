#!/bin/bash -l        
#SBATCH --time=12:00:00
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

echo "sleeping a random amount of time up to 20s to prevent simultaneous analysis of one sample..."
sleep $((RANDOM % 20))
echo "awake now!"

accession_list=$1
#accession_list=/home/moriarity_27289/chaco001/input/SRR_Acc_List_AllHisat2000.txt
keyfile=/home/moriarity_27289/chaco001/input/prj_27289_D37603.ngc

accession=$(basename "$accession_list")
accession=${accession//.txt/}
results_base=/home/moriarity_27289/chaco001/output/${accession}
results_path=${results_base}/reliables/
bams_path=${results_base}/bams/
fastq_dir=/home/moriarity_27289/chaco001/input/${accession}/
PASRAM_outdir=${results_base}/pasram_out

echo "accession list $accession_list"
echo "accession $accession"
echo "results_base $results_base"
echo "results_path $results_path"
echo "bams_path $bams_path"
echo "fastq_dir $fastq_dir"
echo "PASRAM_outdir $PASRAM_outdir"

tmp=/home/moriarity_27289/chaco001/tmp/


# make the directory structure if it doesn't exist
if [ ! -d "$results_base" ]; then
    mkdir "$results_base"
fi
if [ ! -d "$results_path" ]; then
    mkdir "$results_path"
fi
if [ ! -d "$bams_path" ]; then
    mkdir "$bams_path"
fi
if [ ! -d "$fastq_dir" ]; then
    mkdir "$fastq_dir"
fi
if [ ! -d "$PASRAM_outdir" ]; then
    mkdir "$PASRAM_outdir"
fi




# this loop grabs the next sample that doesn't have any matching files in the reliables results dir
samples=$(cat $accession_list)
for sample in $samples; do
  existing_results=$(find "$results_path" -name "*$sample*")

  if [ ! "$existing_results" ]; then
    echo "Analyzing sample $sample"
    break
  fi
  
done

# if no un-analyzed samples were found, exit the script
if [ "$existing_results" ]; then
    echo "no un-analzyed samples found, exiting early with code 1"
    exit 1
fi

echo "making sample .done file here: ${results_path}${sample}.done"
touch "${results_path}${sample}.done"

# make the pasram_outdir end in the sample name so that each sample is truly processed independently
# (otherwise a dataset/accession list - wide bed file gets made and used)
PASRAM_outdir="${PASRAM_outdir}/${sample}"
mkdir -p "${PASRAM_outdir}"
echo "sample outdir: $PASRAM_outdir"


# download step--only if the files arent not found
cd $fastq_dir
if [ ! -e "${sample}"*_1*.fastq ] || [ ! -e "${sample}"*_2*.fastq ]; then
    module load sratoolkit/3.0.0
    echo "downloading fastqs"
    prefetch $sample --ngc $keyfile -t $tmp -X 100g
    fasterq-dump $sample --ngc $keyfile -t $tmp -e 8 -m 128g --disk-limit 1000g
else
    echo "skipping fastqs, already found. delete and restart to redownload"
fi

if [ -f ${bams_path}${sample}Aligned.out.bam ]; then
    echo "bam found, so copying ${sample}Aligned.out.bam to outdir to speed process..."
    cp ${bams_path}${sample}Aligned.out.bam ${PASRAM_outdir}
    cp ${bams_path}${sample}Log.final.out ${PASRAM_outdir}
fi


# now make the file list for this sample, i.e. a stupid file with just the name of one sample in it
list_path="$fastq_dir/$sample.list"
echo "$sample" >  $list_path


# run the actual pipeline
cd /home/moriarity_27289/chaco001/IPA-neoantigen-prediction
./run_one_pasram_sample.sh $list_path $accession $fastq_dir $PASRAM_outdir

# copy the reliables to the results path
cd $PASRAM_outdir
cp *reliables.filtered_by_uniprot.txt $results_path
cp *.bam $bams_path
cp *Log.final.out $bams_path

# delete the SRA and fastqs
cd $fastq_dir
rm -R "$sample" # removes the SRA directory
rm "${sample}_1.fastq" # removes the fastqs and the .list file
rm "${sample}_2.fastq"
rm "${sample}.list"
echo "done!"
