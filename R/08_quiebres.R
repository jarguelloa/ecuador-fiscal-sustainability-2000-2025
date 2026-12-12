## =====================================================================
## 08_quiebres.R  Estabilidad paramétrica (Tabla 8, Tabla B.1, Figura D.1)
## =====================================================================

bp_sc  <- Fstats(bp_form, data = df_reg, from = h_trim)
supF   <- max(bp_sc$Fstats); p_supF <- sctest(bp_sc)$p.value
bp_ci  <- tryCatch(confint(bp1), error = function(e) NULL)
ci_lo  <- if (is.null(bp_ci)) NA else df_reg$anio[bp_ci$confint[1]]
ci_hi  <- if (is.null(bp_ci)) NA else df_reg$anio[bp_ci$confint[3]]
ci_txt <- if (is.null(bp_ci)) "n.d." else sprintf("%d-%d", ci_lo, ci_hi)

## BIC y LWZ por número de quiebres. p = q(m+1) + m. LWZ (Liu, Wu y Zidek, 1997):
## ln(RSS/(T - p)) + p c0 (ln T)^(2 + d0)/T, con c0 = 0,299 y d0 = 0,1
tab8a <- tryCatch({
  s <- summary(breakpoints(bp_form, data = df_reg, h = h_trim))
  m <- as.integer(colnames(s$RSS)); rss <- s$RSS["RSS", ]; q <- 4; Tn <- N_reg; pm <- q * (m + 1) + m
  data.frame(m_quiebres = m, parametros = pm, RSS = rss, BIC = s$RSS["BIC", ],
             LWZ = ifelse(Tn - pm > 0, log(rss / (Tn - pm)) + pm * 0.299 * log(Tn)^2.1 / Tn, NA), row.names = NULL)
}, error = function(e) NULL)
if (!is.null(tab8a)) { mostrar("TABLA 8a. RSS, BIC y LWZ según número de quiebres", tab8a); guardar("T08a_BIC_LWZ", tab8a) }

## Quiebre parcial: supF y Chow 2014|2015 con p por bootstrap salvaje dependiente bajo H0
y_p <- df_reg$pb; nn_p <- length(y_p)
i15 <- which(df_reg$anio == 2015); i14 <- i15 - 1
Ks_p <- bartlett_sqrt(nn_p, DWB_L)
Xc <- matrix(1, nn_p, 1, dimnames = list(NULL, "const"))
Xd <- cbind(d_lag = df_reg$d_lag); Xg <- cbind(gap_hp = df_reg$gap_hp); Xo <- cbind(oil = df_reg$oil)
XD20 <- cbind(D_2020 = df_reg$D_2020)

boot_quiebre <- function(label, Xv, Xf, h = h_trim, R = R_BOOT, seed = SEED) {
  Fo <- fstats_parcial(y_p, Xv, Xf, h)
  ib <- as.integer(names(Fo)[which.max(Fo)])
  fit0 <- .lm.fit(cbind(Xf, Xv), y_p); e0 <- fit0$residuals; f0 <- y_p - e0
  set.seed(seed)
  sb <- numeric(R); cb <- numeric(R)
  for (b in seq_len(R)) { Fb <- fstats_parcial(f0 + e0 * as.vector(Ks_p %*% rnorm(nn_p)), Xv, Xf, h)
                          sb[b] <- max(Fb); cb[b] <- Fb[as.character(i14)] }
  Fc <- unname(Fo[as.character(i14)]); k <- ncol(Xv)
  data.frame(Especificacion = label, supF = max(Fo), ultimo_anio_regimen1 = df_reg$anio[ib],
             p_supF_boot = (1 + sum(sb >= max(Fo))) / (R + 1),
             Chow_2014_2015_F = Fc, gl1 = k, gl2 = nn_p - ncol(Xf) - 2 * k,
             p_Chow_F = pf(Fc, k, nn_p - ncol(Xf) - 2 * k, lower.tail = FALSE),
             p_Chow_boot = (1 + sum(cb >= Fc)) / (R + 1), row.names = NULL)
}
cat("\nBootstrap de quiebre parcial (3 especificaciones, R = ", R_BOOT, ")...\n", sep = "")
tab8b <- rbind(
  boot_quiebre("Solo rho cambia (const, gap, oil y D_2020 fijos)", Xd,                     cbind(Xc, Xg, Xo, XD20)),
  boot_quiebre("rho y constante cambian (gap, oil y D_2020 fijos)", cbind(Xc, Xd),         cbind(Xg, Xo, XD20)),
  boot_quiebre("Todos cambian excepto D_2020 (fijo)",              cbind(Xc, Xd, Xg, Xo), XD20))
Fpath_parcial <- fstats_parcial(y_p, cbind(Xc, Xd, Xg, Xo), XD20, h_trim)
mostrar("TABLA 8b. Quiebre parcial: supF y Chow 2014|2015 con p bootstrap dependiente", tab8b)
guardar("T08b_quiebre_parcial", tab8b)

## Valor crítico Monte Carlo del supF (forma F, errores normales i.i.d., sin D_2020)
Xv0 <- cbind(Xc, Xd, Xg, Xo); Xf0 <- matrix(0, nn_p, 0)
fit_b <- .lm.fit(Xv0, y_p); sg <- sd(fit_b$residuals); fb <- y_p - fit_b$residuals
set.seed(SEED)
sup_mc  <- replicate(MC_REPS, max(fstats_parcial(fb + rnorm(nn_p, 0, sg), Xv0, Xf0, h_trim)))
cv_supF <- unname(quantile(sup_mc, c(.90, .95, .99)))

## Chow con p de la F(4, N - 8). El corte 2014|2015 es coherente con D_post2015.
chow_fn <- function(idx) { r <- sctest(bp_form, data = df_reg, type = "Chow", point = idx)
                           st <- unname(r$statistic); c(stat = st, p = pf(st, 4, N_reg - 8, lower.tail = FALSE)) }
chow_a <- chow_fn(i14); chow_b <- chow_fn(i15)

## CUSUM, OLS-CUSUM y CUSUMSQ con valor crítico simulado
efp_rec <- efp(bp_form, data = df_reg, type = "Rec-CUSUM"); t_rec <- sctest(efp_rec)
efp_ols <- efp(bp_form, data = df_reg, type = "OLS-CUSUM"); t_ols <- sctest(efp_ols)
cusumsq_fn <- function(data, formula = bp_form, reps = CUSUMSQ_MC) {
  rr <- recresid(formula, data = data); m <- length(rr)
  S  <- cumsum(rr^2) / sum(rr^2); ex <- seq_len(m) / m
  st <- max(abs(S - ex)[-m])
  set.seed(SEED)
  sim <- replicate(reps, { z <- rnorm(m)^2; max(abs(cumsum(z) / sum(z) - ex)[-m]) })
  list(m = m, S = S, ex = ex, stat = st, cv = unname(quantile(sim, 0.95)), p = mean(sim >= st))
}
csq <- cusumsq_fn(df_reg)
anios_rr <- df_reg$anio[(N_reg - csq$m + 1):N_reg]
tabB1 <- data.frame(anio = anios_rr, S_j = csq$S, esperado = csq$ex,
                    banda_inf = pmax(0, csq$ex - csq$cv), banda_sup = pmin(1, csq$ex + csq$cv))
tabB1$Estado <- ifelse(tabB1$S_j < tabB1$banda_inf | tabB1$S_j > tabB1$banda_sup, "Fuera", "Dentro")
guardar("TB1_CUSUMSQ_por_anio", tabB1)
cat(sprintf("CUSUMSQ: estadístico %.3f, crítico MC 5%% = %.3f, p = %.3f; años fuera de banda = %d de %d.\n",
            csq$stat, csq$cv, csq$p, sum(tabB1$Estado == "Fuera"), csq$m))

## Versiones que excluyen 2020 (equivalen a D_2020) y supF con varianza HAC (Andrews, 1993)
df_s20  <- df_reg[df_reg$anio != 2020, ]
t_rec20 <- sctest(efp(bp_form, data = df_s20, type = "Rec-CUSUM"))
t_ols20 <- sctest(efp(bp_form, data = df_s20, type = "OLS-CUSUM"))
csq20   <- cusumsq_fn(df_s20)
supF_hac <- tryCatch({
  sh <- Fstats(bp_form, data = df_reg, from = h_trim, vcov. = function(x, ...) sandwich::NeweyWest(x, lag = 2, prewhite = FALSE))
  c(stat = max(sh$Fstats), p = sctest(sh)$p.value)
}, error = function(e) c(stat = NA_real_, p = NA_real_))
sc_l <- Fstats(pb ~ d_lag + gap_hp_lvl + oil, data = df_reg, from = h_trim)
bp_l <- breakpoints(pb ~ d_lag + gap_hp_lvl + oil, data = df_reg, breaks = 1, h = h_trim)

tab8 <- data.frame(
  Prueba = c("Bai-Perron supF (1 quiebre, forma F)", "Bai-Perron supF con brecha HP-nivel", "supF con varianza HAC (forma Wald)",
             "Chow, corte 2014|2015 (coherente con D_post2015)", "Chow, corte 2015|2016 (versión previa)",
             "CUSUM recursivo", "OLS-CUSUM", "CUSUMSQ (crítico Monte Carlo)",
             "CUSUM recursivo excluyendo 2020", "OLS-CUSUM excluyendo 2020", "CUSUMSQ excluyendo 2020"),
  Estadistico = unname(c(supF, max(sc_l$Fstats), supF_hac["stat"], chow_a["stat"], chow_b["stat"], t_rec$statistic,
                         t_ols$statistic, csq$stat, t_rec20$statistic, t_ols20$statistic, csq20$stat)),
  p_valor = unname(c(p_supF, sctest(sc_l)$p.value, supF_hac["p"], chow_a["p"], chow_b["p"], t_rec$p.value, t_ols$p.value,
                     csq$p, t_rec20$p.value, t_ols20$p.value, csq20$p)),
  Detalle = c(sprintf("Último año del régimen 1: %d; IC95%%: %s; h = %d; crítico MC supF 10/5/1%% = %s",
                      bp_year, ci_txt, h_trim, paste(round(cv_supF, 2), collapse = "/")),
              sprintf("Quiebre: %d", df_reg$anio[bp_l$breakpoints]), "Andrews (1993), lag = 2",
              "F(4, N-8)", "F(4, N-8)", "Estabilidad de parámetros", "Estabilidad de parámetros",
              sprintf("Crítico MC 5%% = %.3f; %d de %d años fuera de banda", csq$cv, sum(tabB1$Estado == "Fuera"), csq$m),
              "N = 24", "N = 24", sprintf("Crítico MC 5%% = %.3f", csq20$cv)),
  Especificacion = c(rep("Sin D_2020", 8), rep("Excluye 2020 (= D_2020)", 3)), row.names = NULL)
mostrar("TABLA 8. Pruebas de estabilidad paramétrica", tab8)
guardar("T08_estabilidad", tab8)

## Insumos de las Figuras 2, 5 y D.1
guardar("fig_cusum_recursivo",
        data.frame(indice = seq_along(efp_rec$process) - 1, proceso = as.numeric(efp_rec$process)))
guardar("fig_supF_trayectoria",
        data.frame(anio = df_reg$anio[as.integer(names(Fpath_parcial))], F_parcial_D2020_fijo = as.numeric(Fpath_parcial),
                   F_sin_D2020 = bp_sc$Fstats[match(as.integer(names(Fpath_parcial)) - h_trim + 1, seq_along(bp_sc$Fstats))]))
guardar("fig_parametros",
        data.frame(parametro = c("bp_year", "bp_ci_lo", "bp_ci_hi", "csq_cv", "supF_cv95_mc", "N_reg", "chow_corte"),
                   valor = c(bp_year, ci_lo, ci_hi, csq$cv, cv_supF[2], N_reg, 2014.5)))
