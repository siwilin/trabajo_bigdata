# Run the complete portfolio data pipeline.

source("R/01_prepare_data.R")
source("R/02_build_metrics.R")
source("R/03_verify_metrics.R")

message("Pipeline completed. Local outputs are in data/processed/.")
