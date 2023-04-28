rm(list = ls())
library(dplyr)
library(stringr)
# this makes a single .csv of all the "reliables" found by pasram
topdir = "./output/top5/"
files = list.files(topdir, pattern = "reliable")

results = data.frame()
for (file in files){
  fullpath = paste(topdir, file, sep = "")
  results = rbind(results,
                  read.table(fullpath, sep = "\t", header = TRUE) %>%
                    mutate(sample = str_split(file, "\\.", 
                                              simplify = TRUE)[1,1]))
}

head(results)
results$Chrom = str_split(str_split(results[,1], ";", simplify = TRUE)[,1],
                          ":", simplify = TRUE)[,1]
results$Upstream.exon.intron.boundary = str_split(str_split(results[,1], ";", simplify = TRUE)[,1],
                          ":", simplify = TRUE)[,2]
results$First.stop.codon.encountered = str_split(results[,1], ";", simplify = TRUE)[,2]
results$IPA.site = str_split(results[,1], ";", simplify = TRUE)[,3]
results$Neoantigen = results$X9.merIPA.derivedNeoantigen
results = results %>%
  group_by(Chrom, Upstream.exon.intron.boundary, First.stop.codon.encountered, 
           IPA.site, GeneName, sample) %>%
  summarize(Possible.Neoantigen = first(Neoantigen)) %>%
  ungroup() %>%
  group_by(Chrom, Upstream.exon.intron.boundary, First.stop.codon.encountered, 
           IPA.site, GeneName) %>%
  mutate(Times.Found = n()) %>% 
  ungroup() %>%
  arrange(desc(Times.Found))

write.table(results, "./output/results/pasram_results_first_four_TARGET_samples.tsv", sep = "\t")
