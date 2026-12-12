## =====================================================================
## 00_config.R  Parámetros, paquetes y utilidades de salida
## =====================================================================
## Todos los parámetros que cambian resultados están aquí. Las variables de
## entorno permiten cambiar la serie de deuda y la carpeta de salida sin
## editar el código:
##   BOHN_DEBT = "homogenea" (baseline del artículo) | "bce" (serie sin ajustar)
##   BOHN_OUT  = carpeta de salida (por defecto, outputs)

SEED        <- 1998L        # semilla única; cada bloque aleatorio la fija de nuevo
R_BOOT      <- 999L         # réplicas bootstrap
MC_REPS     <- 2000L        # simulaciones Monte Carlo del valor crítico del supF
CUSUMSQ_MC  <- 10000L       # simulaciones del valor crítico del CUSUMSQ
ALPHA       <- 0.10         # umbral de la regla de orientación cíclica
GAP_EP      <- "gap_ham"    # brecha para clasificar la orientación anual
ADJ_YEARS   <- 2015:2017    # años en que la serie del BCE coincide con la deuda consolidada
DWB_L       <- 2L           # ancho de banda del núcleo de Bartlett (bootstrap dependiente)
HP_LAMBDA   <- 6.25         # filtro HP anual (Ravn y Uhlig, 2002)
DEBT_SERIES <- Sys.getenv("BOHN_DEBT", "homogenea")
OUT_DIR     <- Sys.getenv("BOHN_OUT", "outputs")

DATA_DIR <- "data"
TAB_DIR  <- file.path(OUT_DIR, "tablas")
for (d in TAB_DIR) if (!dir.exists(d)) dir.create(d, recursive = TRUE)
stopifnot(DEBT_SERIES %in% c("homogenea", "bce"))

## Paquetes obligatorios (versiones en outputs/sessionInfo.txt)
req <- c("sandwich", "lmtest", "strucchange", "mFilter")
faltan <- req[!vapply(req, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltan))
  stop("Instale antes los paquetes: ", paste(faltan, collapse = ", "),
       "\n  install.packages(c(", paste0('"', faltan, '"', collapse = ", "), "))")
HAS_XLSX <- requireNamespace("openxlsx", quietly = TRUE)
suppressPackageStartupMessages({ library(sandwich); library(lmtest); library(strucchange) })

## Contenedor de tablas y funciones de salida
TABLAS <- list()
guardar <- function(nombre, x) {
  TABLAS[[nombre]] <<- x
  write.csv(x, file.path(TAB_DIR, paste0(nombre, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
  invisible(x)
}
mostrar <- function(titulo, x, digits = 4) {
  cat("\n", strrep("=", 100), "\n", titulo, "\n", strrep("=", 100), "\n", sep = "")
  num <- vapply(x, is.numeric, logical(1))
  x[num] <- lapply(x[num], round, digits)
  print(x, row.names = FALSE)
}
seccion <- function(txt) cat("\n\n", strrep("#", 100), "\n## ", txt, "\n", strrep("#", 100), "\n", sep = "")
