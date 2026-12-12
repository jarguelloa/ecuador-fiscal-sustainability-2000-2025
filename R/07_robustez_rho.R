## =====================================================================
## 07_robustez_rho.R  Sensibilidad del coeficiente rho (Tabla 7)
## =====================================================================

fit_row <- function(etq, formula, data, gapvar = NA_character_) {
  m <- lm(formula, data = data); V <- nw_vcov(m)
  b <- coef(m)["d_lag"]; se <- sqrt(V["d_lag", "d_lag"]); tt <- b / se
  p <- 2 * pt(abs(tt), m$df.residual, lower.tail = FALSE)
  phi <- NA_real_; p_phi <- NA_real_
  if (!is.na(gapvar)) { phi <- unname(coef(m)[gapvar]); se_phi <- sqrt(V[gapvar, gapvar])
    p_phi <- 2 * pt(abs(phi / se_phi), m$df.residual, lower.tail = FALSE) }
  data.frame(Especificacion = etq, N = nobs(m), rho = unname(b), NW_SE = unname(se), t = unname(tt),
             p = unname(p), phi = phi, p_phi = p_phi, R2 = summary(m)$r.squared, row.names = NULL)
}
f_full  <- pb ~ d_lag + gap_hp + oil + D_2020
bp_form <- pb ~ d_lag + gap_hp + oil                   # especificación de los tests de quiebre (sin D_2020)
h_trim  <- max(ceiling(0.20 * N_reg), 4L + 1L)          # recorte de 20%: h = 5
bp1     <- breakpoints(bp_form, data = df_reg, breaks = 1, h = h_trim)
bp_year <- df_reg$anio[bp1$breakpoints]                 # último año del régimen 1

## Serie de deuda alternativa a la del baseline
df_alt <- df_reg
df_alt$d_lag <- if (DEBT_SERIES == "homogenea") df_alt$dlag_bce else df_alt$dlag_adj
LAB_ALT <- if (DEBT_SERIES == "homogenea") "Serie del BCE sin ajustar (mezcla agregada y consolidada)" else "Deuda ajustada 2015-2017 (Paredes / PIB nominal)"
LAB_AGR <- "Deuda agregada sobre PIB nominal vigente (2000-2019) y BCE (2020-2025)"

filas7 <- list(
  fit_row("Baseline: brecha HP (2001-2025)", f_full, df_reg, "gap_hp"),
  fit_row("Brecha Hamilton h=2, p=4 (2005-2025)", pb ~ d_lag + gap_ham + oil + D_2020, df_reg, "gap_ham"),
  fit_row("Brecha Hamilton h=2, p=1 (2002-2025)", pb ~ d_lag + gap_ham1 + oil + D_2020, df_reg, "gap_ham1"),
  fit_row("Brecha MA(5) centrado (2002-2023)", pb ~ d_lag + gap_ma5 + oil + D_2020, df_reg, "gap_ma5"),
  fit_row("Brecha HP sobre nivel del PIB (2001-2025)", pb ~ d_lag + gap_hp_lvl + oil + D_2020, df_reg, "gap_hp_lvl"),
  fit_row("Excluye 2015 y 2018 (ASF extremo)", f_full, df_reg[!df_reg$anio %in% c(2015, 2018), ], "gap_hp"),
  fit_row("Excluye 2016 (DFBETAS alto)", f_full, df_reg[df_reg$anio != 2016, ], "gap_hp"),
  fit_row("Excluye 2016-2018", f_full, df_reg[!df_reg$anio %in% 2016:2018, ], "gap_hp"),
  fit_row("Excluye 2001, 2009, 2015 y 2018", f_full, df_reg[!df_reg$anio %in% c(2001, 2009, 2015, 2018), ], "gap_hp"),
  fit_row(LAB_ALT, f_full, df_alt, "gap_hp"),
  fit_row(paste(LAB_ALT, "y excluye 2016"), f_full, df_alt[df_alt$anio != 2016, ], "gap_hp"))
if (HAY_AGR) {
  df_agr <- df_reg; df_agr$d_lag <- df_agr$dlag_agr
  filas7 <- c(filas7, list(fit_row(LAB_AGR, f_full, df_agr, "gap_hp"),
                           fit_row(paste(LAB_AGR, "y excluye 2016"), f_full, df_agr[df_agr$anio != 2016, ], "gap_hp")))
}
filas7 <- c(filas7, list(
  fit_row(sprintf("Segmento 2001-%d (Bai-Perron)", bp_year), bp_form, df_reg[df_reg$anio <= bp_year, ], "gap_hp"),
  fit_row(sprintf("Segmento %d-2025 (Bai-Perron, con D_2020)", bp_year + 1), f_full, df_reg[df_reg$anio > bp_year, ], "gap_hp")))
tab7 <- do.call(rbind, filas7)
mostrar("TABLA 7. Sensibilidad del coeficiente de reacción rho (HAC)", tab7)
guardar("T07_robustez_rho", tab7)

## Coeficientes completos por segmento (Figura 5 y Sección 4.3)
seg_tab <- function(lab, formula, data) { tt <- tabla_hac(lm(formula, data = data)); data.frame(Segmento = lab, N = nrow(data), tt) }
tab7a <- rbind(seg_tab(sprintf("2001-%d", bp_year), bp_form, df_reg[df_reg$anio <= bp_year, ]),
               seg_tab(sprintf("%d-2025", bp_year + 1), f_full, df_reg[df_reg$anio > bp_year, ]))
mostrar("TABLA 7a. Coeficientes completos por segmento (HAC)", tab7a)
guardar("T07a_segmentos_completos", tab7a)

## Intervalos al 95% para rho del Modelo 1
dwb1 <- dwbs[[1]]
rho1 <- coef(mod1)["d_lag"]; se1 <- sqrt(nw_vcov(mod1)["d_lag", "d_lag"]); tq <- qt(.975, mod1$df.residual)
tab7b <- data.frame(
  Metodo = c("t con error Newey-West", "Wild Bootstrap i.i.d. (Rademacher)", "Bootstrap salvaje dependiente (Shao 2010; l = 2)"),
  rho = unname(rho1),
  IC_inf = unname(c(rho1 - tq * se1, boots[[1]]$lo["d_lag"], dwb1$lo["d_lag"])),
  IC_sup = unname(c(rho1 + tq * se1, boots[[1]]$hi["d_lag"], dwb1$hi["d_lag"])),
  SD = unname(c(se1, boots[[1]]$sd["d_lag"], dwb1$sd["d_lag"])), row.names = NULL)
if (HAY_AGR) {   # intervalo dependiente de la variante agregada (texto de la Sección 4.1)
  d_agr <- dwb(lm(f_full, data = df_agr), R = R_BOOT, l = DWB_L, seed = SEED)
  tab7b <- rbind(tab7b, data.frame(Metodo = paste("DWB,", LAB_AGR), rho = unname(coef(lm(f_full, df_agr))["d_lag"]),
                                   IC_inf = unname(d_agr$lo["d_lag"]), IC_sup = unname(d_agr$hi["d_lag"]), SD = unname(d_agr$sd["d_lag"])))
}
mostrar("TABLA 7b. Intervalos al 95% para rho (Modelo 1)", tab7b)
guardar("T07b_IC_rho", tab7b)
