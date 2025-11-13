#' Add Alveolar-Arterial Oxygen Gradient to Data Frame
#'
#' Calculates A-a gradient, used to assess gas exchange efficiency.
#'
#' @param data A data frame with blood gas values.
#' @param fio2_fraction Column name (as string) with FiO2 as fraction (0-1). Must be numeric.
#' @param pao2_mmHg Column name (as string) with arterial PO2 in mmHg. Must be numeric.
#' @param paco2_mmHg Column name (as string) with arterial PCO2 in mmHg. Must be numeric.
#' @param barometric_pressure_mmHg Barometric pressure in mmHg (default: 760 at sea level).
#' @param new_col Name for the new column (default: "aa_gradient_mmHg").
#'
#' @return The input data frame with added A-a gradient column in mmHg.
#'
#' @details
#' **Alveolar Gas Equation:**
#' 
#' PAO2 = (FiO2 * (Patm - 47)) - (PaCO2 / 0.8)
#' 
#' **A-a Gradient:** 
#' 
#' A-a = PAO2 - PaO2
#' 
#' **Normal values:**
#' - Young adults (room air): 5-10 mmHg
#' - Age-adjusted: (Age/4) + 4 mmHg
#' 
#' **Elevated in:** V/Q mismatch, shunt, diffusion defect
#'
#' @export
#'
#' @examples
#' abg_data <- data.frame(
#'   fio2 = c(0.21, 0.40, 0.60),
#'   pao2 = c(90, 85, 95),
#'   paco2 = c(40, 42, 38)
#' )
#' abg_data <- add_aa_gradient(abg_data, "fio2", 
#'                              "pao2", "paco2")
add_aa_gradient <- function(data, fio2_fraction, pao2_mmHg, paco2_mmHg,
                            barometric_pressure_mmHg = 760,
                            new_col = "aa_gradient_mmHg") {
  
  if (!is.data.frame(data)) {
    stop("'data' must be a data frame. You provided: ", class(data)[1])
  }
  
  
  if (!fio2_fraction %in% names(data)) {
    stop("Column '", fio2_fraction, "' not found in data frame.")
  }
  
  if (!pao2_mmHg %in% names(data)) {
    stop("Column '", pao2_mmHg, "' not found in data frame.")
  }
  
  if (!paco2_mmHg %in% names(data)) {
    stop("Column '", paco2_mmHg, "' not found in data frame.")
  }
  fio2_col <- data[[fio2_fraction]]
  pao2_col <- data[[pao2_mmHg]]
  paco2_col <- data[[paco2_mmHg]]
  
  if (!is.numeric(fio2_col)) {
    stop("'", fio2_fraction, "' must be numeric (as fraction 0-1). Currently: ", class(fio2_col)[1])
  }
  
  if (!is.numeric(pao2_col)) {
    stop("'", pao2_mmHg, "' must be numeric (in mmHg). Currently: ", class(pao2_col)[1])
  }
  
  if (!is.numeric(paco2_col)) {
    stop("'", paco2_mmHg, "' must be numeric (in mmHg). Currently: ", class(paco2_col)[1])
  }
  
  # Calculate alveolar PO2
  pao2_alveolar <- (fio2_col * (barometric_pressure_mmHg - 47)) - (paco2_col / 0.8)
  
  # Calculate A-a gradient
  data[[new_col]] <- pao2_alveolar - pao2_col
  
  return(data)
}
