<div align="center">

# 🫁 PhysioHelper

### *Personal Physiological Parameter Toolkit for Critical Care Research*

[![R](https://img.shields.io/badge/R-%3E%3D%204.0-blue.svg)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Status: Active Development](https://img.shields.io/badge/Status-Active%20Development-green.svg)]()

</div>

---

## 📖 About

**PhysioHelper** is a personal collection of utility functions designed to save me from rewriting the same calculations across multiple research projects. These functions automate the derivation of common physiological parameters in critical care and respiratory medicine studies.

This package is a tool for my own workflow—nothing fancy, just practical functions that make data analysis more efficient and reproducible.

> *"Write once, use everywhere"* — and avoid copy-paste errors along the way.

## 🙏 Acknowledgments

Special thanks to **Dr. Patrick D. Collins, MD** for the initial adaptation of these functions and for the foundational script development that inspired this package.

---

## 📦 Installation

Install the development version directly from GitHub:

```r
# Install devtools if you haven't already
install.packages("devtools")

# Install PhysioHelper from GitHub
devtools::install_github("Kernel236/PhysioHelper")
```

---

## 🔧 Core Functions

All functions work by taking a data frame, calculating a derived variable, and adding it as a new column. Every function includes robust error checking with clear messages.

**NOTE:** Column names are passed as **strings** (with quotes).

### 🏋️ Body Weight

#### `add_pbw_devine(data, sex, height_m, new_col = "pbw_kg")`

Calculate **Predicted Body Weight (PBW)** using the Devine formula.

**Formula:**
- **Males:** PBW = 50 + 0.91 × (height<sub>cm</sub> - 152.4)
- **Females:** PBW = 45.5 + 0.91 × (height<sub>cm</sub> - 152.4)

```r
patients <- data.frame(id = 1:3, "c"("M", "F", "M"), "c"(1.75, 1.62, 1.80))
patients <- add_pbw_devine(patients, "sex", "height_m")
```

**Reference:** Devine BJ. Drug Intell Clin Pharm. 1974;8:650-655.

---

### 🫀 Respiratory Mechanics

#### `add_vt_per_pbw(data, tidal_volume_ml, pbw_kg, new_col = "vt_ml_per_kg_pbw")`

Normalize **tidal volume** to predicted body weight.

**Target:** 6-8 mL/kg for lung-protective ventilation

```r
vent_data <- add_vt_per_pbw(vent_data, "vt_ml", "pbw_kg")
```

---

#### `add_minute_ventilation(data, tidal_volume_ml, respiratory_rate, new_col = "minute_ventilation_L_min")`

Calculate **minute ventilation**.

**Formula:** V̇<sub>E</sub> = V<sub>T</sub> × RR

**Normal range:** 5-8 L/min

```r
vent_data <- add_minute_ventilation(vent_data, "vt_ml", "rr")
```

---

#### `add_static_compliance(data, tidal_volume_ml, plateau_pressure, peep, new_col = "static_compliance_ml_cmH2O")`

Calculate **static respiratory compliance**.

**Formula:** C<sub>stat</sub> = V<sub>T</sub> / (P<sub>plat</sub> - PEEP)

**Normal:** 50-100 mL/cmH₂O  
**ARDS:** < 40 mL/cmH₂O

```r
vent_data <- add_static_compliance(vent_data, "vt", "pplat", "peep")
```

---

#### `add_driving_pressure(data, plateau_pressure, peep, new_col = "driving_pressure_cmH2O")`

Calculate **driving pressure**.

**Formula:** ΔP = P<sub>plat</sub> - PEEP

**Target in ARDS:** < 15 cmH₂O

```r
vent_data <- add_driving_pressure(vent_data, "pplat", "peep")
```

**Reference:** Amato MBP et al. N Engl J Med. 2015;372(8):747-755.

---

### 💨 Gas Exchange & Dead Space

#### `add_paco2_mmhg(data, paco2_kpa, new_col = "paco2_mmHg")`

Convert **PaCO₂ from kPa to mmHg** (1 kPa = 7.5006 mmHg).

**Normal range:** 35-45 mmHg (4.7-6.0 kPa)

```r
abg_data <- add_paco2_mmhg(abg_data, paco2_kpa = paco2_kpa)
```

---

#### `add_alveolar_ventilation(data, vco2_ml_min, paco2_mmHg, new_col = "alveolar_ventilation_L_min")`

Calculate **alveolar ventilation**.

**Formula:** V̇<sub>A</sub> = (0.863 × V̇CO<sub>2</sub>) / PaCO<sub>2</sub>

Where V̇CO<sub>2</sub> is in mL/min and PaCO<sub>2</sub> is in mmHg.

```r
gas_data <- add_alveolar_ventilation(gas_data, vco2_ml_min = vco2, paco2_mmHg = paco2)
```

---

#### `add_dead_space_fraction(data, minute_ventilation_L_min, alveolar_ventilation_L_min, new_col = "dead_space_fraction")`

Calculate **physiological dead space**.

**Formula:** V<sub>D</sub>/V<sub>T</sub> = 1 - (V̇<sub>A</sub> / V̇<sub>E</sub>)

**Normal:** 0.20-0.35 (20-35%)  
**ARDS:** > 0.60 (60%)

```r
vent_data <- add_dead_space_fraction(vent_data, "ve", "va")
```

---

#### `add_dead_space_volume(data, tidal_volume_ml, vco2_ml_min, paco2_mmHg, respiratory_rate, new_col = "dead_space_volume_ml")`

Calculate **volumetric dead space** using CO₂ production.

**Formula:** V<sub>D</sub> = V<sub>T</sub> - (V̇CO<sub>2</sub> / (PaCO<sub>2</sub> × RR × 0.863))

**Normal:** ~150 mL (anatomical dead space)

```r
vent_data <- add_dead_space_volume(vent_data, "vt", "vco2", "paco2", "rr")
```

---

#### `add_ve_vco2_ratio(data, minute_ventilation_L_min, vco2_ml_min, new_col = "ve_vco2_ratio")`

Calculate **ventilatory efficiency**.

**Formula:** V̇<sub>E</sub>/V̇CO<sub>2</sub> = Minute Ventilation (L/min) / CO<sub>2</sub> Production (L/min)

**Normal:** 25-35 (higher = worse efficiency)

```r
vent_data <- add_ve_vco2_ratio(vent_data, minute_ventilation_L_min = ve, vco2_ml_min = vco2)
```

---

### 🩸 Oxygen Transport & Shunt

#### `add_arterial_oxygen_content(data, hemoglobin_g_dL, sao2_fraction, pao2_mmHg, new_col = "cao2_ml_per_dL")`

Calculate **arterial oxygen content**.

**Formula:** CaO<sub>2</sub> = (1.34 × Hb × SaO<sub>2</sub>) + (0.003 × PaO<sub>2</sub>)

Where:
- 1.34 = Hüfner constant (mL O<sub>2</sub> per g Hb)
- 0.003 = dissolved O<sub>2</sub> coefficient

**Normal:** 16-22 mL O<sub>2</sub>/dL

```r
abg_data <- add_arterial_oxygen_content(abg_data, hemoglobin_g_dL = hb, 
                                         sao2_fraction = sao2, pao2_mmHg = pao2)
```

---

#### `add_venous_oxygen_content(data, hemoglobin_g_dL, scvo2_fraction, pvO2_mmHg, new_col = "cvo2_ml_per_dL")`

Calculate **mixed venous oxygen content**.

**Formula:** CvO<sub>2</sub> = (1.34 × Hb × ScvO<sub>2</sub>) + (0.003 × PvO<sub>2</sub>)

**Normal:** 12-15 mL O<sub>2</sub>/dL

```r
cvl_data <- add_venous_oxygen_content(cvl_data, hemoglobin_g_dL = hb, 
                                       scvo2_fraction = scvo2, pvO2_mmHg = pvo2)
```

---

#### `add_capillary_oxygen_content(data, hemoglobin_g_dL, pao2_mmHg, new_col = "cco2_ml_per_dL")`

Calculate **ideal capillary oxygen content** (assuming 100% saturation).

**Formula:** CcO<sub>2</sub> = (1.34 × Hb × 1.00) + (0.003 × PaO<sub>2</sub>)

```r
abg_data <- add_capillary_oxygen_content(abg_data, hemoglobin_g_dL = hb, pao2_mmHg = pao2)
```

---

#### `add_shunt_fraction(data, cao2_ml_per_dL, cvo2_ml_per_dL, cco2_ml_per_dL, new_col = "shunt_fraction")`

Calculate **pulmonary shunt** using the Riley method.

**Formula:** Q<sub>s</sub>/Q<sub>t</sub> = (CcO<sub>2</sub> - CaO<sub>2</sub>) / (CcO<sub>2</sub> - CvO<sub>2</sub>)

**Normal:** < 10%  
**Pathological:** > 15%  
**ARDS:** > 30%

```r
gas_data <- add_shunt_fraction(gas_data, cao2_ml_per_dL = cao2, 
                                cvo2_ml_per_dL = cvo2, cco2_ml_per_dL = cco2)
```

**Reference:** Riley RL, Cournand A. J Appl Physiol. 1949;1(12):825-847.

---

#### `add_pf_ratio(data, pao2_mmHg, fio2_fraction, new_col = "pf_ratio")`

Calculate **PaO₂/FiO₂ ratio** for ARDS diagnosis.

**Formula:** P/F = PaO<sub>2</sub> / FiO<sub>2</sub>

**ARDS Severity (Berlin Criteria):**
- Mild: 200-300 mmHg
- Moderate: 100-200 mmHg  
- Severe: < 100 mmHg

**Normal (room air):** ~400-500 mmHg

```r
abg_data <- add_pf_ratio(abg_data, pao2_mmHg = pao2, fio2_fraction = fio2)
```

**Reference:** ARDS Definition Task Force. JAMA. 2012;307(23):2526-2533.

---

#### `add_aa_gradient(data, fio2_fraction, pao2_mmHg, paco2_mmHg, barometric_pressure_mmHg = 760, new_col = "aa_gradient_mmHg")`

Calculate **alveolar-arterial oxygen gradient**.

**Alveolar Gas Equation:**  
PAO<sub>2</sub> = (FiO<sub>2</sub> × [P<sub>atm</sub> - 47]) - (PaCO<sub>2</sub> / 0.8)

**A-a Gradient:**  
A-a = PAO<sub>2</sub> - PaO<sub>2</sub>

**Normal:** 5-10 mmHg (room air, young adults)  
**Age-adjusted:** (Age/4) + 4 mmHg

```r
abg_data <- add_aa_gradient(abg_data, "fio2", "pao2", "paco2")
```

---

## 📊 Plot Label Functions

Helper functions to create mathematical expression labels for ggplot2:

### `physio_label(parameter)`

Generate mathematical expressions for plot labels:

```r
library(ggplot2)

# Use in ggplot
ggplot(data, aes(x = time, y = pf_ratio)) +
  geom_line() +
  ylab(physio_label("pf_ratio"))  # Shows: PaO₂/FiO₂ (mmHg)

# Available parameters:
physio_label("shunt_fraction")  # Qs/Qt
physio_label("cao2")             # CaO₂ (mL/dL)
physio_label("compliance")       # Cstat (mL/cmH₂O)
physio_label("dead_space")       # VD/VT
physio_label("ve_vco2")          # V̇E/V̇CO₂
```

### `physio_formula(parameter)`

Get formula expressions for annotations:

```r
# Add formula to plot
ggplot(data, aes(x = hb, y = cao2)) +
  geom_point() +
  annotate("text", x = 10, y = 15, 
           label = physio_formula("cao2"), parse = TRUE)
# Shows: CaO₂ = (1.34 × Hb × SaO₂) + (0.003 × PaO₂)
```

---

## 💡 Complete Workflow Example

```r
library(PhysioHelper)
library(dplyr)

# Sample ICU patient data
patients <- data.frame(
  id = 1:3,
  sex = c("M", "F", "M"),
  height_m = c(1.75, 1.62, 1.80),
  # Ventilator data
  vt_ml = c(450, 400, 500),
  rr = c(14, 16, 12),
  pplat = c(25, 28, 24),
  peep = c(10, 10, 8),
  fio2 = c(0.60, 0.50, 0.40),
  # Metabolic data
  vco2 = c(200, 180, 220),
  # Blood gas data
  paco2_kpa = c(5.3, 5.8, 5.0),
  pao2 = c(80, 95, 120),
  sao2 = c(0.94, 0.96, 0.98),
  # Central line data
  hb = c(12, 10, 14),
  scvo2 = c(0.65, 0.60, 0.70),
  pvo2 = c(38, 35, 42)
)

# Calculate ALL derived physiological parameters in one pipeline
results <- patients %>%
  # Body weight
  add_pbw_devine(sex = sex, "height_m") %>%
  
  # Respiratory mechanics
  add_vt_per_pbw(tidal_volume_ml = vt_ml, "pbw_kg") %>%
  add_minute_ventilation(tidal_volume_ml = vt_ml, "rr") %>%
  add_static_compliance(tidal_volume_ml = vt_ml, 
                        plateau_pressure = pplat, "peep") %>%
  add_driving_pressure(plateau_pressure = pplat, "peep") %>%
  
  # Gas exchange
  add_paco2_mmhg(paco2_kpa = paco2_kpa) %>%
  add_alveolar_ventilation(vco2_ml_min = vco2, paco2_mmHg = paco2_mmHg) %>%
  add_dead_space_fraction(minute_ventilation_L_min = minute_ventilation_L_min, 
                          alveolar_ventilation_L_min = alveolar_ventilation_L_min) %>%
  add_ve_vco2_ratio(minute_ventilation_L_min = minute_ventilation_L_min, 
                    vco2_ml_min = vco2) %>%
  
  # Oxygenation indices
  add_pf_ratio(pao2_mmHg = pao2, fio2_fraction = fio2) %>%
  add_aa_gradient(fio2_fraction = fio2, pao2_mmHg = pao2, paco2_mmHg = paco2_mmHg) %>%
  
  # Oxygen transport
  add_arterial_oxygen_content(hemoglobin_g_dL = hb, sao2_fraction = sao2, pao2_mmHg = pao2) %>%
  add_venous_oxygen_content(hemoglobin_g_dL = hb, scvo2_fraction = scvo2, pvO2_mmHg = pvo2) %>%
  add_capillary_oxygen_content(hemoglobin_g_dL = hb, pao2_mmHg = pao2) %>%
  add_shunt_fraction(cao2_ml_per_dL = cao2_ml_per_dL,
                     cvo2_ml_per_dL = cvo2_ml_per_dL,
                     cco2_ml_per_dL = cco2_ml_per_dL)

# View comprehensive physiological profile
print(results)
```

This gives you a complete physiological snapshot including:
- Lung-protective ventilation metrics (VT/PBW, ΔP, Cstat)
- Gas exchange efficiency (VD/VT, V̇E/V̇CO₂)
- Oxygenation severity (P/F ratio, A-a gradient)
- Intrapulmonary shunt (Qs/Qt)

---

## 📝 Development Roadmap

- [x] Body weight calculations (Devine formula)
- [x] Respiratory mechanics (compliance, driving pressure, VT/PBW)
- [x] Gas exchange & dead space (VD/VT, V̇A, V̇E/V̇CO₂)
- [x] Oxygen transport (CaO₂, CvO₂, CcO₂)
- [x] Shunt fraction (Riley method)
- [x] Oxygenation indices (P/F ratio, A-a gradient)
- [ ] Oxygen delivery and consumption (DO₂, VO₂, O₂ER)
- [ ] Respiratory work and effort (WOB, PTP)
- [ ] Hemodynamic calculations (SVR, PVR, cardiac output)
- [ ] Unit tests with `testthat`

---

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details.

---

