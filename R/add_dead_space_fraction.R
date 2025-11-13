#' Add Physiological Dead Space Fraction to Data Frame
#'
#' Calculates and adds VD/VT (physiological dead space fraction) using the
#' CO2-based method (Bohr-Enghoff equation).
#'
#' @param data A data frame with ventilation measurements.
#' @param minute_ventilation_L_min Column name (as string) with minute ventilation in L/min. Must be numeric.
#' @param alveolar_ventilation_L_min Column name (as string) with alveolar ventilation in L/min. Must be numeric.
#' @param new_col Name for the new column (default: "dead_space_fraction").
#'
#' @return The input data frame with added VD/VT column (fraction 0-1).
#'
#' @details
#' **Formula:** VD/VT = 1 - (VA / VE)
#' 
#' **Normal range:** 0.20-0.35 (20-35%)  
#' **ARDS:** often > 0.60 (60%)
#' 
#' Values are constrained between 0 and 1.
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(ve = c(8.0, 7.5), va = c(5.5, 5.0))
#' vent_data <- add_dead_space_fraction(vent_data, "ve", 
#'                                       "va")
add_dead_space_fraction <- function(data, minute_ventilation_L_min, alveolar_ventilation_L_min,
                                    new_col = "dead_space_fraction") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!minute_ventilation_L_min %in% names(data)) {
    stop("Column '", minute_ventilation_L_min, "' not found in data frame.")
  }
  
  if (!alveolar_ventilation_L_min %in% names(data)) {
    stop("Column '", alveolar_ventilation_L_min, "' not found in data frame.")
  }
  ve_col <- data[[minute_ventilation_L_min]]
  va_col <- data[[alveolar_ventilation_L_min]]
  
  if (!is.numeric(ve_col)) {
    stop("'", minute_ventilation_L_min, "' must be numeric (in L/min). Currently: ", class(ve_col)[1])
  }
  
  if (!is.numeric(va_col)) {
    stop("'", alveolar_ventilation_L_min, "' must be numeric (in L/min). Currently: ", class(va_col)[1])
  }
  
  # Check for zero VE (would cause division by zero)
  if (any(!is.na(ve_col) & ve_col == 0)) {
    stop("Found zero values in ", minute_ventilation_L_min, ". Cannot divide by zero.")
  }
  
  # Calculate and constrain between 0 and 1
  vd_vt <- ifelse(
    is.finite(va_col) & is.finite(ve_col) & ve_col > 0,
    pmax(pmin(1 - va_col / ve_col, 1), 0),
    NA_real_
  )
  
  data[[new_col]] <- vd_vt
  
  return(data)
}
