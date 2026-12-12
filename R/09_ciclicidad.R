## =====================================================================
## 09_ciclicidad.R  Ciclicidad de la postura discrecional (Tabla 9, Figura D.4)
## =====================================================================
## Regla de orientación: con signo común de Pearson y Spearman y p < ALPHA en al menos uno,
## r > 0 es contracíclica y r < 0 procíclica; en otro caso, ambigua.

orientacion <- function(r, p, rs, ps, alpha = ALPHA)
  ifelse(is.na(r) | is.na(p) | is.na(rs) | is.na(ps), "Insuf. obs.",
         ifelse(sign(r) == sign(rs) & (p < alpha | ps < alpha), ifelse(r < 0, "Procíclica", "Contracíclica"), "Ambigua"))

PERIODOS <- list("Auge petrolero (2007-2014)" = 2007:2014, "Ajuste externo (2015-2019)" = 2015:2019,
                 "Consolidación EFF (2020-2025)" = 2020:2025, "Muestra completa" = 2001:2025)
MEDIDAS  <- c("HP (central)" = "gap_hp", "Hamilton p=4" = "gap_ham", "Hamilton p=1" = "gap_ham1",
              "MA(5) centrado" = "gap_ma5", "HP sobre nivel" = "gap_hp_lvl")
INDIC    <- c("bpnp" = "bpnp", "Δbpnp" = "dbpnp", "Δpb" = "dpb")

ciclo_fila <- function(d, xv, gv) {
  d <- d[complete.cases(d[, c(xv, gv)]), ]; ns <- nrow(d)
  if (ns < 4) return(data.frame(N = ns, Pearson_r = NA_real_, Pearson_p = NA_real_, Spearman_r = NA_real_, Spearman_p = NA_real_))
  cp <- cor.test(d[[xv]], d[[gv]], method = "pearson")
  cs <- suppressWarnings(cor.test(d[[xv]], d[[gv]], method = "spearman"))   # p exacto de Spearman
  data.frame(N = ns, Pearson_r = unname(cp$estimate), Pearson_p = cp$p.value, Spearman_r = unname(cs$estimate), Spearman_p = cs$p.value)
}
filas9 <- list(); k <- 0
for (ind in names(INDIC)) for (med in names(MEDIDAS)) for (per in names(PERIODOS)) {
  d <- df_reg[df_reg$anio %in% PERIODOS[[per]], ]; k <- k + 1
  filas9[[k]] <- cbind(Indicador = ind, Brecha = med, Periodo = per, ciclo_fila(d, INDIC[[ind]], MEDIDAS[[med]]))
}
tab9_full <- do.call(rbind, filas9)
tab9_full$Orientacion <- orientacion(tab9_full$Pearson_r, tab9_full$Pearson_p, tab9_full$Spearman_r, tab9_full$Spearman_p)
set.seed(SEED)
bt <- t(vapply(seq_len(nrow(tab9_full)), function(i) {
  d <- df_reg[df_reg$anio %in% PERIODOS[[tab9_full$Periodo[i]]], ]
  cor_boot(d[[INDIC[[tab9_full$Indicador[i]]]]], d[[MEDIDAS[[tab9_full$Brecha[i]]]]], R = R_BOOT)
}, numeric(4)))
tab9_full$Boot_IC90_inf <- bt[, 1]; tab9_full$Boot_IC90_sup <- bt[, 2]
tab9_full$Boot_DE <- bt[, 3]; tab9_full$Boot_P_r_pos <- bt[, 4]
tab9_full$Orientacion_boot <- ifelse(is.na(bt[, 1]), "Insuf. obs.",
  ifelse(bt[, 1] > 0, "Contracíclica", ifelse(bt[, 2] < 0, "Procíclica", "Ambigua (IC incluye 0)")))
guardar("T09x_ciclicidad_todas_las_combinaciones", tab9_full)

## Tabla 9 del artículo: los cuatro bloques publicados
sel9 <- function(ind, med) tab9_full[tab9_full$Indicador == ind & tab9_full$Brecha == med, ]
tab9 <- rbind(sel9("bpnp", "HP (central)"), sel9("bpnp", "Hamilton p=4"), sel9("Δbpnp", "Hamilton p=4"), sel9("bpnp", "Hamilton p=1"))
mostrar("TABLA 9. Ciclicidad: bpnp (nivel) y Δbpnp (variación) frente a la brecha del producto", tab9, 3)
guardar("T09_ciclicidad", tab9)

## Misma muestra 2005-2025: la divergencia entre filtros
dc <- df_reg[!is.na(df_reg$gap_ham), ]
tab9a <- do.call(rbind, lapply(names(MEDIDAS), function(med) {
  v <- dc[[MEDIDAS[[med]]]]; ok <- complete.cases(dc$bpnp, v)
  ct <- cor.test(dc$bpnp[ok], v[ok]); cs <- suppressWarnings(cor.test(dc$bpnp[ok], v[ok], method = "spearman"))
  data.frame(Brecha = med, N = sum(ok), Pearson_r = unname(ct$estimate), Pearson_p = ct$p.value,
             Spearman_r = unname(cs$estimate), Spearman_p = cs$p.value, row.names = NULL) }))
tab9a$Orientacion <- orientacion(tab9a$Pearson_r, tab9a$Pearson_p, tab9a$Spearman_r, tab9a$Spearman_p)
mostrar("TABLA 9a. bpnp frente a cada brecha, misma muestra 2005-2025", tab9a, 3)
guardar("T09a_filtros_muestra_comun", tab9a)

## Ciclicidad en cambios: regresión de Δbpnp sobre la brecha (HAC). Con N < 8, no se estima.
reg_dif <- function(gv, per, lag) {
  d <- df_reg[df_reg$anio %in% PERIODOS[[per]] & complete.cases(df_reg[, c("dbpnp", gv)]), ]
  if (nrow(d) < 8) return(data.frame(Brecha = gv, Periodo = per, N = nrow(d), beta = NA, NW_SE = NA, p = NA))
  m <- lm(reformulate(gv, "dbpnp"), data = d); V <- sandwich::NeweyWest(m, lag = lag, prewhite = FALSE, adjust = TRUE)
  b <- coef(m)[2]; se <- sqrt(V[2, 2])
  data.frame(Brecha = gv, Periodo = per, N = nrow(d), beta = unname(b), NW_SE = se,
             p = 2 * pt(abs(b / se), m$df.residual, lower.tail = FALSE))
}
tab9b <- rbind(reg_dif("gap_ham", "Muestra completa", 2), reg_dif("gap_ham", "Auge petrolero (2007-2014)", 1),
               reg_dif("gap_ham1", "Muestra completa", 2), reg_dif("gap_hp", "Muestra completa", 2))
mostrar("TABLA 9b. Δbpnp sobre la brecha (HAC; beta > 0: consolidación con brecha positiva)", tab9b)
guardar("T09b_regresion_en_cambios", tab9b)

## Orientación anual según Δbpnp y la brecha de Hamilton
orient_anual <- function(dx, gap)
  ifelse(is.na(dx) | is.na(gap), NA_character_,
  ifelse(dx > 0 & gap < 0, "Procíclica (consolida con brecha negativa)",
  ifelse(dx < 0 & gap > 0, "Procíclica (expande con brecha positiva)",
  ifelse(dx > 0 & gap > 0, "Contracíclica (consolida con brecha positiva)",
  ifelse(dx < 0 & gap < 0, "Contracíclica (expande con brecha negativa)", "Neutra")))))
tab9c <- data.frame(anio = df_reg$anio, dpb = df_reg$dpb, dbpnp = df_reg$dbpnp, brecha = df_reg[[GAP_EP]],
                    Orientacion_anual = orient_anual(df_reg$dbpnp, df_reg[[GAP_EP]]))
tab9c <- tab9c[!is.na(tab9c$dbpnp) & !is.na(tab9c$brecha), ]
guardar("T09c_orientacion_anual", tab9c)
res9c <- do.call(rbind, lapply(names(PERIODOS), function(per) {
  d <- tab9c[tab9c$anio %in% PERIODOS[[per]], ]
  data.frame(Periodo = per, N = nrow(d), Procicl = sum(grepl("^Procíclica", d$Orientacion_anual)),
             Contracicl = sum(grepl("^Contracíclica", d$Orientacion_anual)), row.names = NULL) }))
mostrar(sprintf("TABLA 9d. Años procíclicos y contracíclicos según Δbpnp y la brecha %s", GAP_EP), res9c)
guardar("T09d_orientacion_anual_resumen", res9c)
