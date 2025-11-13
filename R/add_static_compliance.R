#' Add Static Respiratory Compliance to Data Frame
#'
#' Calculates and adds static compliance (Cstat) in mL/cmH2O to your data.
#'
#' @param data A data frame with ventilator parameters.
#' @param tidal_volume_ml Column name (as string) with tidal volume in mL. Must be numeric.
#' @param plateau_pressure Column name (as string) with plateau pressure in cmH2O. Must be numeric.
#' @param peep Column name (as string) with PEEP in cmH2O. Must be numeric.
#' @param new_col Name for the new column (default: "static_compliance_ml_cmH2O").
#'
#' @return The input data frame with added Cstat column in mL/cmH2O.
#'
#' @details
#' **Formula:** Cstat = VT / (Pplat - PEEP)
#' 
#' **Normal range:** 50-100 mL/cmH2O  
#' **ARDS:** typically < 40 mL/cmH2O
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(vt = c(400, 450), pplat = c(28, 25), peep = c(10, 10))
#' vent_data <- add_static_compliance(vent_data, "vt", 
#'                                     "pplat", "peep")
add_static_compliance <- function(data, tidal_volume_ml, plateau_pressure, peep,
                                  new_col = "static_compliance_ml_cmH2O") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!tidal_volume_ml %in% names(data)) {
    stop("Column '", tidal_volume_ml, "' not found in data frame.")
  }
  
  if (!plateau_pressure %in% names(data)) {
    stop("Column '", plateau_pressure, "' not found in data frame.")
  }
  
  if (!peep %in% names(data)) {
    stop("Column '", peep, "' not found in data frame.")
  }
  vt_col <- data[[tidal_volume_ml]]
  pplat_col <- data[[plateau_pressure]]
  peep_col <- data[[peep]]
  
  if (!is.numeric(vt_col)) {
    stop("'", tidal_volume_ml, "' must be numeric (in mL). Currently: ", class(vt_col)[1])
  }
  
  if (!is.numeric(pplat_col)) {
    stop("'", plateau_pressure, "' must be numeric (in cmH2O). Currently: ", class(pplat_col)[1])
  }
  
  if (!is.numeric(peep_col)) {
    stop("'", peep, "' must be numeric (in cmH2O). Currently: ", class(peep_col)[1])
  }
  
  # Check driving pressure is positive
  driving_p <- pplat_col - peep_col
  if (any(!is.na(driving_p) & driving_p <= 0)) {
    warning("Some driving pressures (Pplat - PEEP) are zero or negative. Check your data.")
  }
  
  data[[new_col]] <- vt_col / (pplat_col - peep_col)
  
  return(data)
}
