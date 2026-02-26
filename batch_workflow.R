
# batch_workflow.R
# Description -------------------------------------------------------------
# Generic batch workflow for importing multiple .parquet files from a folder,
# filtering selected information, and exporting the results to a new directory.


# Packages ----------------------------------------------------------------


pacman::p_load(tidyverse, arrow)



# Directory ---------------------------------------------------------------


pasta <- "path/"


# Import .parquet files ---------------------------------------------------


#based on name pattern
arquivos <- list.files(
  path = pasta,
  pattern = "^name_pattern_.*\\.parquet$",
  full.names = TRUE
)

#create names using file names
nomes <- tools::file_path_sans_ext(basename(arquivos))

#import files as a dataframe on list
dados_lista <- setNames(
  lapply(arquivos, arrow::read_parquet),
  nomes
)

alpha_ok <- c(
  seq(0.005, 0.010, by = 0.001),
  seq(0.020, 0.050, by = 0.010)
)

dados_lista_final <- lapply(
  dados_lista,
  dplyr::filter,
  alpha %in% alpha_ok
)


# Export ------------------------------------------------------------------


pasta_saida <- "new path"


#export using correpondent name
invisible(
  lapply(names(dados_lista_final), function(nome) {
    arrow::write_parquet(
      dados_lista[[nome]],
      file.path(pasta_saida, paste0(nome, ".parquet"))
    )
  })
)
#end