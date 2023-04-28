#!/bin/bash

if [ ! -d "/home/moriarity_27289/chaco001/IPA-neoantigen-prediction" ]; then
    cd /home/moriarity_27289/chaco001/
    git clone https://github.com/RENXI-NUS/IPA-neoantigen-prediction.git
fi
IPA_dir="/home/moriarity_27289/chaco001/IPA-neoantigen-prediction"

cd /home/moriarity_27289/chaco001/software


if [ ! -f "bedtools" ]; then
    # bedtools2 https://github.com/arq5x/bedtools2/releases
    wget https://github.com/arq5x/bedtools2/releases/download/v2.30.0/bedtools.static.binary
    mv bedtools.static.binary bedtools
    chmod a+x bedtools
fi


# subreads / featurecounts
# https://sourceforge.net/projects/subread/files/subread-2.0.4/subread-2.0.4-Linux-x86_64.tar.gz/download
# has to be manually downloaded
if [ ! -d "subread-2.0.4-Linux-x86_64" ]; then
    tar -xvf subread-2.0.4-Linux-x86_64.tar
fi

# netMHC --had to be downloaded using a form sent to my email https://services.healthtech.dtu.dk/services/NetMHCpan-4.1/
if [ ! -d "netMHCpan-4.0" ]; then
    tar -xvf netMHCpan-4.0a.Linux.tar
fi

# netMHC awkwardly has us download a data.tar which was frankly hard to find. I put it in the software directory, after which we just move it to netMHCpan untar
if [ ! -d "netMHCpan-4.0/data" ]; then
    cp data.tar ./netMHCpan-4.0/
    cd netMHCpan-4.0
    tar -xvf data.tar
    cd ..
    echo "NOTE: you MUST go into netMHCpan and set a couple of environmental variables; see the readme in the netMHCpan-4.0 directory for instructions"
fi

if [ ! -f "faToTwoBit.1" ]; then
    wget http://hgdownload.soe.ucsc.edu/admin/exe/linux.x86_64/faToTwoBit
    chmod a+x faToTwoBit
fi

if [ ! -f "twoBitToFa.1" ]; then
    wget http://hgdownload.soe.ucsc.edu/admin/exe/linux.x86_64/twoBitToFa
    chmod a+x twoBitToFa
fi

# the training data from Ren Xi's google drive
# this all has to be grabbed manually, so here I just check if it was put in the software directory and if so copy it to the right spot
if [ ! -f "${IPA_dir}/sprot_index_human/_c_Lucene41_0.pos" ]; then
    cp RENXI_googledrive_files_accessed_20230320/A.splicing_coordinates_TCGA_12_cancers ${IPA_dir}/
    cp RENXI_googledrive_files_accessed_20230320/B.hg19_intron.excluded.exon.bed ${IPA_dir}/
    cp RENXI_googledrive_files_accessed_20230320/C.EncodeGencode_merged_intron_selected_excluded_exon_+.txt ${IPA_dir}/
    cp RENXI_googledrive_files_accessed_20230320/D.EncodeGencode_merged_intron_selected_excluded_exon_-.txt ${IPA_dir}/
    cp RENXI_googledrive_files_accessed_20230320/_c_Lucene41_0.doc ${IPA_dir}/sprot_index_human/
    cp RENXI_googledrive_files_accessed_20230320/_c_Lucene41_0.pos ${IPA_dir}/sprot_index_human/
fi


# make the git repo ignore those files
if [ ! -f "${IPA_dir}/.gitignore" ]; then
    touch "${IPA_dir}/.gitignore"
    echo "A.splicing_coordinates_TCGA_12_cancers" >> ${IPA_dir}/.gitignore
    echo "B.hg19_intron.excluded.exon.bed" >> ${IPA_dir}/.gitignore
    echo "C.EncodeGencode_merged_intron_selected_excluded_exon_+.txt" >> ${IPA_dir}/.gitignore
    echo "D.EncodeGencode_merged_intron_selected_excluded_exon_-.txt" >> ${IPA_dir}/.gitignore
    echo "sprot_index_human/_c_Lucene41_0.doc" >> ${IPA_dir}/.gitignore
    echo "sprot_index_human/_c_Lucene41_0.pos" >> ${IPA_dir}/.gitignore
    chmod a+x ${IPA_dir}/.gitignore
fi

# copy my pre-existing hg19 star index. 
if [ ! -d "/home/moriarity_27289/chaco001/software/hg19_star" ]; then
    cp -R /home/riss/chaco001/pasram/hg19_star /home/moriarity_27289/chaco001/software/hg19_star
fi

# make the conda env and install seq2hla in it
module load conda
env_present=$(conda env list | grep moriarity | wc -l)
if [ ! "$env_present" = "1" ]; then
    conda create -p /home/moriarity_27289/chaco001/.conda/moriarity python=2.7.17
fi
source activate /home/moriarity_27289/chaco001/.conda/moriarity
conda install -c bioconda seq2hla
conda deactivate