#!/usr/bin/env Rscript

# Independent-outcome validation of the MRPL43 expression-GDM association.
# Usage:
#   Rscript 05_mr_validation.R [exposure_file] [outcome_file]

#==================== 1. Load packages ====================
if (!requireNamespace("TwoSampleMR", quietly = TRUE)) {
  stop("The TwoSampleMR package is required.", call. = FALSE)
}
library(TwoSampleMR)
library(R.utils)

#==================== 2. Parameter settings ====================
args <- commandArgs(trailingOnly = TRUE)
exposureFile <- if (length(args) >= 1) args[[1]] else
  Sys.getenv("MR_VALIDATION_EXPOSURE", "exposure.F10.csv")
outcomeFile <- if (length(args) >= 2) args[[2]] else
  Sys.getenv("MR_VALIDATION_OUTCOME", "GCST90841457.h.tsv.gz")
outcomeName <- "GDM"

for (input_file in c(exposureFile, outcomeFile)) {
  if (!file.exists(input_file)) {
    stop("Input file not found: ", input_file, call. = FALSE)
  }
}

#==================== 4. Read all exposure data at once ====================
exposure_dat_all <- read_exposure_data(
  filename = exposureFile,
  sep = ",",
  snp_col = "SNP",
  beta_col = "beta.exposure",
  se_col = "se.exposure",
  pval_col = "pval.exposure",
  effect_allele_col = "effect_allele.exposure",
  other_allele_col = "other_allele.exposure",
  eaf_col = "eaf.exposure",
  phenotype_col = "exposure",
  id_col = "id.exposure",
  samplesize_col = "samplesize.exposure",
  chr_col = "chr.exposure",
  pos_col = "pos.exposure",
  clump = FALSE
)

exp_ids <- unique(exposure_dat_all$id.exposure)
cat("Total exposure traits detected: ", length(exp_ids), "\n")

#==================== 5. Loop: perform MR analysis for each exposure ====================
for (exp_id in exp_ids) {
  cat("\n>>>>>>>>>>>> Current exposure ID: ", exp_id, "<<<<<<<<<<<\n")
  
  exposure_dat <- exposure_dat_all[exposure_dat_all$id.exposure == exp_id, ]
  exp_name <- unique(exposure_dat$exposure)
  cat("Current exposure name: ", exp_name, "\n")
  cat("Number of instrumental SNPs for current exposure: ", nrow(exposure_dat), "\n")
  
  # Skip if fewer than 3 SNPs
  if(nrow(exposure_dat) < 3){
    cat("⚠️ Fewer than 3 SNPs, skip this exposure\n")
    next
  }
  
  # Extract outcome SNPs
  outcomeData <- read_outcome_data(
    snps = exposure_dat$SNP,
    filename = outcomeFile,
    sep = "\t",
    snp_col = "rsid",
    beta_col = "beta",
    se_col = "standard_error",
    effect_allele_col = "effect_allele",
    other_allele_col = "other_allele",
    pval_col = "p_value",
    eaf_col = "effect_allele_frequency",
    samplesize_col = "n",
    chr_col = "chromosome",
    pos_col = "base_pair_location"
  )
  
  # Harmonize alleles
  outcomeData$outcome <- outcomeName
  dat <- harmonise_data(exposure_dat, outcomeData, action = 2)
  cat("Valid MR instrumental SNPs after harmonization: ", sum(dat$mr_keep), "\n")
  
  # Save SNP table
  outTab <- dat[dat$mr_keep, ]
  write.csv(outTab, file = paste0("table.SNP_", exp_id, ".csv"), row.names = FALSE)
  
  # Full MR analysis
  mrResult <- mr(dat)
  mrTab <- generate_odds_ratios(mrResult)
  write.csv(mrTab, file = paste0("table.MRresult_", exp_id, ".csv"), row.names = FALSE)
  
  heterTab <- mr_heterogeneity(dat)
  write.csv(heterTab, file = paste0("table.heterogeneity_", exp_id, ".csv"), row.names = FALSE)
  
  pleioTab <- mr_pleiotropy_test(dat)
  write.csv(pleioTab, file = paste0("table.pleiotropy_", exp_id, ".csv"), row.names = FALSE)
  
  # ========== Fix: Extract IVW P-value separately (critical!) ==========
  ivw_p     <- mrTab$pval[mrTab$method == "Inverse variance weighted"]
  heter_p   <- heterTab$Q_pval[heterTab$method == "Inverse variance weighted"] # Only IVW heterogeneity P
  pleio_p   <- pleioTab$pval
  
  cat("IVW P-value: ", ivw_p, "\n")
  cat("IVW heterogeneity Q-test P-value: ", heter_p, "\n")
  cat("MR-Egger intercept P-value: ", pleio_p, "\n")
  
  # Build filtering flags to reduce nested if statements
  pass_ivw    <- !is.na(ivw_p)    && ivw_p < 0.05
  pass_heter  <- !is.na(heter_p)  && heter_p > 0.05
  pass_pleio  <- !is.na(pleio_p)  && pleio_p > 0.05
  draw_flag   <- pass_ivw & pass_heter & pass_pleio
  
  if(draw_flag){
    cat("✅ Plot criteria satisfied, generate 4 PDF plots for this exposure\n")
    
    # Scatter plot
    pdf(file = paste0("pic.scatter_plot_", exp_id, ".pdf"), width = 7.5, height = 7)
    p_scatter <- mr_scatter_plot(mrResult, dat)
    print(p_scatter[[1]])
    dev.off()
    
    # Forest plot
    res_single <- mr_singlesnp(dat)
    pdf(file = paste0("pic.forest_", exp_id, ".pdf"), width = 7, height = 5.5)
    p_forest <- mr_forest_plot(res_single)
    print(p_forest[[1]])
    dev.off()
    
    # Funnel plot
    pdf(file = paste0("pic.funnel_plot_", exp_id, ".pdf"), width = 7, height = 6.5)
    p_funnel <- mr_funnel_plot(singlesnp_results = res_single)
    print(p_funnel[[1]])
    dev.off()
    
    # Leave-one-out plot
    pdf(file = paste0("pic.leaveoneout_", exp_id, ".pdf"), width = 7, height = 5.5)
    p_loo <- mr_leaveoneout_plot(leaveoneout_results = mr_leaveoneout(dat))
    print(p_loo[[1]])
    dev.off()
    
  }else{
    cat("❌ Plot criteria not met, skip figure output\n")
    if(!pass_ivw)   cat("  >> IVW P ≥ 0.05 or IVW P is missing\n")
    if(!pass_heter) cat("  >> Significant heterogeneity for IVW or heterogeneity P is missing\n")
    if(!pass_pleio) cat("  >> Significant pleiotropy from MR-Egger or pleiotropy P is missing\n")
  }
}

cat("\n==== All exposure traits finished ====\n")
