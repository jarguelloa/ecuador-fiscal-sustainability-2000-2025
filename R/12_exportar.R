## =====================================================================
## 12_exportar.R  Libro Excel, información de sesión y resumen
## =====================================================================

if (HAS_XLSX) {
  hojas <- TABLAS
  names(hojas) <- substr(gsub("[^A-Za-z0-9_]", "_", names(hojas)), 1, 31)
  openxlsx::write.xlsx(hojas, file.path(OUT_DIR, "tablas_bohn_ecuador.xlsx"), overwrite = TRUE)
} else message("openxlsx no disponible: solo se escriben los CSV.")
writeLines(c(sprintf("Serie de deuda: %s | semilla: %d | R = %d", DEBT_SERIES, SEED, R_BOOT),
             capture.output(sessionInfo())), file.path(OUT_DIR, "sessionInfo.txt"))

seccion("RESUMEN")
cat(sprintf("M1: rho = %.4f (HAC p = %.4f); IC95%% WB [%.4f, %.4f]; DWB [%.4f, %.4f]\n", rho1,
            tab6$p[tab6$Modelo == "Modelo 1 (baseline)" & tab6$Variable == "d_lag"],
            boots[[1]]$lo["d_lag"], boots[[1]]$hi["d_lag"], dwb1$lo["d_lag"], dwb1$hi["d_lag"]))
cat(sprintf("M2: rho2 = %.4f (HAC p = %.4f); DWB IC [%.4f, %.4f]\n", coef(mod2)["d_lag_post"], r_chg["p"],
            quantile(Bd2[, "d_lag_post"], .025), quantile(Bd2[, "d_lag_post"], .975)))
cat(sprintf("M3: rho3 = %.5f; p bilateral = %.4f; p unilateral = %.4f; d* = %.2f%%\n",
            coef(mod3)["d_lag2"], tab_h2$p_valor[1], tab_h2$p_valor[2], d_star))
cat(sprintf("Quiebre: %d (supF = %.2f); Chow 2014|2015 F = %.3f (p = %.4f); CUSUMSQ p = %.3f\n",
            bp_year, supF, chow_a["stat"], chow_a["p"], csq$p))
cat(sprintf("Salidas en: %s\n", OUT_DIR))
