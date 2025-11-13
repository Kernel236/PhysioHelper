#' Add PaO2/FiO2 Ratio to Data Frame
#'
#' Calculates P/F ratio, a key measure of oxygenation used in ARDS diagnosis.
#'
#' @param data A data frame with oxygenation data.
#' @param pao2_mmHg Column name (as string) with arterial PO2 in mmHg. Must be numeric.
#' @param fio2_fraction Column name (as string) with FiO2 as fraction (0-1). 
#'   Must be numeric. If you have %, divide by 100 first.
#' @param new_col Name for the new column (default: "pf_ratio").
#'
#' @return The input data frame with added P/F ratio column.
#'
#' @details
#' **Formula:** P/F = PaO2 / FiO2
#' 
#' **ARDS Berlin Criteria:**
#' - Mild ARDS: 200-300 mmHg
#' - Moderate ARDS: 100-200 mmHg
#' - Severe ARDS: < 100 mmHg
#' 
#' **Normal (on room air):** ~400-500 mmHg
#'
#' @references
#' ARDS Definition Task Force. JAMA. 2012;307(23):2526-2533.
#'
#' @export
#'
#' @examples
#' abg_data <- data.frame(pao2 = c(80, 95, 120), fio2 = c(0.60, 0.40, 0.21))
#' abg_data <- add_pf_ratio(abg_data, "pao2", "fio2")
add_pf_ratio <- function(data, pao2_mmHg, fio2_fraction, new_col = "pf_ratio") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!pao2_mmHg %in% names(data)) {
    stop("Column '", pao2_mmHg, "' not found in data frame.")
  }
  
  if (!fio2_fraction %in% names(data)) {
    stop("Column '", fio2_fraction, "' not found in data frame.")
  }
  pao2_col <- data[[pao2_mmHg]]
  fio2_col <- data[[fio2_fraction]]
  
  if (!is.numeric(pao2_col)) {
    stop("'", pao2_mmHg, "' must be numeric (in mmHg). Currently: ", class(pao2_col)[1])
  }
  
  if (!is.numeric(fio2_col)) {
    stop("'", fio2_fraction, "' must be numeric (as fraction 0-1). Currently: ", class(fio2_col)[1])
  }
  
  # Check FiO2 is fraction (0-1)
  if (any(!is.na(fio2_col) & (fio2_col > 1 | fio2_col < 0.21))) {
    stop("'", fio2_fraction, "' must be between 0.21 and 1. Did you pass % instead? Divide by 100.")
  }
  
  # Check for zero FiO2
  if (any(!is.na(fio2_col) & fio2_col == 0)) {
    stop("Found zero values in ", fio2_fraction, ". Cannot divide by zero.")
  }
  
  pf <- pao2_col / fio2_col
  
  # Warning for severe hypoxemia
  if (any(!is.na(pf) & pf < 100)) {
    warning("Some P/F ratios < 100 mmHg detected. Severe ARDS criteria met.")
  }
  
  data[[new_col]] <- pf
  
  return(data)
}
