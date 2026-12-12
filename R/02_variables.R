## =====================================================================
## 02_variables.R  Variables derivadas y tasas de interés (ecuaciones 1-3)
## =====================================================================

## ── Regresores y variables fiscales ───────────────────────────────────
lag1 <- function(x) c(NA, x[-length(x)])
df$d_lag      <- lag1(df$deuda)
df$dlag_bce   <- lag1(df$deuda_bce)
df$dlag_adj   <- lag1(df$deuda_adj)
df$dlag_agr   <- lag1(df$deuda_agr)
df$D_post2015 <- as.integer(df$anio >= 2015)
df$D_2020     <- as.integer(df$anio == 2020)
df$d_lag_post <- df$d_lag * df$D_post2015            # Modelo 2
df$d_lag2     <- df$d_lag^2                          # Modelo 3
df$bpnp       <- df$pb - df$oil                      # (1) balance primario no petrolero
df$dpb        <- c(NA, diff(df$pb))                  # (2) Δpb
df$dbpnp      <- c(NA, diff(df$bpnp))                #     Δbpnp
df$g_dec      <- df$g_pib / 100
df$pi_def     <- df$infl_def / 100
df$g_nom      <- c(NA, diff(df$pib_nom) / df$pib_nom[-n])
## (3) tasa implícita real de la identidad de la deuda
df$r_impl     <- ifelse(!is.na(df$d_lag) & df$d_lag > 0,
                        ((df$deuda + df$pb) / df$d_lag) * (1 + df$g_dec) - 1, NA_real_)
df$r_g_dif    <- df$r_impl - df$g_dec
df$log_gdp    <- cumsum(log(1 + df$g_dec))           # índice log-PIB real (2000 = log(1 + g_2000))

## Control de coherencia: (1 + g)(1 + π) - 1 frente al crecimiento del PIB nominal
chk_gn <- (1 + df$g_dec) * (1 + df$pi_def) - 1 - df$g_nom
cat(sprintf("Coherencia g real x deflactor vs PIB nominal: máx |dif| = %.2f pp (año %d).\n",
            100 * max(abs(chk_gn), na.rm = TRUE), df$anio[which.max(abs(chk_gn))]))

## ── Tasa efectivamente pagada (Paredes et al., 2023, y BCE) ───────────
## a: 2001-2017, intereses del GC / deuda total - 0,134 pp (Paredes et al., Tabla 4)
## b: 2018-2019, tasa promedio ponderada de la deuda total (Paredes et al., Tabla 4)
## c: 2020-2025, intereses del GC (BCE) / deuda bruta SPNF en MUSD, sin factor de corrección
FACTOR_CORR <- 0.134
tasa_a <- data.frame(anio = paredes$anio, int_gc = paredes$int_gc_musd, deuda_musd = paredes$deuda_total_musd)
tasa_a$r_ef  <- round(100 * tasa_a$int_gc / tasa_a$deuda_musd - FACTOR_CORR, 2)
pond <- !is.na(paredes$tasa_promedio_ponderada)
tasa_a$r_ef[pond] <- paredes$tasa_promedio_ponderada[pond]
tasa_a$tramo <- ifelse(pond, "b", "a")

ix_c <- match(int_bce$anio, df$anio)
tasa_c <- data.frame(anio = int_bce$anio, int_gc = int_bce$int_gc_musd,
                     deuda_musd = df$deuda[ix_c] / 100 * df$pib_nom[ix_c])
tasa_c$r_ef  <- round(100 * tasa_c$int_gc / tasa_c$deuda_musd, 2)
tasa_c$tramo <- "c"

tab_tasas <- rbind(tasa_a, tasa_c)
ix <- match(tab_tasas$anio, df$anio)
tab_tasas$deuda_pib <- df$deuda[ix]
tab_tasas$r_impl    <- 100 * df$r_impl[ix]
tab_tasas$infl_def  <- df$infl_def[ix]
tab_tasas$r_ef_real <- 100 * ((1 + tab_tasas$r_ef / 100) / (1 + df$pi_def[ix]) - 1)
tab_tasas$g_nom     <- 100 * df$g_nom[ix]
## ASF = d_t - [d_{t-1}(1 + r efectiva)/(1 + g nominal) - pb_t]
tab_tasas$asf <- df$deuda[ix] - (df$d_lag[ix] * (1 + tab_tasas$r_ef / 100) / (1 + df$g_nom[ix]) - df$pb[ix])
tab_tasas$asf_deudaalt <- df$deuda_bce[ix] - (df$dlag_bce[ix] * (1 + tab_tasas$r_ef / 100) / (1 + df$g_nom[ix]) - df$pb[ix])
tab_tasas$r_spnf <- NA_real_
tab_tasas$r_spnf[tab_tasas$tramo == "c"] <- round(100 * int_bce$int_spnf_musd / tasa_c$deuda_musd, 2)
fila2000 <- tab_tasas[1, ]; fila2000[1, ] <- NA
fila2000$anio <- 2000; fila2000$tramo <- "base"; fila2000$deuda_pib <- df$deuda[df$anio == 2000]
tab_tasas <- rbind(fila2000, tab_tasas); rownames(tab_tasas) <- NULL

df$r_ef      <- tab_tasas$r_ef[match(df$anio, tab_tasas$anio)]
df$r_ef_real <- tab_tasas$r_ef_real[match(df$anio, tab_tasas$anio)] / 100   # decimal
