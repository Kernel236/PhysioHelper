#' Add Ventilatory Efficiency Ratio to Data Frame
#'
#' Calculates and adds VE/VCO2 ratio (ventilatory efficiency) to your data.
#'
#' @param data A data frame with ventilation and metabolic measurements.
#' @param minute_ventilation_L_min Column name (as string) with minute ventilation in L/min. Must be numeric.
#' @param vco2_ml_min Column name (as string) with CO2 production in mL/min. Must be numeric.
#' @param new_col Name for the new column (default: "ve_vco2_ratio").
#'
#' @return The input data frame with added VE/VCO2 column (dimensionless).
#'
#' @details
#' **Formula:** VE/VCO2 = Minute Ventilation (L/min) / CO2 Production (L/min)
#' 
#' **Normal range:** 25-35  
#' Higher values indicate decreased ventilatory efficiency (increased dead space).
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(ve = c(7.5, 8.0), vco2 = c(200, 220))
#' vent_data <- add_ve_vco2_ratio(vent_data, "ve", 
#'                                 "vco2")
add_ve_vco2_ratio <- function(data, minute_ventilation_L_min, vco2_ml_min,
                              new_col = "ve_vco2_ratio") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!minute_ventilation_L_min %in% names(data)) {
    stop("Column '", minute_ventilation_L_min, "' not found in data frame.")
  }
  
  if (!vco2_ml_min %in% names(data)) {
    stop("Column '", vco2_ml_min, "' not found in data frame.")
  }
  ve_col <- data[[minute_ventilation_L_min]]
  vco2_col <- data[[vco2_ml_min]]
  
  if (!is.numeric(ve_col)) {
    stop("'", minute_ventilation_L_min, "' must be numeric (in L/min). Currently: ", class(ve_col)[1])
  }
  
  if (!is.numeric(vco2_col)) {
    stop("'", vco2_ml_min, "' must be numeric (in mL/min). Currently: ", class(vco2_col)[1])
  }
  
  # Check for zero VCO2 (would cause division by zero)
  if (any(!is.na(vco2_col) & vco2_col == 0)) {
    stop("Found zero values in ", vco2_ml_min, ". Cannot divide by zero.")
  }
  
  # Warning for extremely high values
  ratio <- ve_col / (vco2_col / 1000)
  if (any(!is.na(ratio) & ratio > 60)) {
    warning("Some VE/VCO2 ratios > 60 detected. Indicates severe dead space ventilation.")
  }
  
  data[[new_col]] <- ratio
  
  return(data)
}
