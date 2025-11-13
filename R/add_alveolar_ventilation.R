#' Add Alveolar Ventilation to Data Frame
#'
#' Calculates and adds alveolar ventilation (VA) in L/min using the
#' alveolar ventilation equation.
#'
#' @param data A data frame with gas exchange measurements.
#' @param vco2_ml_min Column name (as string) with CO2 production in mL/min. Must be numeric.
#' @param paco2_mmHg Column name (as string) with arterial CO2 in mmHg. Must be numeric.
#' @param new_col Name for the new column (default: "alveolar_ventilation_L_min").
#'
#' @return The input data frame with added VA column in L/min.
#'
#' @details
#' **Formula:** V̇A = (0.863 × V̇CO2) / PaCO2
#' 
#' Where V̇CO2 is in mL/min and PaCO2 is in mmHg.
#'
#' @export
#'
#' @examples
#' gas_data <- data.frame(vco2 = c(180, 200, 220), paco2 = c(38, 40, 42))
#' gas_data <- add_alveolar_ventilation(gas_data, "vco2", "paco2")
add_alveolar_ventilation <- function(data, vco2_ml_min, paco2_mmHg,
                                     new_col = "alveolar_ventilation_L_min") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!vco2_ml_min %in% names(data)) {
    stop("Column '", vco2_ml_min, "' not found in data frame.")
  }
  
  if (!paco2_mmHg %in% names(data)) {
    stop("Column '", paco2_mmHg, "' not found in data frame.")
  }
  vco2_col <- data[[vco2_ml_min]]
  paco2_col <- data[[paco2_mmHg]]
  
  if (!is.numeric(vco2_col)) {
    stop("'", vco2_ml_min, "' must be numeric (in mL/min). Currently: ", class(vco2_col)[1])
  }
  
  if (!is.numeric(paco2_col)) {
    stop("'", paco2_mmHg, "' must be numeric (in mmHg). Currently: ", class(paco2_col)[1])
  }
  
  # Check for zero PaCO2 (would cause division by zero)
  if (any(!is.na(paco2_col) & paco2_col == 0)) {
    stop("Found zero values in ", paco2_mmHg, ". Cannot divide by zero.")
  }
  
  data[[new_col]] <- 0.863 * (vco2_col / 1000) / paco2_col
  
  return(data)
}
