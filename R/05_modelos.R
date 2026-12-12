## =====================================================================
## 05_modelos.R  Modelos 1-3 e inferencia robusta (Tabla 6, Secciones 4.1-4.3)
## =====================================================================

mod1 <- lm(pb ~ d_lag + gap_hp + oil + D_2020,              data = df_reg)   # Bohn (1998)
mod2 <- lm(pb ~ d_lag + d_lag_post + gap_hp + oil + D_2020, data = df_reg)   # cambio de régimen
mod3 <- lm(pb ~ d_lag + d_lag2 + gap_hp + oil + D_2020,     data = df_reg)   # fatiga fiscal
modelos <- list("Modelo 1 (baseline)" = mod1, "Modelo 2 (régimen)" = mod2, "Modelo 3 (fatiga)" = mod3)

## Bootstrap: una semilla para los tres WB en orden M1, M2, M3; el DWB fija la suya en cada modelo
set.seed(SEED)
boots <- lapply(modelos, wild_boot, R = R_BOOT)
dwbs  <- lapply(modelos, dwb, R = R_BOOT, l = DWB_L, seed = SEED)

## Tabla 6: coeficientes con HAC, WB i.i.d. y DWB
tab6 <- do.call(rbind, lapply(names(modelos), function(nm) {
  t1 <- tabla_hac(modelos[[nm]]); b <- boots[[nm]]; d <- dwbs[[nm]]
  data.frame(Modelo = nm, t1, WB_IC_inf = unname(b$lo[t1$Variable]), WB_IC_sup = unname(b$hi[t1$Variable]),
             DWB_IC_inf = unname(d$lo[t1$Variable]), DWB_IC_sup = unname(d$hi[t1$Variable]), row.names = NULL)
}))
tab6$WB_excluye_cero  <- ifelse(tab6$WB_IC_inf  > 0 | tab6$WB_IC_sup  < 0, "Sí", "No")
tab6$DWB_excluye_cero <- ifelse(tab6$DWB_IC_inf > 0 | tab6$DWB_IC_sup < 0, "Sí", "No")
mostrar("TABLA 6. Modelos 1-3: MCO con HAC, WB i.i.d. (R = 999) y DWB (Shao, 2010)", tab6)
guardar("T06_modelos_HAC_WB_DWB", tab6)

gof <- data.frame(Indicador = c("R2", "R2 ajustado", "AIC", "BIC", "F global (p)", "N"),
  sapply(modelos, function(m) { s <- summary(m)
    c(s$r.squared, s$adj.r.squared, AIC(m), BIC(m),
      pf(s$fstatistic[1], s$fstatistic[2], s$fstatistic[3], lower.tail = FALSE), nobs(m)) }), check.names = FALSE)
mostrar("TABLA 6a. Bondad de ajuste", gof)
guardar("T06a_bondad_ajuste", gof)

## Tests F anidados M1 frente a M2 y M3 (Secciones 4.2 y 4.3)
anid <- function(m0, m1, etq) { a <- anova(m0, m1)
  data.frame(Contraste = etq, df1 = a$Df[2], df2 = a$Res.Df[2], F = a$F[2], p = a$`Pr(>F)`[2],
             Delta_R2 = summary(m1)$r.squared - summary(m0)$r.squared) }
tab_anid <- rbind(anid(mod1, mod2, "M1 frente a M2"), anid(mod1, mod3, "M1 frente a M3"))
mostrar("TABLA 6b. Tests F anidados", tab_anid)
guardar("T06b_F_anidados", tab_anid)

## Modelo 2: reacción por régimen
l2 <- setNames(rep(0, length(coef(mod2))), names(coef(mod2)))
r_pre  <- comb_lineal(mod2, replace(l2, "d_lag", 1))
r_post <- comb_lineal(mod2, replace(l2, c("d_lag", "d_lag_post"), 1))
r_chg  <- comb_lineal(mod2, replace(l2, "d_lag_post", 1))
tab_m2 <- data.frame(Reaccion = c("2001-2014: rho1", "2015-2025: rho1 + rho2", "Cambio de régimen: rho2"),
                     rbind(r_pre, r_post, r_chg), row.names = NULL)
mostrar("TABLA 6c. Modelo 2: reacción por régimen (HAC)", tab_m2)
guardar("T06c_modelo2_regimen", tab_m2)

## Modelo 3: respuesta marginal, punto de inflexión y H2 unilateral
l3 <- setNames(rep(0, length(coef(mod3))), names(coef(mod3)))
d_ref <- c(media = mean(df_reg$d_lag), mediana = median(df_reg$d_lag), maximo = max(df_reg$d_lag))
tab_m3 <- data.frame(Deuda_ref = names(d_ref), d = unname(d_ref),
  t(sapply(d_ref, function(d0) comb_lineal(mod3, replace(l3, c("d_lag", "d_lag2"), c(1, 2 * d0))))), row.names = NULL)
d_star <- -coef(mod3)["d_lag"] / (2 * coef(mod3)["d_lag2"])
mostrar("TABLA 6d. Modelo 3: respuesta marginal de pb a la deuda (HAC)", tab_m3)
guardar("T06d_modelo3_marginal", tab_m3)

t3 <- tabla_hac(mod3); t3 <- t3[t3$Variable == "d_lag2", ]
Bi3 <- boots[["Modelo 3 (fatiga)"]]$draws; Bd3 <- dwbs[["Modelo 3 (fatiga)"]]$draws
tab_h2 <- data.frame(
  Contraste = c("HAC, bilateral (H1: rho3 != 0)", "HAC, unilateral (H1: rho3 < 0)",
                "Bootstrap i.i.d.: P(rho3 >= 0)", "Bootstrap dependiente: P(rho3 >= 0)"),
  Estadistico = c(t3$t, t3$t, NA, NA),
  p_valor = c(t3$p, pt(t3$t, mod3$df.residual, lower.tail = TRUE), mean(Bi3[, "d_lag2"] >= 0), mean(Bd3[, "d_lag2"] >= 0)))
tab_h2$Lectura <- ifelse(tab_h2$p_valor < .01, "Fuertemente significativo", ifelse(tab_h2$p_valor < .05, "Significativo al 5%",
                  ifelse(tab_h2$p_valor < .10, "Significativo al 10%", "No se rechaza H0")))
mostrar("TABLA 6e. H2 (fatiga fiscal): contrastes bilateral y unilateral", tab_h2)
guardar("T06e_H2_fatiga", tab_h2)

## Modelo 3 con deuda centrada: rho3 no cambia; el término lineal es la respuesta en la media
df_reg$d_c  <- df_reg$d_lag - mean(df_reg$d_lag); df_reg$d_c2 <- df_reg$d_c^2
mod3c <- lm(pb ~ d_c + d_c2 + gap_hp + oil + D_2020, data = df_reg)
tab_m3c <- tabla_hac(mod3c)
mostrar(sprintf("TABLA 6f. Modelo 3 con deuda centrada (media = %.2f)", mean(df_reg$d_lag)), tab_m3c)
guardar("T06f_modelo3_centrado", tab_m3c)

## Cantidades derivadas con intervalos bootstrap (sin método delta)
Bi2 <- boots[["Modelo 2 (régimen)"]]$draws; Bd2 <- dwbs[["Modelo 2 (régimen)"]]$draws
deriv_fila <- function(etq, est, fi, fd) {
  qi <- unname(quantile(fi, c(.025, .975), na.rm = TRUE)); qd <- unname(quantile(fd, c(.025, .975), na.rm = TRUE))
  data.frame(Cantidad = etq, Estimacion = unname(est), WB_iid_inf = qi[1], WB_iid_sup = qi[2],
             DWB_inf = qd[1], DWB_sup = qd[2], row.names = NULL) }
filas_d <- list(
  deriv_fila("M2: rho1 + rho2 (2015-2025)", r_post["est"], Bi2[, "d_lag"] + Bi2[, "d_lag_post"], Bd2[, "d_lag"] + Bd2[, "d_lag_post"]),
  deriv_fila("M2: rho2 (cambio de régimen)", coef(mod2)["d_lag_post"], Bi2[, "d_lag_post"], Bd2[, "d_lag_post"]))
for (i in seq_along(d_ref))
  filas_d[[length(filas_d) + 1]] <- deriv_fila(sprintf("M3: respuesta marginal en d %s (%.1f%%)", names(d_ref)[i], d_ref[i]),
    tab_m3$est[i], Bi3[, "d_lag"] + 2 * d_ref[i] * Bi3[, "d_lag2"], Bd3[, "d_lag"] + 2 * d_ref[i] * Bd3[, "d_lag2"])
filas_d[[length(filas_d) + 1]] <- deriv_fila("M3: punto de inflexión d* (% PIB)", d_star,
  -Bi3[, "d_lag"] / (2 * Bi3[, "d_lag2"]), -Bd3[, "d_lag"] / (2 * Bd3[, "d_lag2"]))
tab6g <- do.call(rbind, filas_d)
mostrar("TABLA 6g. Cantidades derivadas con IC bootstrap (percentil 95%)", tab6g)
cat(sprintf("Aviso d*: rho3 >= 0 en %.1f%% (i.i.d.) y %.1f%% (DWB) de las réplicas; el IC de d* no está identificado.\n",
            100 * mean(Bi3[, "d_lag2"] >= 0), 100 * mean(Bd3[, "d_lag2"] >= 0)))
guardar("T06g_derivadas_bootstrap", tab6g)
