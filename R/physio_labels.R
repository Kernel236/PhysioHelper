#' Create Expression Labels for Physiological Parameters
#'
#' Automatically generates mathematical expression labels for ggplot2 based on
#' column names. Recognizes common physiological parameter patterns.
#'
#' @param parameter Character string with the column name or parameter type.
#'   The function intelligently matches partial names (e.g., "pf_ratio", "pf", 
#'   or any column ending in "_pf_ratio").
#'
#' @return An expression object suitable for ggplot2 labels.
#'
#' @details
#' This function uses pattern matching to identify the parameter type and return
#' the appropriate mathematical expression. It handles:
#' - Exact matches (e.g., "pf_ratio")
#' - Partial matches (e.g., "pf" matches P/F ratio)
#' - Column suffixes (e.g., "patient_cao2" matches CaO2)
#' 
#' If no match is found, returns the original parameter name.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' library(ggplot2)
#' 
#' # Direct usage in ggplot - just pass your column name
#' ggplot(data, aes(x = time, y = pf_ratio)) +
#'   geom_line() +
#'   ylab(physio_label("pf_ratio"))
#' 
#' # Works with partial names
#' ggplot(data, aes(x = hb, y = cao2)) +
#'   geom_point() +
#'   ylab(physio_label("cao2"))  # Automatically shows: CaO2 (mL/dL)
#' 
#' # Works with your custom column names
#' ggplot(data, aes(x = time, y = patient_shunt_fraction)) +
#'   geom_line() +
#'   ylab(physio_label("patient_shunt_fraction"))  # Shows: Qs/Qt
#' }
physio_label <- function(parameter) {
  
  # Define label patterns - order matters (most specific first)
  labels <- list(
    # Body weight
    list(pattern = "pbw|predicted.*body.*weight", 
         label = expression(paste("PBW (kg)"))),
    
    # Respiratory mechanics
    list(pattern = "vt.*pbw|tidal.*volume.*pbw",
         label = expression(paste(V[T], "/PBW (mL/kg)"))),
    list(pattern = "^vt$|tidal.*volume",
         label = expression(paste(V[T], " (mL)"))),
    list(pattern = "minute.*vent|^ve$|v_e",
         label = expression(paste(dot(V)[E], " (L/min)"))),
    list(pattern = "compliance|cstat|c_stat",
         label = expression(paste(C[stat], " (mL/cmH"[2], "O)"))),
    list(pattern = "driving.*press|delta.*p|dp",
         label = expression(paste(Delta, "P (cmH"[2], "O)"))),
    list(pattern = "pplat|plateau.*press",
         label = expression(paste("P"[plat], " (cmH"[2], "O)"))),
    list(pattern = "^peep$",
         label = expression(paste("PEEP (cmH"[2], "O)"))),
    list(pattern = "^rr$|resp.*rate|respiratory.*rate",
         label = expression(paste("RR (breaths/min)"))),
    
    # Gas exchange
    list(pattern = "paco2.*mmhg|paco2$",
         label = expression(paste("PaCO"[2], " (mmHg)"))),
    list(pattern = "paco2.*kpa",
         label = expression(paste("PaCO"[2], " (kPa)"))),
    list(pattern = "alveolar.*vent|v_a|va$",
         label = expression(paste(dot(V)[A], " (L/min)"))),
    list(pattern = "dead.*space.*frac|vd.*vt|vd_vt",
         label = expression(paste(V[D], "/", V[T]))),
    list(pattern = "dead.*space.*vol",
         label = expression(paste(V[D], " (mL)"))),
    list(pattern = "ve.*vco2|vent.*eff",
         label = expression(paste(dot(V)[E], "/", dot(V), "CO"[2]))),
    list(pattern = "vco2",
         label = expression(paste(dot(V), "CO"[2], " (mL/min)"))),
    
    # Oxygen transport
    list(pattern = "cao2|arterial.*o2.*content",
         label = expression(paste("CaO"[2], " (mL/dL)"))),
    list(pattern = "cvo2|venous.*o2.*content",
         label = expression(paste("CvO"[2], " (mL/dL)"))),
    list(pattern = "cco2|capillary.*o2.*content",
         label = expression(paste("CcO"[2], " (mL/dL)"))),
    
    # Shunt and oxygenation
    list(pattern = "shunt|qs.*qt|qs_qt",
         label = expression(paste(Q[s], "/", Q[t]))),
    list(pattern = "pf.*ratio|p.*f.*ratio|pao2.*fio2",
         label = expression(paste("PaO"[2], "/FiO"[2], " (mmHg)"))),
    list(pattern = "aa.*grad|a.*a.*gradient",
         label = expression(paste("A-a O"[2], " gradient (mmHg)"))),
    
    # Blood gases
    list(pattern = "^pao2$|pao2.*mmhg",
         label = expression(paste("PaO"[2], " (mmHg)"))),
    list(pattern = "^pvo2$|pvo2.*mmhg",
         label = expression(paste("PvO"[2], " (mmHg)"))),
    list(pattern = "^sao2$|arterial.*sat",
         label = expression(paste("SaO"[2], " (%)"))),
    list(pattern = "scvo2|venous.*sat",
         label = expression(paste("ScvO"[2], " (%)"))),
    list(pattern = "^fio2$",
         label = expression(paste("FiO"[2]))),
    
    # Hemoglobin
    list(pattern = "^hb$|hemoglobin",
         label = expression(paste("Hemoglobin (g/dL)")))
  )
  
  # Convert to lowercase for matching
  param_lower <- tolower(parameter)
  
  # Try to find a match
  for (item in labels) {
    if (grepl(item$pattern, param_lower, perl = TRUE)) {
      return(item$label)
    }
  }
  
  # If no match found, return the original parameter as fallback
  return(parameter)
}


#' Create Multiple Expression Labels
#'
#' Convenience function to create multiple labels at once.
#'
#' @param ... Character strings of parameter names.
#'
#' @return A named list of expression objects.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' labels <- physio_labels("pf_ratio", "shunt_fraction", "cao2")
#' 
#' ggplot(data, aes(x = time, y = pf_ratio)) +
#'   geom_line() +
#'   ylab(labels$pf_ratio)
#' }
physio_labels <- function(...) {
  params <- c(...)
  result <- lapply(params, physio_label)
  names(result) <- params
  return(result)
}


#' Create Formula Expression for Parameter
#'
#' Returns the mathematical formula for a physiological parameter as an expression.
#'
#' @param parameter Character string specifying the physiological parameter.
#'
#' @return An expression object with the formula.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Use in plot annotations
#' ggplot(data, aes(x = hb, y = cao2)) +
#'   geom_point() +
#'   annotate("text", x = 10, y = 15, label = physio_formula("cao2"), parse = TRUE)
#' }
physio_formula <- function(parameter) {
  
  formulas <- list(
    "pbw_male" = expression(paste("PBW = 50 + 0.91 \u00d7 (height"[cm], " - 152.4)")),
    "pbw_female" = expression(paste("PBW = 45.5 + 0.91 \u00d7 (height"[cm], " - 152.4)")),
    "vt_pbw" = expression(paste(V[T], "/PBW = ", V[T], " / PBW")),
    "minute_ventilation" = expression(paste(dot(V)[E], " = ", V[T], " \u00d7 RR")),
    "compliance" = expression(paste(C[stat], " = ", V[T], " / (P"[plat], " - PEEP)")),
    "driving_pressure" = expression(paste(Delta, "P = P"[plat], " - PEEP")),
    "alveolar_ventilation" = expression(paste(dot(V)[A], " = (0.863 \u00d7 ", dot(V), "CO"[2], ") / PaCO"[2])),
    "dead_space" = expression(paste(V[D], "/", V[T], " = 1 - (", dot(V)[A], " / ", dot(V)[E], ")")),
    "ve_vco2" = expression(paste(dot(V)[E], "/", dot(V), "CO"[2], " = ", dot(V)[E], " / ", dot(V), "CO"[2])),
    "cao2" = expression(paste("CaO"[2], " = (1.34 \u00d7 Hb \u00d7 SaO"[2], ") + (0.003 \u00d7 PaO"[2], ")")),
    "cvo2" = expression(paste("CvO"[2], " = (1.34 \u00d7 Hb \u00d7 ScvO"[2], ") + (0.003 \u00d7 PvO"[2], ")")),
    "cco2" = expression(paste("CcO"[2], " = (1.34 \u00d7 Hb \u00d7 1.00) + (0.003 \u00d7 PaO"[2], ")")),
    "shunt_fraction" = expression(paste(Q[s], "/", Q[t], " = (CcO"[2], " - CaO"[2], ") / (CcO"[2], " - CvO"[2], ")")),
    "pf_ratio" = expression(paste("P/F = PaO"[2], " / FiO"[2])),
    "aa_gradient" = expression(paste("A-a = PAO"[2], " - PaO"[2]))
  )
  
  if (!parameter %in% names(formulas)) {
    warning(sprintf("Formula for '%s' not available.", parameter))
    return(parameter)
  }
  
  return(formulas[[parameter]])
}
