## =====================================================================
## 01_datos.R  Lectura de las fuentes, validación y panel (Tabla C.1)
## =====================================================================
## Cada archivo de data/ corresponde a una fuente (ver data/README.md).
## Este script no contiene datos: solo los lee, los valida y los une.

leer <- function(archivo) {
  x <- read.csv(file.path(DATA_DIR, archivo), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
  stopifnot("anio" %in% names(x), !anyDuplicated(x$anio))
  x
}
bce      <- leer("bce_spnf_panel.csv")           # pb, deuda_bce, oil, g_pib (% PIB y %)
pibn     <- leer("bce_pib_nominal.csv")          # PIB nominal (MUSD)
defl     <- leer("bm_deflactor_pib.csv")         # inflación del deflactor del PIB (%)
paredes  <- leer("paredes2023_tabla4.csv")       # deuda total e intereses del GC, 2001-2019
int_bce  <- leer("bce_intereses_2020_2025.csv")  # intereses del GC y del SPNF, 2020-2025
mf2000   <- leer("mf2009_deuda_total_2000.csv")  # deuda total 2000 (variante de robustez)

## Validación de cobertura: 2000-2025 sin huecos en las series del panel
ANIOS <- 2000:2025
for (nm in c("bce", "pibn", "defl")) {
  x <- get(nm)
  if (!identical(sort(x$anio), ANIOS)) stop("Cobertura incompleta en ", nm)
  if (anyNA(x[setdiff(names(x), "anio")])) stop("Valores faltantes en ", nm)
}
stopifnot(identical(paredes$anio, 2001:2019), identical(int_bce$anio, 2020:2025))

## Panel unido (orden cronológico)
df <- Reduce(function(a, b) merge(a, b, by = "anio"), list(bce, pibn, defl))
df <- df[order(df$anio), ]; rownames(df) <- NULL
names(df)[names(df) == "pib_nom_musd"]   <- "pib_nom"
names(df)[names(df) == "infl_deflactor"] <- "infl_def"
n <- nrow(df)
df$obs <- ""
df$obs[df$anio == 2016] <- "Terremoto"
df$obs[df$anio == 2020] <- "Covid-19 (D2020 = 1)"

## ── Serie de deuda homogénea (Sección 3.2 del artículo) ────────────────
## La serie del BCE coincide con la deuda CONSOLIDADA del MEF en 2015-2017 y con la
## AGREGADA en los demás años. La serie homogénea reemplaza 2015-2017 por la deuda
## pública total de Paredes et al. (2023) sobre el PIB nominal del BCE.
ix_p <- match(paredes$anio, df$anio)
df$deuda_P  <- NA_real_
df$deuda_P[ix_p] <- 100 * paredes$deuda_total_musd / df$pib_nom[ix_p]   # agregada / PIB nominal vigente
df$deuda_adj <- ifelse(df$anio %in% ADJ_YEARS, df$deuda_P, df$deuda_bce)

## Variante de robustez: deuda agregada sobre PIB nominal vigente (2000-2019) y BCE (2020-2025).
## Requiere la deuda total de 2000 en MUSD (Ministerio de Finanzas del Ecuador, 2009).
df$deuda_agr <- ifelse(df$anio %in% 2001:2019, df$deuda_P, df$deuda_bce)
HAY_AGR <- !is.na(mf2000$deuda_total_musd[mf2000$anio == 2000])
if (HAY_AGR) {
  df$deuda_agr[df$anio == 2000] <- 100 * mf2000$deuda_total_musd[mf2000$anio == 2000] / df$pib_nom[df$anio == 2000]
} else {
  df$deuda_agr <- NA_real_
  message("AVISO: falta la deuda total de 2000 en data/mf2009_deuda_total_2000.csv; ",
          "se omite la variante 'deuda agregada sobre PIB nominal vigente' de la Tabla 7.")
}

## Serie del baseline
df$deuda <- if (DEBT_SERIES == "homogenea") df$deuda_adj else df$deuda_bce
cat(sprintf("Serie de deuda del baseline: %s\n", DEBT_SERIES))

## Tabla C.1: panel de datos
guardar("TC1_panel_datos", df[, c("anio", "pb", "deuda", "deuda_bce", "oil", "g_pib", "pib_nom", "infl_def", "obs")])

## Cobertura de la serie de deuda (Figura D.2 y rangos de la Sección 3.2)
cob <- data.frame(anio = paredes$anio, deuda_BCE = df$deuda_bce[ix_p], deuda_Paredes_PIBnom = df$deuda_P[ix_p])
cob$diferencia   <- cob$deuda_Paredes_PIBnom - cob$deuda_BCE
cob$en_ADJ_YEARS <- ifelse(cob$anio %in% ADJ_YEARS, "Sí", "")
mostrar("COBERTURA DE LA DEUDA (Figura D.2): Paredes et al. (MUSD) / PIB nominal frente a BCE (% PIB)", cob, 2)
guardar("fig_D2_cobertura_deuda", cob)
cat(sprintf("Diferencia media 2012-2014 y 2018-2019 = %.2f pp; 2015-2017 = %.2f pp; 2001-2011 = %.2f pp.\n",
            mean(cob$diferencia[cob$anio %in% c(2012:2014, 2018:2019)]),
            mean(cob$diferencia[cob$anio %in% ADJ_YEARS]), mean(cob$diferencia[cob$anio %in% 2001:2011])))
