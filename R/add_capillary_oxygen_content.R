#' Add Pulmonary Capillary Oxygen Content to Data Frame
#'
#' Calculates ideal/capillary oxygen content (CcO2) assuming 100% saturation.
#' Used for shunt calculations.
#'
#' @param data A data frame with hemoglobin values.
#' @param hemoglobin_g_dL Column name (as string) with hemoglobin in g/dL. Must be numeric.
#' @param pao2_mmHg Column name (as string) with arterial PO2 in mmHg (used for dissolved O2). Must be numeric.
#' @param new_col Name for the new column (default: "cco2_ml_per_dL").
#'
#' @return The input data frame with added CcO2 column in mL O2/dL.
#'
#' @details
#' **Formula:** CcO2 = (1.34 × Hb × 1.00) + (0.003 × PaO2)
#' 
#' Assumes 100% saturation in ideal pulmonary capillary.
#'
#' @export
#'
#' @examples
#' abg_data <- data.frame(hb = c(12, 14, 10), pao2 = c(95, 80, 70))
#' abg_data <- add_capillary_oxygen_content(abg_data, "hb", "pao2")
add_capillary_oxygen_content <- function(data, hemoglobin_g_dL, pao2_mmHg,
                                         new_col = "cco2_ml_per_dL") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!hemoglobin_g_dL %in% names(data)) {
    stop("Column '", hemoglobin_g_dL, "' not found in data frame.")
  }
  
  if (!pao2_mmHg %in% names(data)) {
    stop("Column '", pao2_mmHg, "' not found in data frame.")
  }
  hb_col <- data[[hemoglobin_g_dL]]
  pao2_col <- data[[pao2_mmHg]]
  
  if (!is.numeric(hb_col)) {
    stop("'", hemoglobin_g_dL, "' must be numeric (in g/dL). Currently: ", class(hb_col)[1])
  }
  
  if (!is.numeric(pao2_col)) {
    stop("'", pao2_mmHg, "' must be numeric (in mmHg). Currently: ", class(pao2_col)[1])
  }
  
  # Calculate CcO2 (assuming 100% saturation)
  data[[new_col]] <- (1.34 * hb_col * 1.00) + (0.003 * pao2_col)
  
  return(data)
}
