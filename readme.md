# IPA

A collection of scripts to use the PASRAM pipeline (https://github.umn.edu/chaco001/IPA-neoantigen-prediction) on RNASeq fastqs downloaded from SRA, in this case TARGET dbGAP, and also a different set from GEO. 

The main scripts are "run_pasram_on_accession_list.slurm" and similar with "dbgap." Note that this points to my keyfile which you can't access. 

These files look at a list of SRA accessions, finds one that doesn't have an associated output file, downloads the fastqs then runs the IPA pipeline on them. There is also a helper script to download (most) software, BUT you will also need to find some of these files manually; this is commented about.  
