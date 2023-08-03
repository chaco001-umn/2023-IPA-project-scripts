
load_protein_atlas_data = function(){
  transport_only = "/home/moriarity_27289/chaco001/input/hmp_files/TM_protein_class_Predicted.tsv"
  secretome_only = "/home/moriarity_27289/chaco001/input/hmp_files/Secreted_protein_class_Predicted.tsv"
  both ="/home/moriarity_27289/chaco001/input/hmp_files/protein_class_Predicted.tsv"
  everything = "/home/moriarity_27289/chaco001/input/hmp_files/proteinatlas_search.tsv"
  
  read.table(transport_only, sep = "\t", header = TRUE)[,1:11] %>%
    mutate(class = "transmembrane not secretome") %>%
    rbind(
      read.table(secretome_only, sep = "\t", header = TRUE)[,1:11] %>%
        mutate(class = "secretome not transmembrane")
    ) %>%
    rbind(
      read.table(both, sep = "\t", header = TRUE)[,1:11] %>%
        mutate(class = "transmembrane and secretome")
    )%>%
    full_join(read.table(everything,
                         sep = "\t", header = TRUE, quote = "\"")) %>%
    mutate(GeneLength = abs(as.numeric(str_split(Position, "-", simplify = TRUE)[,1]) - 
                              as.numeric(str_split(Position, "-", simplify = TRUE)[,2]))) %>%
    mutate(GeneName = Gene) %>%
    select(GeneName, GeneLength, class) %>%
    # MKKS NOX5 and NPIPA9 are represetned twice each in here; take the first one
    group_by(GeneName) %>%
    summarize(GeneLength = first(GeneLength),
              class = first(class)) %>%
    ungroup()
}


load_soft_clipping_files = function(topdir){
  sc_files = list.files( topdir,
                         pattern = "soft_clipped_supporting")
  softclipped_data = data.frame()
  for (file in sc_files){
    fullpath = paste(topdir, 
                     file, sep = "/") 
    this =  read.table(fullpath, sep = "\t", header = TRUE)
    if (nrow(this) > 0){
      softclipped_data = rbind(softclipped_data,
                               this %>%
                                 mutate(Chrom = chr) %>%
                                 mutate(IPA.site = as.character(IPA.site)) %>%
                                 group_by(Chrom, IPA.site, Strand, sample) %>%
                                 summarize(mean_prop_As = mean(prop_As),
                                           mean_num_As = mean(As),
                                           mean_softclipped_length = mean(n_softclipped),
                                           unique_softclipped_reads = length(unique(read)),
                                           soft_clip_eg = first(soft_clipped))
      )    
    }
  }
  softclipped_data %>%
    ungroup() %>%
    group_by(Chrom, IPA.site, Strand) %>%
    summarize(mean_prop_As = mean(mean_prop_As),
              mean_num_As = mean(mean_num_As),
              mean_softclipped_length = mean(mean_softclipped_length),
              unique_softclipped_reads = sum(unique_softclipped_reads),
              samples_with_softclipping = paste(sample, collapse = ","),
              soft_clip_eg = first(soft_clip_eg))%>%
    ungroup()
}

get_tbl_from_grouped = function(grouped){
  tbl = grouped %>%
    group_by(Chrom, IPA.site, Strand,
             Upstream.exon.intron.boundary, 
             First.stop.codon.encountered,
             GeneName) %>%
    summarize(Chr = first(Chrom),
              total_supporting_samples = n(),
              samples_with_softclipped = sum(soft.clipped.read.number > 0),
              samples_with_expression_support_only = sum(soft.clipped.read.number == 0),
              total_softclipped_reads = sum(soft.clipped.read.number),
              supporting_samples = paste(sample, collapse = ",")) %>%
    ungroup() 
  rownames(tbl) = NULL
  tbl
}

load_samples_and_extract_data = function(single_path){
  files = list.files(single_path, pattern = "reliables.filtered_by_uniprot.txt")
  
  single = data.frame()
  for (file in files){
    fullpath = paste0(single_path, file)
    tbl = read.table(fullpath, sep = "\t", header = TRUE)
    if (nrow(tbl) > 0){
      single = rbind(single,
                     tbl %>%
                       mutate(sample = str_split(file, "\\.", 
                                                 simplify = TRUE)[1,1]))     
    }

  }
  single = extract_data(single)
  single
}



extract_data = function(results){
  locs_name = "Chromosom.Upstream.exon.intron.boundary.First.stop.codon.encountered.IPA.site"
  reads_name = "Chromosome.Strand.NA.IPA.site.Soft.clipped.read.number"
  results$Chrom = str_split(
                            str_split(results[,locs_name], 
                                    ";", simplify = TRUE)[,1],
                            ":", simplify = TRUE)[,1]
  results$Upstream.exon.intron.boundary = str_split(
                                            str_split(results[,locs_name], 
                                                           ";", 
                                                          simplify = TRUE)[,1],
                                            ":", simplify = TRUE)[,2]
  results$First.stop.codon.encountered = str_split(results[,locs_name], 
                                                   ";", simplify = TRUE)[,2]
  results$IPA.site = str_split(results[,locs_name], ";", simplify = TRUE)[,3]
  results$Neoantigen = results$X9.merIPA.derivedNeoantigen
  results = dplyr::select(results,
                          -all_of(locs_name))
  results$soft.clipped.read.number = as.numeric(
                                            str_split(results[,reads_name],
                                               "\\|", simplify = TRUE)[,5])
  results = dplyr::select(results, -all_of(reads_name))
  results = dplyr::select(results, -X9.merIPA.derivedNeoantigen)
  results
}