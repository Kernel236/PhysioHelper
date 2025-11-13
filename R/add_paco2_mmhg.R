#' Add PaCO2 Converted from kPa to mmHg to Data Frame
#'
#' Converts arterial CO2 partial pressure from kPa to mmHg and adds it to your data.
#'
#' @param data A data frame with blood gas values.
#' @param paco2_kpa Column name (as string) with PaCO2 in kPa. Must be numeric.
#' @param new_col Name for the new column (default: "paco2_mmHg").
#'
#' @return The input data frame with added PaCO2 column in mmHg.
#'
#' @details
#' **Conversion:** 1 kPa = 7.5006 mmHg
#' 
#' **Normal range:** 35-45 mmHg (4.7-6.0 kPa)
#'
#' @export
#'
#' @examples
#' abg_data <- data.frame(id = 1:3, paco2_kpa = c(4.8, 5.3, 6.1))
#' abg_data <- add_paco2_mmhg(abg_data, "paco2_kpa")
add_paco2_mmhg <- function(data, paco2_kpa, new_col = "paco2_mmHg") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!paco2_kpa %in% names(data)) {
    stop("Column '", paco2_kpa, "' not found in data frame.")
  }
  paco2_col <- data[[paco2_kpa]]
  
  if (!is.numeric(paco2_col)) {
    stop("'", paco2_kpa, "' must be numeric (in kPa). Currently: ", class(paco2_col)[1])
  }
  
  # Warning for unrealistic values
  if (any(!is.na(paco2_col) & (paco2_col < 2 | paco2_col > 15))) {
    warning("Some PaCO2 values seem unrealistic (< 2 or > 15 kPa). Check your data.")
  }
  
  data[[new_col]] <- paco2_col * 7.5006
  
  return(data)
}
