#' Add Minute Ventilation to Data Frame
#'
#' Calculates and adds minute ventilation (VE) in L/min to your data.
#'
#' @param data A data frame with ventilator parameters.
#' @param tidal_volume_ml Column name (as string) with tidal volume in mL. Must be numeric.
#' @param respiratory_rate Column name (as string) with respiratory rate in breaths/min. Must be numeric.
#' @param new_col Name for the new column (default: "minute_ventilation_L_min").
#'
#' @return The input data frame with added VE column in L/min.
#'
#' @details
#' **Formula:** V̇E = VT × RR
#' 
#' **Normal range:** 5-8 L/min in healthy adults at rest
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(vt = c(450, 500), rr = c(14, 12))
#' vent_data <- add_minute_ventilation(vent_data, "vt", "rr")
add_minute_ventilation <- function(data, tidal_volume_ml, respiratory_rate, 
                                   new_col = "minute_ventilation_L_min") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  if (!tidal_volume_ml %in% names(data)) {
    stop("Column '", tidal_volume_ml, "' not found in data frame.")
  }
  if (!respiratory_rate %in% names(data)) {
    stop("Column '", respiratory_rate, "' not found in data frame.")
  }
  
  vt_col <- data[[tidal_volume_ml]]
  rr_col <- data[[respiratory_rate]]
  
  if (!is.numeric(vt_col)) {
    stop("'", tidal_volume_ml, "' must be numeric (in mL). Currently: ", class(vt_col)[1])
  }
  if (!is.numeric(rr_col)) {
    stop("'", respiratory_rate, "' must be numeric (breaths/min). Currently: ", class(rr_col)[1])
  }
  
  # Warning for unrealistic values
  if (any(!is.na(rr_col) & (rr_col < 4 | rr_col > 60))) {
    warning("Some respiratory rate values seem unrealistic (< 4 or > 60 breaths/min).")
  }
  
  data[[new_col]] <- (vt_col / 1000) * rr_col
  
  return(data)
}
