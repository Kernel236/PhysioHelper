#' Add Driving Pressure to Data Frame
#'
#' Calculates and adds driving pressure (ΔP) in cmH2O to your data.
#' Key predictor of mortality in ARDS.
#'
#' @param data A data frame with ventilator parameters.
#' @param plateau_pressure Column name (as string) with plateau pressure in cmH2O. Must be numeric.
#' @param peep Column name (as string) with PEEP in cmH2O. Must be numeric.
#' @param new_col Name for the new column (default: "driving_pressure_cmH2O").
#'
#' @return The input data frame with added ΔP column in cmH2O.
#'
#' @details
#' **Formula:** ΔP = Pplat - PEEP
#' 
#' **Target in ARDS:** < 15 cmH2O for lung protection
#'
#' @references
#' Amato MBP et al. N Engl J Med. 2015;372(8):747-755.
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(pplat = c(28, 25, 30), peep = c(10, 12, 10))
#' vent_data <- add_driving_pressure(vent_data, "pplat", "peep")
add_driving_pressure <- function(data, plateau_pressure, peep, new_col = "driving_pressure_cmH2O") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!plateau_pressure %in% names(data)) {
    stop("Column '", plateau_pressure, "' not found in data frame.")
  }
  
  if (!peep %in% names(data)) {
    stop("Column '", peep, "' not found in data frame.")
  }
  pplat_col <- data[[plateau_pressure]]
  peep_col <- data[[peep]]
  
  if (!is.numeric(pplat_col)) {
    stop("'", plateau_pressure, "' must be numeric (in cmH2O). Currently: ", class(pplat_col)[1])
  }
  
  if (!is.numeric(peep_col)) {
    stop("'", peep, "' must be numeric (in cmH2O). Currently: ", class(peep_col)[1])
  }
  
  driving_p <- pplat_col - peep_col
  
  # Warning for concerning values
  if (any(!is.na(driving_p) & driving_p > 20)) {
    warning("Some driving pressures > 20 cmH2O detected. High risk for VILI.")
  }
  
  data[[new_col]] <- driving_p
  
  return(data)
}
