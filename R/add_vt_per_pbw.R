#' Add Tidal Volume per Predicted Body Weight to Data Frame
#'
#' Calculates and adds normalized tidal volume (VT/PBW) in mL/kg to your data.
#' Key parameter for assessing lung-protective ventilation.
#'
#' @param data A data frame with ventilator parameters.
#' @param tidal_volume_ml Column name (as string) with tidal volume in mL. Must be numeric.
#' @param pbw_kg Column name (as string) with predicted body weight in kg. Must be numeric.
#' @param new_col Name for the new column (default: "vt_ml_per_kg_pbw").
#'
#' @return The input data frame with added VT/PBW column in mL/kg.
#'
#' @details
#' **Target for lung-protective ventilation:** 6-8 mL/kg PBW
#'
#' @references
#' ARDS Network. N Engl J Med. 2000;342(18):1301-1308.
#'
#' @export
#'
#' @examples
#' vent_data <- data.frame(vt_ml = c(400, 500), pbw_kg = c(65, 75))
#' vent_data <- add_vt_per_pbw(vent_data, "vt_ml", "pbw_kg")
add_vt_per_pbw <- function(data, tidal_volume_ml, pbw_kg, new_col = "vt_ml_per_kg_pbw") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  if (!tidal_volume_ml %in% names(data)) {
    stop("Column '", tidal_volume_ml, "' not found in data frame.")
  }
  if (!pbw_kg %in% names(data)) {
    stop("Column '", pbw_kg, "' not found in data frame.")
  }
  
  vt_col <- data[[tidal_volume_ml]]
  pbw_col <- data[[pbw_kg]]
  
  if (!is.numeric(vt_col)) {
    stop("'", tidal_volume_ml, "' must be numeric (in mL). Currently: ", class(vt_col)[1])
  }
  if (!is.numeric(pbw_col)) {
    stop("'", pbw_kg, "' must be numeric (in kg). Currently: ", class(pbw_col)[1])
  }
  
  # Check for zeros in PBW (would cause division by zero)
  if (any(!is.na(pbw_col) & pbw_col == 0)) {
    stop("Found zero values in '", pbw_kg, "'. Cannot divide by zero.")
  }
  
  data[[new_col]] <- vt_col / pbw_col
  
  return(data)
}
