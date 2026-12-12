## =====================================================================
## 11_tasas.R  Tasa implícita frente a tasa efectivamente pagada (Tabla 3, Figura D.3)
## =====================================================================

fmt <- function(x, d = 2) ifelse(is.na(x), "n.d.", formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ","))
tab3 <- data.frame(Anio = tab_tasas$anio, `Deuda (% PIB)` = fmt(tab_tasas$deuda_pib),
  `Intereses GC (MUSD)` = fmt(tab_tasas$int_gc, 1), `Deuda total (MUSD)` = fmt(tab_tasas$deuda_musd, 1),
  `r efectiva nominal (%)` = paste0(fmt(tab_tasas$r_ef), ifelse(is.na(tab_tasas$r_ef), "", tab_tasas$tramo)),
  `Infl. deflactor (%)` = fmt(tab_tasas$infl_def), `r efectiva real (%)` = fmt(tab_tasas$r_ef_real),
  `r implícita real (%)` = fmt(tab_tasas$r_impl), `ASF (pp PIB)` = fmt(tab_tasas$asf, 1), check.names = FALSE)
cat("\n", strrep("=", 100), "\nTABLA 3. Tasa implícita (real) y efectivamente pagada (nominal y real), 2000-2025\n", strrep("=", 100), "\n", sep = "")
print(tab3, row.names = FALSE)
cat(sprintf("Con intereses del SPNF, la tasa efectiva nominal 2020-2025 es: %s %%.\n",
            paste(fmt(tab_tasas$r_spnf[tab_tasas$anio >= 2020]), collapse = "; ")))
guardar("T03_tasas_2000_2025", tab_tasas)
guardar("T03_tasas_formato_articulo", tab3)

sub3 <- tab_tasas[tab_tasas$anio >= 2001, ]
tab3a <- data.frame(
  Indicador = c("DE r implícita real (pp)", "DE r efectiva nominal (pp)", "DE r efectiva real (pp)",
                "Razón DE implícita / efectiva nominal", "Razón DE implícita / efectiva real",
                "Correlación r implícita vs. efectiva nominal 2001-2025", "Correlación r implícita vs. efectiva real 2001-2025",
                "Correlación r implícita vs. efectiva real 2001-2019",
                "r efectiva nominal mínima", "r efectiva nominal máxima", "Años con ASF < 0", "ASF medio 2020-2025 (pp PIB)",
                "Años con |ASF| > 5 pp", "Años con |ASF| > 5 pp, serie del BCE sin ajustar", "Años con r efectiva real < g real"),
  Valor = c(sd(sub3$r_impl), sd(sub3$r_ef), sd(sub3$r_ef_real), sd(sub3$r_impl) / sd(sub3$r_ef), sd(sub3$r_impl) / sd(sub3$r_ef_real),
            cor(sub3$r_impl, sub3$r_ef), cor(sub3$r_impl, sub3$r_ef_real), cor(sub3$r_impl[sub3$anio <= 2019], sub3$r_ef_real[sub3$anio <= 2019]),
            min(sub3$r_ef), max(sub3$r_ef), sum(sub3$asf < 0), mean(sub3$asf[sub3$anio >= 2020]),
            sum(abs(sub3$asf) > 5), sum(abs(sub3$asf_deudaalt) > 5), sum(df_rg$r_ef_real < df_rg$g_dec)))
mostrar("TABLA 3a. Contraste r implícita frente a r efectiva (nominal y real)", tab3a, 3)
guardar("T03a_contraste_tasas", tab3a)
