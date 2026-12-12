## =====================================================================
## Función de reacción fiscal de Bohn (1998): SPNF ecuatoriano, 2000-2025
## Material suplementario de Arguello Alvarado y Bustos Chiliquinga,
## "Del shock petrolero a la sostenibilidad fiscal: trayectoria, ajuste y
## restricciones de la política fiscal ecuatoriana, 2000-2025",
## Cuestiones Económicas (Banco Central del Ecuador).
##
## Uso, desde la carpeta raíz del repositorio:
##   Rscript run_all.R                     # baseline: serie de deuda homogénea
##   BOHN_DEBT=bce BOHN_OUT=outputs_bce Rscript run_all.R   # serie del BCE sin ajustar
## Después, las figuras:  python python/figuras.py
## =====================================================================

rm(list = ls())
options(stringsAsFactors = FALSE, width = 160, warn = 1)
if (!file.exists("run_all.R")) stop("Ejecute el script desde la carpeta raíz del repositorio.")

pasos <- c("00_config.R",                 # parámetros, paquetes, utilidades
           "01_datos.R",                  # lectura de fuentes, deuda homogénea, Tabla C.1 e insumo de la Figura D.2
           "02_variables.R",              # bpnp, Δpb, r implícita, tasas efectivas, ASF
           "03_brecha.R",                 # HP, Hamilton, MA(5), HP-nivel; Tabla 4
           "04_inferencia_funciones.R",   # HAC y bootstrap (solo funciones)
           "05_modelos.R",                # Modelos 1-3 e inferencia; Tabla 6
           "06_diagnosticos.R",           # Tabla 5 y Tabla A.1
           "07_robustez_rho.R",           # Tabla 7
           "08_quiebres.R",               # Tabla 8 y Tabla B.1
           "09_ciclicidad.R",             # Tabla 9
           "10_sostenibilidad.R",         # Tabla 10 y Tabla B.2
           "11_tasas.R",                  # Tabla 3
           "12_exportar.R")               # Excel, sessionInfo y resumen
for (p in pasos) {
  cat("\n>>> ", p, "\n", sep = "")
  source(file.path("R", p), encoding = "UTF-8")
}
