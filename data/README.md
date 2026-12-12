# Datos

Cada archivo corresponde a **una sola fuente**. Ningún script contiene datos: `R/01_datos.R` lee estos archivos, valida su cobertura y construye el panel. Los valores son los que usa el artículo; para reproducirlo no se requiere descargar nada.

| Archivo | Fuente | Variables | Cobertura |
|---|---|---|---|
| `bce_spnf_panel.csv` | Banco Central del Ecuador (2026), operaciones del SPNF y cuentas nacionales | `pb`, `deuda_bce`, `oil`, `g_pib` | 2000-2025 |
| `bce_pib_nominal.csv` | Banco Central del Ecuador, cuentas nacionales | `pib_nom_musd`, `preliminar` | 2000-2025 |
| `bce_intereses_2020_2025.csv` | Banco Central del Ecuador | `int_gc_musd`, `int_spnf_musd` | 2020-2025 |
| `paredes2023_tabla4.csv` | Paredes, Aguirre y Poveda (2023), Tabla 4 | `deuda_total_musd`, `int_gc_musd`, `tasa_promedio_ponderada` | 2001-2019 |
| `bm_deflactor_pib.csv` | World Bank (2026), World Development Indicators, inflación del deflactor del PIB, serie vinculada | `infl_deflactor` | 2000-2025 |
| `mf2009_deuda_total_2000.csv` | Ministerio de Finanzas del Ecuador (2009), Gráfico 19, p. 32 | `deuda_total_musd` | 2000 |

## Diccionario de variables

| Variable | Definición | Unidad |
|---|---|---|
| `anio` | Año calendario | año |
| `pb` | Balance primario del Sector Público No Financiero (SPNF) | % del PIB |
| `deuda_bce` | Deuda pública bruta del SPNF, serie publicada por el BCE (sin ajustar) | % del PIB |
| `oil` | Ingresos petroleros del SPNF | % del PIB |
| `g_pib` | Crecimiento real del PIB | % anual |
| `pib_nom_musd` | PIB nominal | millones de USD corrientes |
| `preliminar` | 1 si la cifra es preliminar | indicador |
| `int_gc_musd` | Intereses pagados por el Gobierno Central | millones de USD |
| `int_spnf_musd` | Intereses pagados por el SPNF (control de cobertura) | millones de USD |
| `deuda_total_musd` | Deuda pública total (agregada) | millones de USD |
| `tasa_promedio_ponderada` | Tasa promedio ponderada de la deuda pública total (solo 2018 y 2019) | % |
| `infl_deflactor` | Inflación del deflactor del PIB | % anual |

## Series construidas (en `R/01_datos.R` y `R/02_variables.R`)

- **Deuda homogénea (baseline):** la serie del BCE coincide con la deuda *consolidada* del Ministerio de Economía y Finanzas en 2015-2017 y con la *agregada* en los demás años. Para esos tres años se reemplaza por `100 × deuda_total_musd / pib_nom_musd` (Paredes et al., 2023, y PIB del BCE). Con `BOHN_DEBT=bce` se usa la serie sin ajustar.
- **Deuda agregada sobre PIB nominal vigente (robustez, Tabla 7):** Paredes et al. (2023) sobre el PIB nominal vigente para 2001-2019, serie del BCE para 2020-2025 y, para 2000, la deuda total del Ministerio de Finanzas del Ecuador (2009): USD 14.052,7 millones (Gráfico 19, p. 32), equivalente a 80,2 % del PIB nominal vigente. Si ese archivo queda vacío, el código omite las dos filas de esta variante en la Tabla 7 y lo avisa.
- **Tasa efectivamente pagada:** 2001-2017, intereses del GC sobre deuda total menos 0,134 pp (Paredes et al., 2023); 2018-2019, tasa promedio ponderada; 2020-2025, intereses del GC sobre la deuda bruta del SPNF en dólares corrientes, sin factor de corrección.

## Condiciones de uso de los datos

Estos archivos reproducen cifras publicadas por terceros, con su fuente. No se les asigna una licencia nueva: quien los reutilice debe citar la fuente original y respetar sus condiciones.

- Banco Central del Ecuador y Ministerio de Finanzas del Ecuador: información pública.
- World Bank, World Development Indicators: CC BY 4.0.
- Paredes et al. (2023): el artículo se publica bajo CC BY-NC-ND 4.0; aquí se reproducen solo las cifras de su Tabla 4, con atribución.

## Referencias de las fuentes

- Banco Central del Ecuador. (2026). *Sector fiscal y cuentas nacionales del Ecuador, 2000-2025* [Conjunto de datos]. https://www.bce.fin.ec
- Ministerio de Finanzas del Ecuador. (2009). *Informe de transparencia y rendición de cuentas 2009*. https://www.economicoproductivo.gob.ec/wp-content/uploads/downloads/2012/08/Informe-Transparencia-y-Rendici%C3%B3n-de-Cuentas-2009.pdf
- Paredes, G. J., Aguirre T., K., & Poveda F., D. (2023). Ecuador: los debates sobre la sostenibilidad de la deuda y el ahorro público (2001-2019). *Revista de la Facultad de Ciencias Económicas*, 5(5). Universidad de Guayaquil. https://revistas.ug.edu.ec/index.php/fce/es/article/view/824/2036
- World Bank. (2026). *GDP deflator: linked series and inflation, GDP deflator (annual %)* [Data set]. World Development Indicators. https://data.worldbank.org
