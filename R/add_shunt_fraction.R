#' Add Pulmonary Shunt Fraction to Data Frame
#'
#' Calculates physiological shunt (Qs/Qt) using the Riley method.
#' Requires arterial, venous, and capillary oxygen content.
#'
#' @param data A data frame with oxygen content values.
#' @param cao2_ml_per_dL Column name (as string) with arterial O2 content. Must be numeric.
#' @param cvo2_ml_per_dL Column name (as string) with venous O2 content. Must be numeric.
#' @param cco2_ml_per_dL Column name (as string) with capillary O2 content. Must be numeric.
#' @param new_col Name for the new column (default: "shunt_fraction").
#'
#' @return The input data frame with added Qs/Qt column (fraction 0-1).
#'
#' @details
#' **Riley Shunt Equation:**
#' Qs/Qt = (CcO2 - CaO2) / (CcO2 - CvO2)
#' 
#' **Normal range:** < 0.10 (< 10%)  
#' **Pathological:** > 0.15 (> 15%)  
#' **ARDS:** often > 0.30 (> 30%)
#' 
#' Values are constrained between 0 and 1.
#'
#' @references
#' Riley RL, Cournand A. J Appl Physiol. 1949;1(12):825-847.
#'
#' @export
#'
#' @examples
#' gas_data <- data.frame(
#'   cao2 = c(18.5, 16.2, 14.8),
#'   cvo2 = c(13.5, 11.8, 10.2),
#'   cco2 = c(19.8, 18.2, 16.5)
#' )
#' gas_data <- add_shunt_fraction(gas_data, "cao2", 
#'                                 "cvo2", "cco2")
add_shunt_fraction <- function(data, cao2_ml_per_dL, cvo2_ml_per_dL, cco2_ml_per_dL,
                               new_col = "shunt_fraction") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!cao2_ml_per_dL %in% names(data)) {
    stop("Column '", cao2_ml_per_dL, "' not found in data frame.")
  }
  
  if (!cvo2_ml_per_dL %in% names(data)) {
    stop("Column '", cvo2_ml_per_dL, "' not found in data frame.")
  }
  
  if (!cco2_ml_per_dL %in% names(data)) {
    stop("Column '", cco2_ml_per_dL, "' not found in data frame.")
  }
  cao2_col <- data[[cao2_ml_per_dL]]
  cvo2_col <- data[[cvo2_ml_per_dL]]
  cco2_col <- data[[cco2_ml_per_dL]]
  
  if (!is.numeric(cao2_col)) {
    stop("'", cao2_ml_per_dL, "' must be numeric. Currently: ", class(cao2_col)[1])
  }
  
  if (!is.numeric(cvo2_col)) {
    stop("'", cvo2_ml_per_dL, "' must be numeric. Currently: ", class(cvo2_col)[1])
  }
  
  if (!is.numeric(cco2_col)) {
    stop("'", cco2_ml_per_dL, "' must be numeric. Currently: ", class(cco2_col)[1])
  }
  
  # Calculate shunt and constrain between 0 and 1
  denominator <- cco2_col - cvo2_col
  numerator <- cco2_col - cao2_col
  
  # Check for zero or negative denominator
  if (any(!is.na(denominator) & denominator <= 0)) {
    warning("Some CcO2-CvO2 values are zero or negative. Check oxygen content calculations.")
  }
  
  shunt <- ifelse(
    is.finite(numerator) & is.finite(denominator) & denominator > 0,
    pmax(pmin(numerator / denominator, 1), 0),
    NA_real_
  )
  
  # Warning for high shunt
  if (any(!is.na(shunt) & shunt > 0.30)) {
    warning("Some shunt fractions > 30% detected. Severe gas exchange impairment.")
  }
  
  data[[new_col]] <- shunt
  
  return(data)
}
