# This analyzes each Sarver group one-by-one
rm(list = ls())
library(dplyr)
library(stringr)
library(ggplot2)
source("./r_scripts/functions.R")

atlas = load_protein_atlas_data() 

dirs = list.files("../output/",
                 pattern = "GSE87686_",recursive = FALSE)
dirs = dirs[!str_detect(dirs, "_summary_table")]
for (dir in dirs){
  
  # grab the main results
  topdir = paste0("../output/", dir)
  group_path = paste0(topdir, "/pasram_out/grouped_reliables/")
  grouped = load_samples_and_extract_data(group_path) %>%
    mutate(analysis = "grouped") %>% 
    select(-Neoantigen) %>% 
    distinct()
  if (any(is.na(grouped))){
    break
  }
  
  # assemble the main results
  tbl = get_tbl_from_grouped(grouped)
  
  # get the reads-related data
  softclipped_data = load_soft_clipping_files(topdir)
  
  # put together the two tbls
  results = tbl %>% 
    left_join(softclipped_data) %>%
    dplyr::select(-Chr) %>%
    left_join(atlas)
  final_path = paste0(topdir, "/", dir, "_summary_table.txt")
  write.table(results, final_path, sep = "\t")
}
