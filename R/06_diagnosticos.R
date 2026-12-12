## =====================================================================
## 06_diagnosticos.R  Diagnósticos del Modelo 1 (Tabla 5) y Anexo A
## =====================================================================

## ARCH-LM (Engle, 1982), con intercepto en la regresión auxiliar
arch_lm <- function(e, q = 2) {
  nn <- length(e); e2 <- e^2; y <- e2[(q + 1):nn]
  X <- sapply(1:q, function(j) e2[(q + 1 - j):(nn - j)])
  LM <- (nn - q) * summary(lm(y ~ X))$r.squared
  list(statistic = LM, p.value = pchisq(LM, q, lower.tail = FALSE))
}
dw_res <- dwtest(mod1); bg_res <- bgtest(mod1, order = 2); sw_res <- shapiro.test(residuals(mod1))
arch_res <- arch_lm(residuals(mod1), 2); bp_het <- bptest(mod1)
reset_res <- resettest(mod1, power = 2:3, type = "fitted")
concl <- function(p) ifelse(p > 0.05, "No se rechaza H0 (5%)", "Se rechaza H0 (5%)")
tab5 <- data.frame(
  Test = c("Durbin-Watson", "Breusch-Godfrey (orden 2)", "Shapiro-Wilk", "ARCH-LM (q = 2)", "Breusch-Pagan", "RESET (potencias 2-3)"),
  H0 = c("Sin autocorrelación de orden 1", "Sin autocorrelación de orden <= 2", "Residuos normales", "Sin efectos ARCH",
         "Homocedasticidad", "Especificación correcta"),
  Estadistico = unname(c(dw_res$statistic, bg_res$statistic, sw_res$statistic, arch_res$statistic, bp_het$statistic, reset_res$statistic)),
  p_valor = unname(c(dw_res$p.value, bg_res$p.value, sw_res$p.value, arch_res$p.value, bp_het$p.value, reset_res$p.value)))
tab5$Conclusion <- concl(tab5$p_valor)
mostrar("TABLA 5. Diagnósticos del Modelo 1", tab5)
guardar("T05_diagnosticos_M1", tab5)

## VIF por modelo
vif_manual <- function(m) {
  X <- model.matrix(m)[, -1, drop = FALSE]
  setNames(vapply(seq_len(ncol(X)), function(j) 1 / (1 - summary(lm(X[, j] ~ X[, -j, drop = FALSE]))$r.squared), numeric(1)), colnames(X))
}
tab_vif <- do.call(rbind, lapply(names(modelos), function(nm) {
  v <- vif_manual(modelos[[nm]])
  data.frame(Modelo = nm, Variable = names(v), VIF = unname(v),
             Lectura = ifelse(v > 10, "Colinealidad alta (>10)", ifelse(v > 5, "Moderada (5-10)", "Aceptable (<5)")), row.names = NULL) }))
mostrar("TABLA 5a. VIF por modelo", tab_vif, 2)
guardar("T05a_VIF", tab_vif)

## Apalancamiento, distancia de Cook y DFBETAS de rho
k1 <- length(coef(mod1)); n1 <- nobs(mod1)
infl <- data.frame(anio = df_reg$anio, h_ii = hatvalues(mod1), Cook = cooks.distance(mod1), DFBETAS_rho = dfbetas(mod1)[, "d_lag"])
thr <- c(h = 2 * k1 / n1, cook = 4 / n1, dfb = 2 / sqrt(n1))
abs_dummy <- infl$h_ii > 0.999                       # 2020 queda absorbido por D_2020 (h = 1)
infl$Nota      <- ifelse(abs_dummy, "obs. absorbida por D_2020 (h = 1)", "")
infl$Alto_h    <- ifelse(!abs_dummy & infl$h_ii > thr["h"], "Sí", "")
infl$Alto_Cook <- ifelse(!abs_dummy & is.finite(infl$Cook) & infl$Cook > thr["cook"], "Sí", "")
infl$Alto_DFB  <- ifelse(!abs_dummy & is.finite(infl$DFBETAS_rho) & abs(infl$DFBETAS_rho) > thr["dfb"], "Sí", "")
cat(sprintf("\nUmbrales: h_ii > %.3f | Cook > %.3f | |DFBETAS| > %.3f\n", thr["h"], thr["cook"], thr["dfb"]))
mostrar("TABLA 5b. Observaciones influyentes del Modelo 1",
        infl[infl$Alto_h == "Sí" | infl$Alto_Cook == "Sí" | infl$Alto_DFB == "Sí" | abs_dummy, ], 3)
guardar("T05b_influencia_M1", infl)

## Anexo A, Tabla A.1: correlaciones de Pearson entre regresores (2001-2025)
reg_A1 <- df_reg[, c("d_lag", "gap_hp", "oil", "D_2020", "d_lag_post", "d_lag2")]
tabA1 <- data.frame(Regresor = names(reg_A1), round(cor(reg_A1), 3), row.names = NULL, check.names = FALSE)
mostrar("TABLA A.1. Correlaciones entre regresores", tabA1, 3)
guardar("TA1_correlaciones_regresores", tabA1)
