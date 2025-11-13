#' Add Mixed Venous Oxygen Content to Data Frame
#'
#' Calculates and adds mixed venous oxygen content (CvO2) in mL O2/dL blood.
#'
#' @param data A data frame with blood gas and hemoglobin values.
#' @param hemoglobin_g_dL Column name (as string) with hemoglobin in g/dL. Must be numeric.
#' @param scvo2_fraction Column name (as string) with central venous oxygen saturation as fraction (0-1). 
#'   Must be numeric. If you have %, divide by 100 first.
#' @param pvO2_mmHg Column name (as string) with venous PO2 in mmHg. Must be numeric.
#' @param new_col Name for the new column (default: "cvo2_ml_per_dL").
#'
#' @return The input data frame with added CvO2 column in mL O2/dL.
#'
#' @details
#' **Formula:** CvO2 = (1.34 × Hb × ScvO2) + (0.003 × PvO2)
#' 
#' **Normal range:** 12-15 mL O2/dL
#'
#' @export
#'
#' @examples
#' cvl_data <- data.frame(
#'   hb = c(12, 14, 10),
#'   scvo2 = c(0.70, 0.65, 0.60),
#'   pvo2 = c(40, 38, 35)
#' )
#' cvl_data <- add_venous_oxygen_content(cvl_data, "hb", 
#'                                        "scvo2", "pvo2")
add_venous_oxygen_content <- function(data, hemoglobin_g_dL, scvo2_fraction, pvO2_mmHg,
                                      new_col = "cvo2_ml_per_dL") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!hemoglobin_g_dL %in% names(data)) {
    stop("Column '", hemoglobin_g_dL, "' not found in data frame.")
  }
  
  if (!scvo2_fraction %in% names(data)) {
    stop("Column '", scvo2_fraction, "' not found in data frame.")
  }
  
  if (!pvO2_mmHg %in% names(data)) {
    stop("Column '", pvO2_mmHg, "' not found in data frame.")
  }
  hb_col <- data[[hemoglobin_g_dL]]
  scvo2_col <- data[[scvo2_fraction]]
  pvo2_col <- data[[pvO2_mmHg]]
  
  if (!is.numeric(hb_col)) {
    stop("'", hemoglobin_g_dL, "' must be numeric (in g/dL). Currently: ", class(hb_col)[1])
  }
  
  if (!is.numeric(scvo2_col)) {
    stop("'", scvo2_fraction, "' must be numeric (as fraction 0-1). Currently: ", class(scvo2_col)[1])
  }
  
  if (!is.numeric(pvo2_col)) {
    stop("'pvo2_mmHg' must be numeric (in mmHg). Currently: ", class(pvo2_col)[1])
  }
  
  # Check ScvO2 is fraction (0-1)
  if (any(!is.na(scvo2_col) & (scvo2_col > 1 | scvo2_col < 0))) {
    stop("'", scvo2_fraction, "' must be between 0 and 1. Did you pass % instead? Divide by 100.")
  }
  
  # Warning for low ScvO2
  if (any(!is.na(scvo2_col) & scvo2_col < 0.50)) {
    warning("Some ScvO2 values < 50% detected. Critical tissue hypoxia possible.")
  }
  
  # Calculate CvO2
  data[[new_col]] <- (1.34 * hb_col * scvo2_col) + (0.003 * pvo2_col)
  
  return(data)
}
