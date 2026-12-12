## =====================================================================
## 03_brecha.R  Brecha del producto y estadísticas descriptivas (Tabla 4)
## =====================================================================

## (a) HP sobre la tasa de crecimiento: brecha de los Modelos 1 a 3
df$gap_hp <- as.numeric(mFilter::hpfilter(df$g_pib, freq = HP_LAMBDA, type = "lambda")$cycle)

## (b) Hamilton (2018, ec. 6): ln PIB_t sobre constante y rezagos t-h ... t-h-p+1; brecha = residuo x 100
ham_gap <- function(y, h = 2, p = 4) {
  nn <- length(y); idx <- (h + p):nn
  X  <- cbind(1, sapply(0:(p - 1), function(j) y[idx - h - j]))
  out <- rep(NA_real_, nn); out[idx] <- 100 * lm.fit(X, y[idx])$residuals; out
}
df$gap_ham  <- ham_gap(df$log_gdp, 2, 4)    # referencia (desde 2005)
df$gap_ham1 <- ham_gap(df$log_gdp, 2, 1)    # robustez h = 2, p = 1 (desde 2002)

## (c) Promedio móvil centrado de cinco años y (d) HP sobre el nivel del PIB
df$trend_ma5  <- as.numeric(stats::filter(df$g_pib, rep(1 / 5, 5), sides = 2))
df$gap_ma5    <- df$g_pib - df$trend_ma5
df$gap_hp_lvl <- as.numeric(mFilter::hpfilter(df$log_gdp * 100, freq = HP_LAMBDA, type = "lambda")$cycle)

## Muestra de estimación (2001-2025, por el rezago de la deuda)
df_reg <- df[!is.na(df$d_lag), ]
N_reg  <- nrow(df_reg)
cat(sprintf("N de estimación = %d (%d-%d). N Hamilton(p=4) = %d; Hamilton(p=1) = %d; MA(5) = %d.\n",
            N_reg, min(df_reg$anio), max(df_reg$anio), sum(!is.na(df_reg$gap_ham)),
            sum(!is.na(df_reg$gap_ham1)), sum(!is.na(df_reg$gap_ma5))))

guardar("panel_variables_derivadas",
        df[, c("anio", "pb", "deuda", "d_lag", "deuda_bce", "deuda_P", "deuda_adj", "deuda_agr", "oil", "g_pib", "pib_nom",
               "infl_def", "g_nom", "bpnp", "dpb", "dbpnp", "r_impl", "r_g_dif", "r_ef", "r_ef_real",
               "gap_hp", "gap_ham", "gap_ham1", "gap_ma5", "gap_hp_lvl", "obs")])

## Tabla 4: estadísticas descriptivas (2000-2025)
desc_fn <- function(x) c(N = sum(!is.na(x)), Media = mean(x, na.rm = TRUE), DE = sd(x, na.rm = TRUE),
                         Min = min(x, na.rm = TRUE), Mediana = median(x, na.rm = TRUE), Max = max(x, na.rm = TRUE))
dl <- list("Balance primario pb (% PIB)" = df$pb, "Deuda bruta d (% PIB)" = df$deuda,
           "Ingresos petroleros oil (% PIB)" = df$oil, "Crecimiento del PIB g (%)" = df$g_pib,
           "Bal. primario no petrolero bpnp (% PIB)" = df$bpnp, "Brecha del producto HP (pp)" = df$gap_hp,
           "Diferencial (r - g)" = df$r_g_dif)
tab_desc <- data.frame(Variable = names(dl), t(sapply(dl, desc_fn)), row.names = NULL, check.names = FALSE)
mostrar("TABLA 4. Estadísticas descriptivas", tab_desc, 3)
guardar("T04_descriptivas", tab_desc)

## Medias por régimen citadas en el texto de la Sección 4
REGIMENES <- list("Estabilización 2000-2006" = 2000:2006, "Auge petrolero 2007-2014" = 2007:2014,
                  "Ajuste externo 2015-2019" = 2015:2019, "Consolidación EFF 2020-2025" = 2020:2025)
tab_reg <- do.call(rbind, lapply(names(REGIMENES), function(r) { d <- df[df$anio %in% REGIMENES[[r]], ]
  data.frame(Regimen = r, N = nrow(d), pb_media = mean(d$pb), deuda_media = mean(d$deuda),
             oil_media = mean(d$oil), g_media = mean(d$g_pib), bpnp_media = mean(d$bpnp), row.names = NULL) }))
mostrar("Medias por régimen (texto de la Sección 4)", tab_reg, 2)
guardar("T04a_medias_por_regimen", tab_reg)
