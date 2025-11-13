#' Add Volumetric Dead Space to Data Frame
#'
#' Calculates volumetric dead space (VD) in mL using the CO2-based method.
#'
#' @param data A data frame with ventilation measurements.
#' @param tidal_volume_ml Column name (as string) with tidal volume in mL. Must be numeric.
#' @param vco2_ml_min Column name (as string) with CO2 production in mL/min. Must be numeric.
#' @param paco2_mmHg Column name (as string) with arterial CO2 in mmHg. Must be numeric.
#' @param respiratory_rate Column name (as string) with respiratory rate in breaths/min. Must be numeric.
#' @param new_col Name for the new column (default: "dead_space_volume_ml").
#'
#' @return The input data frame with added VD column in mL.
#'
#' @details
#' **Formula:** VD = VT - (VCO2 / (PaCO2 × RR × 0.863))
#' 
#' Where:
#' - 0.863 = STPD gas conversion constant
#' - VCO2 is in mL/min
#' - PaCO2 is in mmHg
#' - RR is in breaths/min
#' 
#' **Normal range:** ~150 mL (anatomical dead space)  
#' **Physiological dead space** in healthy: 150-200 mL
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(
#'   vt = c(500, 450, 550),
#'   vco2 = c(200, 180, 220),
#'   paco2 = c(40, 42, 38),
#'   rr = c(14, 16, 12)
#' )
#' vent_data <- add_dead_space_volume(vent_data, "vt", "vco2", "paco2", "rr")
add_dead_space_volume <- function(data, tidal_volume_ml, vco2_ml_min, paco2_mmHg, 
                                   respiratory_rate, new_col = "dead_space_volume_ml") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  # Check columns exist
  if (!tidal_volume_ml %in% names(data)) {
    stop("Column '", tidal_volume_ml, "' not found in data frame.")
  }
  if (!vco2_ml_min %in% names(data)) {
    stop("Column '", vco2_ml_min, "' not found in data frame.")
  }
  if (!paco2_mmHg %in% names(data)) {
    stop("Column '", paco2_mmHg, "' not found in data frame.")
  }
  if (!respiratory_rate %in% names(data)) {
    stop("Column '", respiratory_rate, "' not found in data frame.")
  }
  
  # Get column values
  vt_col <- data[[tidal_volume_ml]]
  vco2_col <- data[[vco2_ml_min]]
  paco2_col <- data[[paco2_mmHg]]
  rr_col <- data[[respiratory_rate]]
  
  # Type checking
  if (!is.numeric(vt_col)) {
    stop("'", tidal_volume_ml, "' must be numeric (in mL). Currently: ", class(vt_col)[1])
  }
  if (!is.numeric(vco2_col)) {
    stop("'", vco2_ml_min, "' must be numeric (in mL/min). Currently: ", class(vco2_col)[1])
  }
  if (!is.numeric(paco2_col)) {
    stop("'", paco2_mmHg, "' must be numeric (in mmHg). Currently: ", class(paco2_col)[1])
  }
  if (!is.numeric(rr_col)) {
    stop("'", respiratory_rate, "' must be numeric (breaths/min). Currently: ", class(rr_col)[1])
  }
  
  # Check for zero values that would cause division by zero
  if (any(!is.na(paco2_col) & paco2_col == 0)) {
    stop("Found zero values in '", paco2_mmHg, "'. Cannot divide by zero.")
  }
  if (any(!is.na(rr_col) & rr_col == 0)) {
    stop("Found zero values in '", respiratory_rate, "'. Cannot divide by zero.")
  }
  
  # Calculate volumetric dead space
  # VD = VT - (VCO2 / (PaCO2 * RR * 0.863))
  data[[new_col]] <- vt_col - (vco2_col / (paco2_col * rr_col * 0.863))
  
  # Warning for unusual values
  if (any(!is.na(data[[new_col]]) & data[[new_col]] > vt_col * 0.8, na.rm = TRUE)) {
    warning("Some calculated VD values are > 80% of VT. Check your measurements.")
  }
  
  return(data)
}
