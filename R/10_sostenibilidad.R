## =====================================================================
## 10_sostenibilidad.R  (r - g) y balance requerido (Tabla 10, Tabla B.2, Figuras 4 y 6)
## =====================================================================

REG_RG <- list("Muestra completa 2001-2025" = 2001:2025, "Estabilización 2001-2006" = 2001:2006,
               "Auge petrolero 2007-2014" = 2007:2014, "Ajuste externo 2015-2019" = 2015:2019,
               "Consolidación EFF 2020-2025" = 2020:2025)
tab10 <- do.call(rbind, lapply(names(REG_RG), function(r) {
  d <- df_reg[df_reg$anio %in% REG_RG[[r]], ]; x <- d$r_g_dif; xe <- d$r_ef_real - d$g_dec
  data.frame(Regimen = r, N = length(x), Media = mean(x), Mediana = median(x), DE = sd(x), Min = min(x), Max = max(x),
             Pct_r_menor_g = 100 * mean(x < 0), Media_efectiva_real = mean(xe), Pct_r_menor_g_efectiva = 100 * mean(xe < 0),
             row.names = NULL) }))
mostrar("TABLA 10. Diferencial (r - g) por régimen: tasa implícita y tasa efectiva real", tab10, 3)
guardar("T10_rg_por_regimen", tab10)

## Ecuación (9): pb requerido = [(r - g)/(1 + g)] d_{t-1}
df_rg <- df[!is.na(df$r_impl), c("anio", "d_lag", "deuda", "pb", "g_dec", "g_nom", "pi_def", "r_impl", "r_g_dif", "r_ef", "r_ef_real")]
df_rg$pb_req      <- df_rg$r_g_dif / (1 + df_rg$g_dec) * df_rg$d_lag
df_rg$brecha_sost <- df_rg$pb - df_rg$pb_req
df_rg$pb_req_ef   <- ((df_rg$r_ef_real - df_rg$g_dec) / (1 + df_rg$g_dec)) * df_rg$d_lag   # tasa efectiva REAL y g REAL
df_rg$brecha_ef   <- df_rg$pb - df_rg$pb_req_ef
df_rg$cumple_impl <- ifelse(df_rg$brecha_sost >= 0, "Sí", "No")
df_rg$cumple_ef   <- ifelse(df_rg$brecha_ef   >= 0, "Sí", "No")
cat(sprintf("\nIdentidad: brecha_sost = d_{t-1} - d_t; máx |dif| = %.2e.\n",
            max(abs(df_rg$brecha_sost - (df_rg$d_lag - df_rg$deuda)))))
mostrar("TABLA B.2. Balance primario observado y requerido (r implícita; r efectiva real)", df_rg, 3)
guardar("TB2_pb_requerido", df_rg)

PER_B <- list("Auge petrolero (2007-2014)" = 2007:2014, "Ajuste externo (2015-2019)" = 2015:2019,
              "Consolidación EFF (2020-2025)" = 2020:2025, "Muestra completa" = 2001:2025)
tab10a <- do.call(rbind, lapply(names(PER_B), function(per) {
  d <- df_rg[df_rg$anio %in% PER_B[[per]], ]
  data.frame(Periodo = per, N = nrow(d), brecha_media_impl = mean(d$brecha_sost), anios_incumple_impl = sum(d$brecha_sost < 0),
             brecha_media_ef = mean(d$brecha_ef), anios_incumple_ef = sum(d$brecha_ef < 0), row.names = NULL) }))
mostrar("TABLA 10a. Brecha de sostenibilidad por período", tab10a, 3)
guardar("T10a_brecha_por_periodo", tab10a)

## Brecha media con IC al 90% por bootstrap de bloques (variabilidad temporal, no incertidumbre muestral)
set.seed(SEED)
tab10b <- do.call(rbind, lapply(names(PER_B), function(per) do.call(rbind, lapply(c("brecha_sost", "brecha_ef"), function(v) {
  d <- df_rg[df_rg$anio %in% PER_B[[per]], ]; mb <- mean_boot(d[[v]], R = R_BOOT)
  data.frame(Periodo = per, Tasa = ifelse(v == "brecha_sost", "implícita", "efectiva real"), N = nrow(d),
             Brecha_media = mb[1], IC90_inf = mb[2], IC90_sup = mb[3],
             Lectura = ifelse(mb[2] > 0, "Sostenible (IC > 0)", ifelse(mb[3] < 0, "Insostenible (IC < 0)", "No concluyente (IC incluye 0)")),
             row.names = NULL) }))))
mostrar("TABLA 10b. Brecha de sostenibilidad media con IC 90% (bootstrap de bloques)", tab10b, 3)
guardar("T10b_brecha_bootstrap_bloques", tab10b)
