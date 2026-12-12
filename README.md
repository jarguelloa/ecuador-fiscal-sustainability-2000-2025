# Sostenibilidad fiscal del SPNF ecuatoriano, 2000-2025: función de reacción de Bohn

Material suplementario del artículo:

> Arguello Alvarado, J. A., & Bustos Chiliquinga, G. V. (en prensa). Del shock petrolero a la sostenibilidad fiscal: trayectoria, ajuste y restricciones de la política fiscal ecuatoriana, 2000-2025. *Cuestiones Económicas*. Banco Central del Ecuador.

El repositorio reproduce todas las tablas y figuras del artículo a partir de los datos públicos de `data/`. Estima la función de reacción fiscal de Bohn (1998) para el Sector Público No Financiero (SPNF) bajo dolarización, con errores HAC, Wild Bootstrap i.i.d. y bootstrap salvaje dependiente, quiebres estructurales, ciclicidad de la postura discrecional y el diferencial (r − g).

## Cómo reproducirlo

Requisitos: R (≥ 4.3) con `sandwich`, `lmtest`, `strucchange`, `mFilter` y, opcionalmente, `openxlsx`; Python (≥ 3.9) con lo indicado en `python/requirements.txt`.

```r
install.packages(c("sandwich", "lmtest", "strucchange", "mFilter", "openxlsx"))
```

Desde la carpeta raíz del repositorio:

```bash
Rscript run_all.R                 # 1. tablas: outputs/tablas/*.csv y outputs/tablas_bohn_ecuador.xlsx
python python/figuras.py          # 2. figuras: outputs/figuras/*.png (leen las tablas del paso 1)
```

La ejecución completa tarda menos de 15 segundos. El orden importa: las figuras no contienen cifras escritas a mano y leen los resultados de R.

Para la robustez con la serie de deuda del BCE sin ajustar:

```bash
BOHN_DEBT=bce BOHN_OUT=outputs_bce Rscript run_all.R
```

En Windows (PowerShell): `$env:BOHN_DEBT="bce"; $env:BOHN_OUT="outputs_bce"; Rscript run_all.R`.

## Estructura

```
data/                     una fuente por archivo y diccionario de variables (data/README.md)
R/00_config.R             parámetros (semilla 1998, R = 999, serie de deuda) y utilidades
R/01_datos.R              lectura y validación de las fuentes; deuda homogénea; Tabla C.1 e insumo de la Figura D.2
R/02_variables.R          bpnp, Δpb, tasa implícita, tasas efectivas y ajuste stock-flujo
R/03_brecha.R             brecha HP, Hamilton, MA(5) y HP-nivel; Tabla 4
R/04_inferencia_funciones.R   Newey-West y los tres bootstrap (solo funciones)
R/05_modelos.R            Modelos 1 a 3; Tabla 6
R/06_diagnosticos.R       Tabla 5 y Tabla A.1
R/07_robustez_rho.R       Tabla 7
R/08_quiebres.R           Tabla 8 y Tabla B.1
R/09_ciclicidad.R         Tabla 9
R/10_sostenibilidad.R     Tabla 10 y Tabla B.2
R/11_tasas.R              Tabla 3
R/12_exportar.R           libro Excel, sessionInfo y resumen
run_all.R                 ejecuta los pasos 00 a 12 en orden
python/figuras.py         Figuras 1 a 6 y D.1 a D.4
outputs/                  resultados de la última ejecución (tablas, figuras, log y sessionInfo)
                          log_run_all.txt es la salida de consola de: Rscript run_all.R > outputs/log_run_all.txt
docs/correspondencia_articulo.md   qué script produce cada tabla y figura, y decisiones metodológicas
```

`docs/correspondencia_articulo.md` indica, para cada tabla y figura del artículo, el script y el archivo de salida, junto con las decisiones metodológicas y dónde se fijan.

## Reproducibilidad

- Semilla única (1998). Cada bloque aleatorio la fija de nuevo, de modo que cada resultado no depende del orden en que se ejecuten los demás.
- `outputs/sessionInfo.txt` registra las versiones de R y de los paquetes de la última ejecución.
- La reorganización en scripts por fase se verificó contra el script único anterior: las 31 tablas comunes coinciden celda por celda, y las cifras de las Tablas 3 a 10 coinciden con el artículo aceptado, incluidas las dos filas de la Tabla 7 con deuda agregada sobre PIB nominal vigente.

## Licencia y cita

El código se distribuye bajo licencia MIT (`LICENSE`). Los datos de `data/` son cifras publicadas por terceros y conservan las condiciones de su fuente (`data/README.md`). Para citar este material, use `CITATION.cff` o el DOI de Zenodo.

## Autores

- Javier Aaron Arguello Alvarado, investigador independiente, Guayas, Ecuador. ORCID [0009-0002-6958-537X](https://orcid.org/0009-0002-6958-537X).
- Gabriela Valeria Bustos Chiliquinga, Universidad Estatal de Milagro (UNEMI), Ecuador. ORCID [0000-0002-3746-9422](https://orcid.org/0000-0002-3746-9422).
