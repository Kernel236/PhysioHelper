#' Calculate Predicted Body Weight Using Devine Formula
#'
#' Adds a column with predicted body weight (PBW) to your data frame using the
#' Devine formula. Commonly used in critical care to calculate ideal tidal volumes.
#'
#' @param data A data frame with patient demographic data.
#' @param sex Column name (as string) with biological sex. Must contain "M"/"F" or "Male"/"Female".
#' @param height_m Column name (as string) with height in meters. Must be numeric.
#' @param new_col Name for the new column (default: "pbw_kg").
#'
#' @return The input data frame with added PBW column in kg.
#'
#' @details
#' **Devine Formula:**
#' - Males: PBW = 50 + 0.91 × (height_cm - 152.4)
#' - Females: PBW = 45.5 + 0.91 × (height_cm - 152.4)
#'
#' @references
#' Devine BJ. Gentamicin therapy. Drug Intell Clin Pharm. 1974;8:650-655.
#'
#' @export
#'
#' @examples
#' patients <- data.frame(
#'   id = 1:3,
#'   sex = c("M", "F", "M"),
#'   height_m = c(1.75, 1.62, 1.80)
#' )
#' 
#' # Add PBW column
#' patients <- add_pbw_devine(patients, "sex", "height_m")
add_pbw_devine <- function(data, sex, height_m, new_col = "pbw_kg") {
  
  # Input validation
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  # Check columns exist
  if (!sex %in% names(data)) {
    stop("Column '", sex, "' not found in data frame.")
  }
  if (!height_m %in% names(data)) {
    stop("Column '", height_m, "' not found in data frame.")
  }
  
  # Get column values
  sex_col <- data[[sex]]
  height_col <- data[[height_m]]
  
  # Check sex column is character
  if (!is.character(sex_col)) {
    stop("Column '", sex, "' must be character type (e.g., 'M', 'F'). Currently: ", class(sex_col)[1])
  }
  
  # Check height column is numeric
  if (!is.numeric(height_col)) {
    stop("Column '", height_m, "' must be numeric (in meters). Currently: ", class(height_col)[1])
  }
  
  # Check for reasonable height values (0.5m to 2.5m)
  if (any(!is.na(height_col) & (height_col < 0.5 | height_col > 2.5))) {
    warning("Some height values seem unrealistic (< 0.5m or > 2.5m). Check units are in meters.")
  }
  
  # Calculate PBW
  height_cm <- height_col * 100
  pbw <- ifelse(
    sex_col %in% c("M", "Male", "m", "male"),
    50 + 0.91 * (height_cm - 152.4),
    45.5 + 0.91 * (height_cm - 152.4)
  )
  
  # Add to data frame
  data[[new_col]] <- pbw
  
  return(data)
}
