## =====================================================================
## 04_inferencia_funciones.R  Errores HAC y bootstrap (solo definiciones)
## =====================================================================

## Newey-West con ancho de banda floor(4 (n/100)^(2/9)); con N = 25, l = 2
lag_nw  <- function(n) floor(4 * (n / 100)^(2 / 9))
nw_vcov <- function(m, lag = NULL)
  sandwich::NeweyWest(m, lag = if (is.null(lag)) lag_nw(nobs(m)) else lag, prewhite = FALSE, adjust = TRUE)
stars <- function(p) ifelse(p < .01, "***", ifelse(p < .05, "**", ifelse(p < .10, "*", "")))

tabla_hac <- function(m) {
  b <- coef(m); se <- sqrt(diag(nw_vcov(m))); tt <- b / se
  p <- 2 * pt(abs(tt), m$df.residual, lower.tail = FALSE)
  data.frame(Variable = names(b), Coef = unname(b), NW_SE = unname(se), t = unname(tt),
             p = unname(p), Signif = stars(p), row.names = NULL)
}
## Contraste de una combinación lineal l'b = 0 con varianza HAC
comb_lineal <- function(m, l) {
  V <- nw_vcov(m); est <- sum(l * coef(m)); se <- sqrt(drop(t(l) %*% V %*% l)); tt <- est / se
  c(est = est, se = se, t = tt, p = 2 * pt(abs(tt), m$df.residual, lower.tail = FALSE))
}

## Wild Bootstrap i.i.d. con pesos de Rademacher (Davidson y Flachaire, 2008).
## No fija semilla: se llama tras set.seed(SEED) para los tres modelos en orden.
wild_boot <- function(m, R = R_BOOT) {
  e <- residuals(m); f <- fitted(m); X <- model.matrix(m); nn <- length(e)
  B <- matrix(NA_real_, R, ncol(X), dimnames = list(NULL, colnames(X)))
  for (b in seq_len(R)) B[b, ] <- .lm.fit(X, f + e * sample(c(-1L, 1L), nn, replace = TRUE))$coefficients
  list(draws = B, lo = apply(B, 2, quantile, .025), hi = apply(B, 2, quantile, .975),
       sd = apply(B, 2, sd), mean = colMeans(B))
}

## Raíz simétrica de la matriz de covarianza del núcleo de Bartlett
bartlett_sqrt <- function(nn, l = DWB_L) {
  K  <- outer(1:nn, 1:nn, function(i, j) pmax(0, 1 - abs(i - j) / (l + 1)))
  ev <- eigen(K, symmetric = TRUE)
  ev$vectors %*% diag(sqrt(pmax(ev$values, 0))) %*% t(ev$vectors)
}
## Bootstrap salvaje dependiente (Shao, 2010): pesos normales correlacionados por el núcleo de Bartlett
dwb <- function(m, R = R_BOOT, l = DWB_L, seed = SEED) {
  e <- residuals(m); f <- fitted(m); X <- model.matrix(m); nn <- length(e); Ks <- bartlett_sqrt(nn, l)
  set.seed(seed)
  B <- matrix(NA_real_, R, ncol(X), dimnames = list(NULL, colnames(X)))
  for (b in seq_len(R)) B[b, ] <- .lm.fit(X, f + e * as.vector(Ks %*% rnorm(nn)))$coefficients
  list(draws = B, lo = apply(B, 2, quantile, .025), hi = apply(B, 2, quantile, .975), sd = apply(B, 2, sd))
}

## Bootstrap por bloques móviles (Künsch, 1989) para correlaciones y medias por período
mbb_idx <- function(n, l) {
  l <- max(1, min(l, n)); nb <- ceiling(n / l); st <- sample.int(n - l + 1, nb, replace = TRUE)
  as.vector(sapply(st, function(s0) s0:(s0 + l - 1)))[seq_len(n)]
}
cor_boot <- function(x, g, R = R_BOOT, alpha = ALPHA) {   # IC inf, IC sup, DE, P(r > 0)
  ok <- complete.cases(x, g); x <- x[ok]; g <- g[ok]; n <- length(x)
  if (n < 4) return(rep(NA_real_, 4))
  l <- max(2, round(n^(1/3)))
  rb <- vapply(seq_len(R), function(b) { i <- mbb_idx(n, l); suppressWarnings(cor(x[i], g[i])) }, numeric(1))
  q <- quantile(rb, c(alpha / 2, 1 - alpha / 2), na.rm = TRUE)
  c(unname(q[1]), unname(q[2]), sd(rb, na.rm = TRUE), mean(rb > 0, na.rm = TRUE))
}
mean_boot <- function(v, R = R_BOOT, alpha = ALPHA) {
  v <- v[!is.na(v)]; n <- length(v); if (n < 3) return(rep(NA_real_, 3))
  l <- max(2, round(n^(1/3))); mb <- vapply(seq_len(R), function(b) mean(v[mbb_idx(n, l)]), numeric(1))
  c(mean(v), unname(quantile(mb, c(alpha / 2, 1 - alpha / 2))))
}

## Estadísticos F de quiebre con coeficientes fijos (quiebre parcial)
fstats_parcial <- function(y, Xvar, Xfix, h) {
  nn <- length(y); k <- ncol(Xvar); kf <- ncol(Xfix)
  rr <- sum(.lm.fit(cbind(Xfix, Xvar), y)$residuals^2)
  ii <- h:(nn - h)
  F  <- vapply(ii, function(i) {
    pre <- as.numeric(seq_len(nn) <= i)
    ru  <- sum(.lm.fit(cbind(Xfix, Xvar * pre, Xvar * (1 - pre)), y)$residuals^2)
    ((rr - ru) / k) / (ru / (nn - kf - 2 * k)) }, numeric(1))
  setNames(F, ii)
}
