#' Add Arterial Oxygen Content to Data Frame
#'
#' Calculates and adds arterial oxygen content (CaO2) in mL O2/dL blood.
#'
#' @param data A data frame with blood gas and hemoglobin values.
#' @param hemoglobin_g_dL Column name (as string) with hemoglobin in g/dL. Must be numeric.
#' @param sao2_fraction Column name (as string) with arterial oxygen saturation as fraction (0-1). 
#'   Must be numeric. If you have %, divide by 100 first.
#' @param pao2_mmHg Column name (as string) with arterial PO2 in mmHg. Must be numeric.
#' @param new_col Name for the new column (default: "cao2_ml_per_dL").
#'
#' @return The input data frame with added CaO2 column in mL O2/dL.
#'
#' @details
#' **Formula:** CaO2 = (1.34 × Hb × SaO2) + (0.003 × PaO2)
#' 
#' Where:
#' - 1.34 = Hüfner constant (mL O2 per g Hb)
#' - 0.003 = dissolved O2 coefficient
#' 
#' **Normal range:** 16-22 mL O2/dL
#'
#' @export
#'
#' @examples
#' abg_data <- data.frame(
#'   hb = c(12, 14, 10),
#'   sao2 = c(0.98, 0.95, 0.92),
#'   pao2 = c(95, 80, 70)
#' )
#' abg_data <- add_arterial_oxygen_content(abg_data, "hb", 
#'                                          "sao2", "pao2")
add_arterial_oxygen_content <- function(data, hemoglobin_g_dL, sao2_fraction, pao2_mmHg,
                                        new_col = "cao2_ml_per_dL") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!hemoglobin_g_dL %in% names(data)) {
    stop("Column '", hemoglobin_g_dL, "' not found in data frame.")
  }
  
  if (!sao2_fraction %in% names(data)) {
    stop("Column '", sao2_fraction, "' not found in data frame.")
  }
  
  if (!pao2_mmHg %in% names(data)) {
    stop("Column '", pao2_mmHg, "' not found in data frame.")
  }
  hb_col <- data[[hemoglobin_g_dL]]
  sao2_col <- data[[sao2_fraction]]
  pao2_col <- data[[pao2_mmHg]]
  
  if (!is.numeric(hb_col)) {
    stop("'", hemoglobin_g_dL, "' must be numeric (in g/dL). Currently: ", class(hb_col)[1])
  }
  
  if (!is.numeric(sao2_col)) {
    stop("'", sao2_fraction, "' must be numeric (as fraction 0-1). Currently: ", class(sao2_col)[1])
  }
  
  if (!is.numeric(pao2_col)) {
    stop("'", pao2_mmHg, "' must be numeric (in mmHg). Currently: ", class(pao2_col)[1])
  }
  
  # Check SaO2 is fraction (0-1)
  if (any(!is.na(sao2_col) & (sao2_col > 1 | sao2_col < 0))) {
    stop("'", sao2_fraction, "' must be between 0 and 1. Did you pass % instead? Divide by 100.")
  }
  
  # Check Hb range
  if (any(!is.na(hb_col) & (hb_col < 3 | hb_col > 25))) {
    warning("Some hemoglobin values seem unrealistic (< 3 or > 25 g/dL). Check your data.")
  }
  
  # Calculate CaO2
  data[[new_col]] <- (1.34 * hb_col * sao2_col) + (0.003 * pao2_col)
  
  return(data)
}
