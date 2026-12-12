# Correspondencia entre el artículo y el código

Cada tabla y figura del artículo aceptado se reproduce con `Rscript run_all.R` (tablas) y `python python/figuras.py` (figuras). La columna «Salida» da el archivo de `outputs/tablas/` o `outputs/figuras/`; todas las tablas están también, una por hoja, en `outputs/tablas_bohn_ecuador.xlsx`.

## Tablas

| Artículo | Contenido | Script | Salida |
|---|---|---|---|
| Tabla 1 | Evidencia empírica previa (revisión de literatura) | — | No se calcula |
| Tabla 2 | Definición y fuente de las variables | — | `data/README.md` |
| Tabla 3 | Tasa implícita y tasa efectivamente pagada, 2000-2025 | `R/11_tasas.R` | `T03_tasas_formato_articulo.csv`, `T03_tasas_2000_2025.csv`; estadísticos del texto en `T03a_contraste_tasas.csv` |
| Tabla 4 | Estadísticas descriptivas | `R/03_brecha.R` | `T04_descriptivas.csv`; medias por régimen del texto en `T04a_medias_por_regimen.csv` |
| Tabla 5 | Diagnósticos del Modelo 1 | `R/06_diagnosticos.R` | `T05_diagnosticos_M1.csv`; VIF y observaciones influyentes en `T05a_VIF.csv` y `T05b_influencia_M1.csv` |
| Tabla 6 | Modelos 1 a 3: HAC, Wild Bootstrap i.i.d. y bootstrap salvaje dependiente | `R/05_modelos.R` | `T06_modelos_HAC_WB_DWB.csv`; bondad de ajuste, F anidados, ρ por régimen, respuesta marginal, H2, deuda centrada y cantidades derivadas en `T06a` a `T06g` |
| Tabla 7 | Sensibilidad de ρ | `R/07_robustez_rho.R` | `T07_robustez_rho.csv`; segmentos e intervalos de ρ en `T07a` y `T07b` |
| Tabla 8 | Estabilidad paramétrica | `R/08_quiebres.R` | `T08_estabilidad.csv`; BIC y LWZ en `T08a_BIC_LWZ.csv`; quiebre parcial en `T08b_quiebre_parcial.csv` |
| Tabla 9 | Ciclicidad de bpnp y Δbpnp | `R/09_ciclicidad.R` | `T09_ciclicidad.csv`; todas las combinaciones en `T09x_…`; filtros en muestra común y regresión en cambios en `T09a` y `T09b` |
| Tabla 10 | Diferencial (r − g) por régimen | `R/10_sostenibilidad.R` | `T10_rg_por_regimen.csv`; brecha de sostenibilidad e intervalos por bloques en `T10a` y `T10b` |
| Tabla A.1 | Correlaciones entre regresores | `R/06_diagnosticos.R` | `TA1_correlaciones_regresores.csv` |
| Tabla B.1 | CUSUMSQ por año | `R/08_quiebres.R` | `TB1_CUSUMSQ_por_anio.csv` |
| Tabla B.2 | Balance primario requerido y observado | `R/10_sostenibilidad.R` | `TB2_pb_requerido.csv` |
| Tabla C.1 | Panel de datos | `R/01_datos.R` | `TC1_panel_datos.csv` |

## Figuras

| Artículo | Contenido | Salida (`outputs/figuras/`) | Datos que lee (`outputs/tablas/`) |
|---|---|---|---|
| Figura 1 | Variables fiscales principales | `Figura_1_variables_fiscales.png` | `panel_variables_derivadas.csv` |
| Figura 2 | CUSUM y CUSUMSQ | `Figura_2_CUSUM_CUSUMSQ.png` | `fig_cusum_recursivo.csv`, `TB1_CUSUMSQ_por_anio.csv`, `fig_parametros.csv` |
| Figura 3 | Diagrama de fase | `Figura_3_diagrama_de_fase.png` | `panel_variables_derivadas.csv` |
| Figura 4 | Diferencial (r − g) | `Figura_4_diferencial_r_g.png` | `TB2_pb_requerido.csv`, `T10_rg_por_regimen.csv` |
| Figura 5 | Segmentación por el quiebre de Bai-Perron | `Figura_5_segmentacion_Bai_Perron.png` | `panel_variables_derivadas.csv`, `fig_parametros.csv` |
| Figura 6 | Balance observado y requerido | `Figura_6_balance_requerido.png` | `TB2_pb_requerido.csv` |
| Figura D.1 | Estadístico F según la fecha candidata | `Figura_D1_trayectoria_F.png` | `fig_supF_trayectoria.csv`, `fig_parametros.csv` |
| Figura D.2 | Cobertura de la serie de deuda | `Figura_D2_cobertura_deuda.png` | `fig_D2_cobertura_deuda.csv` (también da los rangos de diferencia que cita la Sección 3.2) |
| Figura D.3 | Tasa implícita y tasa efectiva | `Figura_D3_tasas.png` | `T03_tasas_2000_2025.csv` |
| Figura D.4 | Ciclicidad en niveles y en cambios | `Figura_D4_ciclicidad.png` | `panel_variables_derivadas.csv`, `T09_ciclicidad.csv` |

## Verificación

El 11 de diciembre de 2026, `run_all.R` se ejecutó desde cero (R 4.3.3, semilla 1998, R = 999) y sus 31 tablas coincidieron celda por celda, sin diferencia numérica, con las del script único anterior (`bohn_fiscal_v5.R`). Las cifras clave coinciden con el artículo aceptado: ρ = 0,0951 (p HAC = 0,105; intervalo bootstrap dependiente [−0,011; 0,201]), ρ₂ = −0,0685 (p = 0,088), p unilateral de H2 = 0,291, quiebre en 2012 (supF = 51,56; p bootstrap parcial = 0,019) y Chow 2014|2015 F = 4,690 (p = 0,0098).

Las dos filas de la Tabla 7 con «deuda agregada sobre PIB nominal vigente» usan, para 2000, la deuda total de USD 14.052,7 millones del Ministerio de Finanzas del Ecuador (2009, Gráfico 19, p. 32) y reproducen el artículo: ρ = 0,0758 (EE HAC 0,0525; p = 0,165), ρ = 0,0654 sin 2016 (p = 0,169) e intervalo bootstrap dependiente [−0,025; 0,173].

## Decisiones metodológicas

| Decisión | Elección | Dónde se fija |
|---|---|---|
| Serie de deuda del baseline | Homogénea (agregada); 2015-2017 reemplazados | `R/00_config.R` (`DEBT_SERIES`), `R/01_datos.R` |
| Errores estándar | Newey-West, ℓ = floor(4(N/100)^(2/9)) = 2, sin preblanqueo, con ajuste de grados de libertad | `R/04_inferencia_funciones.R` |
| Wild Bootstrap i.i.d. | Pesos de Rademacher, R = 999, una semilla para los tres modelos en orden | `R/05_modelos.R` |
| Bootstrap salvaje dependiente | Shao (2010), pesos normales con núcleo de Bartlett ℓ = 2, semilla por modelo | `R/04_inferencia_funciones.R` |
| Intervalos bootstrap | Percentiles 2,5 % y 97,5 % | `R/04_inferencia_funciones.R` |
| Brecha del producto | HP (λ = 6,25) sobre la tasa de crecimiento; Hamilton h = 2, p = 4 (p = 1 como robustez) | `R/03_brecha.R` |
| Quiebres | Un quiebre, recorte de 20 % (h = 5); supF en forma F con crítico Monte Carlo (2.000 réplicas) | `R/07_robustez_rho.R`, `R/08_quiebres.R` |
| Corte de Chow | 2014\|2015, coherente con D_post2015 | `R/08_quiebres.R` |
| H2 (fatiga fiscal) | Contraste unilateral (ρ₃ < 0) | `R/05_modelos.R` |
| Regla de orientación cíclica | Signo común de Pearson y Spearman y p < 0,10 en al menos uno | `R/09_ciclicidad.R` |
| Bootstrap de bloques | Bloques móviles, l = max(2, n^(1/3)), IC al 90 % | `R/04_inferencia_funciones.R` |
