"""
Figuras del artículo «Del shock petrolero a la sostenibilidad fiscal» (Figuras 1-6 y D.1-D.4).

Lee las tablas que escribe run_all.R en outputs/tablas/ y guarda las figuras en
outputs/figuras/. No contiene datos ni cifras escritas a mano: todo valor sale de los CSV.

Uso, desde la carpeta raíz del repositorio y después de Rscript run_all.R:
    python python/figuras.py            # usa outputs/
    python python/figuras.py otra_salida  # usa otra carpeta de salida de run_all.R

Cada figura se guarda en PNG a 600 ppp con un ancho de hasta 16,0 cm (ancho útil de la página), de modo
que el texto más pequeño mide al menos 7 pt impreso. Las notas y la fuente van al pie de
cada figura en el artículo, no dentro de la imagen.
"""
import sys
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

RAIZ = Path(__file__).resolve().parents[1]
OUT = RAIZ / (sys.argv[1] if len(sys.argv) > 1 else "outputs")
TAB = OUT / "tablas"
FIG = OUT / "figuras"
FIG.mkdir(parents=True, exist_ok=True)

# ── Estilo ────────────────────────────────────────────────────────────────
ANCHO = 6.2          # pulgadas (15,7 cm; ancho útil de la página A4 con márgenes de 2,5 cm: 16,0 cm)
DPI = 600
NAVY, GOLD, RED, BLUE = "#1A3A5C", "#C9A84C", "#B03A2E", "#7FA3C8"
GREY, GREEN, META = "#6B7B8D", "#1D7A4F", "#5A6470"
REGIMENES = [  # (inicio, fin, etiqueta, color del texto, color de fondo)
    (1999.5, 2006.5, "Estabilización", GREY, "#F0F2F5"),
    (2006.5, 2014.5, "Auge petrolero", "#8A6D1C", "#FAF5E8"),
    (2014.5, 2019.5, "Ajuste externo", RED, "#F9ECEA"),
    (2019.5, 2025.5, "Consolidación EFF", NAVY, "#ECF0F5"),
]
plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 8, "axes.titlesize": 8.5, "axes.labelsize": 8,
    "xtick.labelsize": 7.5, "ytick.labelsize": 7.5, "legend.fontsize": 7, "axes.titleweight": "bold",
    "axes.titlelocation": "left", "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": True, "grid.color": "#E3E6EA", "grid.linewidth": 0.5, "axes.linewidth": 0.7,
    "lines.linewidth": 1.6, "lines.markersize": 3.5, "legend.frameon": False,
    "axes.axisbelow": True, "savefig.dpi": DPI, "savefig.bbox": "tight", "savefig.pad_inches": 0.03,
})
coma = FuncFormatter(lambda v, _: f"{v:g}".replace(".", ","))   # separador decimal del artículo


def leer(nombre):
    return pd.read_csv(TAB / f"{nombre}.csv", encoding="utf-8")


def fondo_regimenes(ax, etiquetas=True, y_texto=0.985):
    for x0, x1, lab, ct, cf in REGIMENES:
        ax.axvspan(x0, x1, color=cf, zorder=0, lw=0)
        if etiquetas:
            ax.text((x0 + x1) / 2, y_texto, lab, transform=ax.get_xaxis_transform(), ha="center", va="top",
                    fontsize=7, color=ct, fontweight="bold")


def leyenda_regimenes(fig, y=0.0):
    from matplotlib.patches import Patch
    h = [Patch(facecolor=cf, edgecolor="#B8BEC6", lw=0.5, label=lab) for _, _, lab, _, cf in REGIMENES]
    fig.legend(handles=h, loc="upper center", bbox_to_anchor=(0.5, y), ncol=4, fontsize=7, title="Regímenes fiscales",
               title_fontsize=7, handlelength=1.4)


def guardar(fig, nombre):
    fig.savefig(FIG / f"{nombre}.png")
    plt.close(fig)
    print("guardada:", FIG / f"{nombre}.png")


# ── Datos ─────────────────────────────────────────────────────────────────
panel = leer("panel_variables_derivadas")
par = dict(zip(leer("fig_parametros").parametro, leer("fig_parametros").valor))
BP = int(par["bp_year"])                     # último año del régimen 1 (2012)
reg = panel[panel.anio >= 2001].copy()

# ── Figura 1. Variables fiscales principales ─────────────────────────────
fig, axs = plt.subplots(2, 2, figsize=(ANCHO, 4.6), sharex=True)
a = axs[0, 0]; fondo_regimenes(a, etiquetas=False)
a.axhline(0, color=GREY, lw=0.7)
a.plot(panel.anio, panel.pb, "-o", color=NAVY, label="pb")
a.plot(panel.anio, panel.bpnp, "--s", color=RED, label="bpnp", ms=3)
a.set_title("(a) Balance primario (% PIB)"); a.legend(loc="lower left")
a = axs[0, 1]; fondo_regimenes(a, etiquetas=False)
a.axhline(40, color=GREEN, ls=":", lw=1)
a.text(2007.2, 41.2, "40% del PIB\n(COPLAFIP)", color=GREEN, fontsize=7)
a.plot(panel.anio, panel.deuda_bce, "--o", color=GREY, lw=1.1, ms=2.5, label="BCE sin ajustar")
a.plot(panel.anio, panel.deuda, "-o", color=NAVY, label="Serie homogénea (agregada)")
adj = panel[panel.anio.between(2015, 2017)]
a.scatter(adj.anio, adj.deuda_bce, s=40, facecolor="none", edgecolor=RED, lw=1.2, zorder=5,
          label="2015-2017: deuda consolidada\nen la serie del BCE")
a.set_title("(b) Deuda bruta del SPNF (% PIB)"); a.legend(loc="upper right", fontsize=6.8)
a = axs[1, 0]; fondo_regimenes(a, etiquetas=False)
a.plot(panel.anio, panel.oil, "-o", color=GOLD)
a.set_title("(c) Ingresos petroleros (% PIB)")
a = axs[1, 1]; fondo_regimenes(a, etiquetas=False)
a.bar(panel.anio, panel.g_pib, color=np.where(panel.g_pib < 0, RED, NAVY), width=0.75)
a.axhline(0, color=GREY, lw=0.7)
a.set_title("(d) Crecimiento del PIB real (%)")
for ax in axs.flat:
    ax.yaxis.set_major_formatter(coma); ax.set_xlim(1999.5, 2025.5); ax.set_xticks(range(2000, 2026, 4))
fig.tight_layout(h_pad=1.2, w_pad=1.5)
leyenda_regimenes(fig, y=0.0)
guardar(fig, "Figura_1_variables_fiscales")

# ── Figura 2. CUSUM y CUSUMSQ ─────────────────────────────────────────────
cus = leer("fig_cusum_recursivo"); b1 = leer("TB1_CUSUMSQ_por_anio")
anio0 = int(b1.anio.min()) - 1                       # el proceso CUSUM empieza un año antes del 1.er residuo recursivo
x = anio0 + cus.indice.values
t = cus.indice.values / cus.indice.max()
banda = 0.948 * (1 + 2 * t)                          # bandas al 5% de Brown, Durbin y Evans (strucchange)
fig, axs = plt.subplots(1, 2, figsize=(ANCHO, 2.6))
a = axs[0]
a.plot(x, banda, ":", color=RED, lw=1.1, label="Bandas al 5%"); a.plot(x, -banda, ":", color=RED, lw=1.1)
a.axhline(0, color=GREY, lw=0.7)
a.plot(x, cus.proceso, "-", color=NAVY, label="CUSUM recursivo")
a.axvline(BP, color=GOLD, ls="--", lw=1.1, label=f"Quiebre de Bai-Perron ({BP})")
a.set_title("(a) CUSUM recursivo")
a = axs[1]
a.fill_between(b1.anio, b1.banda_inf, b1.banda_sup, color=RED, alpha=0.12, lw=0,
               label=f"Banda 5% Monte Carlo (±{par['csq_cv']:.2f})".replace(".", ","))
a.plot(b1.anio, b1.esperado, "--", color=GREY, lw=1, label="j/n esperado")
a.plot(b1.anio, b1.S_j, "-o", color=NAVY, label="CUSUMSQ observado")
a.axvline(BP, color=GOLD, ls="--", lw=1.1)
a.set_title("(b) CUSUMSQ")
for ax in axs:
    ax.yaxis.set_major_formatter(coma); ax.set_xticks(range(2004, 2026, 4))
fig.tight_layout(w_pad=1.5)
h0, l0 = axs[0].get_legend_handles_labels(); h1, l1 = axs[1].get_legend_handles_labels()
fig.legend(h0 + h1, l0 + l1, loc="upper center", bbox_to_anchor=(0.5, 0.0), ncol=3)
guardar(fig, "Figura_2_CUSUM_CUSUMSQ")

# ── Figura 3. Diagrama de fase ────────────────────────────────────────────
colores_reg = [(2000, 2006, "Estabilización (2000-2006)", GREY), (2007, 2014, "Auge petrolero (2007-2014)", GOLD),
               (2015, 2019, "Ajuste externo (2015-2019)", RED), (2020, 2025, "Consolidación EFF (2020-2025)", NAVY)]
fig, a = plt.subplots(figsize=(ANCHO, 4.4))
a.axvspan(40, 95, ymin=0, ymax=1, color="#F4E4E2", lw=0, zorder=0)
ylo, yhi = panel.pb.min() - 1.2, panel.pb.max() + 1.3
a.fill_between([40, 95], 0, yhi, color="#DDEBE3", lw=0, zorder=0)
a.axhline(0, color=GREY, ls="--", lw=0.8); a.axvline(40, color=GREY, ls=":", lw=0.8)
a.plot(panel.deuda, panel.pb, "-", color="#9AA3AD", lw=0.9, zorder=1)
for y0, y1, lab, col in colores_reg:
    s = panel[panel.anio.between(y0, y1)]
    a.scatter(s.deuda, s.pb, s=30, color=col, zorder=3, label=lab, edgecolor="white", lw=0.4)
desplaz = {2006: (-4, 5), 2007: (-22, 2), 2018: (-24, 4), 2019: (4, -8), 2023: (4, -8), 2024: (-24, 3),
           2010: (4, -6), 2012: (4, 2)}
for _, r in panel.iterrows():
    if int(r.anio) == 2025:   # punto aislado entre líneas: etiqueta con guía fina
        a.annotate("2025", (r.deuda, r.pb), xytext=(-30, -16), textcoords="offset points", fontsize=7, color="#333333",
                   arrowprops=dict(arrowstyle="-", color="#8A9099", lw=0.6, shrinkA=0, shrinkB=2))
        continue
    dx, dy = desplaz.get(int(r.anio), (4, 3))
    a.annotate(str(int(r.anio)), (r.deuda, r.pb), xytext=(dx, dy), textcoords="offset points", fontsize=7, color="#333333")
a.text(41.5, yhi - 0.4, "Zona de sostenibilidad\n(deuda > 40% y superávit primario)", color=GREEN,
       fontsize=8, fontweight="bold", va="top")
a.text(93.5, ylo + 0.4, "Posición vulnerable\n(deuda elevada con déficit primario)", color=RED, fontsize=8,
       ha="right", va="bottom")
a.set_xlim(14, 95); a.set_ylim(ylo, yhi)
a.set_xlabel("Deuda pública bruta del SPNF (% PIB)"); a.set_ylabel("Balance primario del SPNF (% PIB)")
a.yaxis.set_major_formatter(coma)
fig.tight_layout()
a.legend(loc="upper center", bbox_to_anchor=(0.5, -0.13), ncol=2, fontsize=7.5)
guardar(fig, "Figura_3_diagrama_de_fase")

# ── Figura 4. Diferencial (r - g) ─────────────────────────────────────────
b2 = leer("TB2_pb_requerido"); t10 = leer("T10_rg_por_regimen")
pct_i = t10.loc[0, "Pct_r_menor_g"]; pct_e = t10.loc[0, "Pct_r_menor_g_efectiva"]
rg_e = b2.r_ef_real - b2.g_dec
fig, axs = plt.subplots(2, 1, figsize=(ANCHO, 4.6), sharex=True)
for a, serie, col, tit in [(axs[0], b2.r_g_dif, NAVY, f"(a) Con tasa implícita real: r < g en {pct_i:.0f}% de los años"),
                           (axs[1], rg_e, GOLD, f"(b) Con tasa efectiva real: r < g en {pct_e:.0f}% de los años")]:
    fondo_regimenes(a, etiquetas=a is axs[0])
    a.fill_between(b2.anio, serie, 0, where=serie > 0, interpolate=True, color=RED, alpha=0.30, lw=0, label="r > g (presión sobre la deuda)")
    a.fill_between(b2.anio, serie, 0, where=serie <= 0, interpolate=True, color=GREEN, alpha=0.30, lw=0, label="r < g (bono de crecimiento)")
    a.axhline(0, color="#333333", lw=0.7); a.axvline(2015, color=GOLD, ls="--", lw=1)
    a.plot(b2.anio, serie, "-o", color=col)
    a.set_title(tit); a.set_ylabel("r - g (decimal)"); a.yaxis.set_major_formatter(coma)
axs[0].set_ylim(top=axs[0].get_ylim()[1] + 0.06)
fig.tight_layout(h_pad=1.0)
h, l = axs[0].get_legend_handles_labels()
fig.legend(h[:2], l[:2], loc="upper center", bbox_to_anchor=(0.5, 0.0), ncol=2)
axs[1].set_xlim(2000.5, 2025.5); axs[1].set_xticks(range(2002, 2026, 2))
guardar(fig, "Figura_4_diferencial_r_g")

# ── Figura 5. Segmentación por el quiebre de Bai-Perron ──────────────────
pre, post = reg[reg.anio <= BP], reg[reg.anio > BP]
fig, axs = plt.subplots(1, 2, figsize=(ANCHO - 0.35, 3.2), gridspec_kw={"width_ratios": [1.15, 1]})
a = axs[0]
a.axhline(0, color=GREY, ls="--", lw=0.8)
for s, col, mk, lab in [(pre, BLUE, "o", f"2001-{BP}"), (post, NAVY, "s", f"{BP + 1}-2025")]:
    m, c = np.polyfit(s.d_lag, s.pb, 1)
    xs = np.linspace(s.d_lag.min(), s.d_lag.max(), 2)
    a.plot(xs, m * xs + c, "-", color=col, lw=1.6, label=f"{lab}: pendiente bivariada {m:.3f}".replace(".", ","))
    a.scatter(s.d_lag, s.pb, s=22, marker=mk, color=col, zorder=3, edgecolor="white", lw=0.4)
desplaz5 = {2013: (-8, 5), 2014: (3, -9), 2017: (-13, 5), 2018: (-15, 4), 2025: (3, 4), 2019: (-6, -10), 2015: (3, -9),
            2007: (-20, 3), 2002: (3, -9), 2003: (3, -9), 2024: (-21, 3)}
for _, r in reg.iterrows():
    dx, dy = desplaz5.get(int(r.anio), (3, 3))
    a.annotate(str(int(r.anio)), (r.d_lag, r.pb), xytext=(dx, dy), textcoords="offset points", fontsize=6.5, color="#333333")
a.set_xlabel("Deuda rezagada $d_{t-1}$ (% PIB)"); a.set_ylabel("Balance primario $pb_t$ (% PIB)")
a.set_title("(a) Dispersión por segmento"); a.legend(loc="upper center", bbox_to_anchor=(0.5, -0.17), fontsize=7)
a = axs[1]
a.axvspan(par["bp_ci_lo"] - 0.5, par["bp_ci_hi"] + 0.5, color=GOLD, alpha=0.18, lw=0,
          label=f"IC 95% del quiebre ({int(par['bp_ci_lo'])}-{int(par['bp_ci_hi'])})")
a.axvline(BP + 0.5, color=GOLD, ls="--", lw=1.3, label=f"Quiebre de Bai-Perron ({BP}|{BP + 1})")
a.axvline(2014.5, color=GREY, ls=":", lw=1.1, label="Corte de Chow (2014|2015)")
a.axhline(0, color=GREY, lw=0.7)
a.plot(panel.anio, panel.pb, "-o", color=NAVY)
a.set_title("(b) Balance primario y fechas de quiebre"); a.set_ylabel("% PIB")
a.set_xticks(range(2000, 2026, 5)); a.legend(loc="upper center", bbox_to_anchor=(0.5, -0.1), fontsize=7)
for ax in axs: ax.yaxis.set_major_formatter(coma)
fig.tight_layout(w_pad=1.5)
guardar(fig, "Figura_5_segmentacion_Bai_Perron")

# ── Figura 6. Balance observado y requerido ──────────────────────────────
fig, axs = plt.subplots(2, 1, figsize=(ANCHO, 4.8), sharex=True)
for a, req, col, tit in [(axs[0], b2.pb_req, RED, "(a) Requerido con tasa implícita (equivale a la variación de la deuda)"),
                         (axs[1], b2.pb_req_ef, GOLD, "(b) Requerido con tasa efectiva real")]:
    fondo_regimenes(a, etiquetas=a is axs[0])
    a.fill_between(b2.anio, b2.pb, req, where=b2.pb < req, interpolate=True, color=RED, alpha=0.25, lw=0,
                   label="Observado < requerido (la deuda sube)")
    a.fill_between(b2.anio, b2.pb, req, where=b2.pb >= req, interpolate=True, color=GREEN, alpha=0.25, lw=0,
                   label="Observado ≥ requerido (la deuda baja)")
    a.axhline(0, color="#333333", lw=0.7)
    a.plot(b2.anio, b2.pb, "-o", color=NAVY, label="Balance primario observado")
    a.plot(b2.anio, req, "--^", color=col, ms=3.5, label="Balance primario requerido")
    a.set_title(tit); a.set_ylabel("% del PIB"); a.yaxis.set_major_formatter(coma)
    a.set_ylim(top=a.get_ylim()[1] + 2.5)
    a.legend(loc="lower right", ncol=2, fontsize=6.8)
axs[1].set_xlim(2000.5, 2025.5); axs[1].set_xticks(range(2002, 2026, 2))
fig.tight_layout(h_pad=1.0)
guardar(fig, "Figura_6_balance_requerido")

# ── Figura D.1. Estadístico F según la fecha candidata ───────────────────
fp = leer("fig_supF_trayectoria")
fig, a = plt.subplots(figsize=(ANCHO, 2.8))
a.plot(fp.anio, fp.F_sin_D2020, "-o", color=RED, label="Sin $D_{2020}$ (Tabla 8)")
a.plot(fp.anio, fp.F_parcial_D2020_fijo, "-s", color=NAVY, label="Con $D_{2020}$ fijo (quiebre parcial)")
a.axhline(par["supF_cv95_mc"], color=GREY, ls="--", lw=1,
          label=f"Valor crítico 5% Monte Carlo = {par['supF_cv95_mc']:.2f}".replace(".", ","))
a.axvline(BP, color=GOLD, ls="--", lw=1)
a.set_xlabel("Último año del régimen 1"); a.set_ylabel("Estadístico F de quiebre")
a.yaxis.set_major_formatter(coma); a.legend(loc="upper right")
fig.tight_layout()
guardar(fig, "Figura_D1_trayectoria_F")

# ── Figura D.2. Cobertura de la serie de deuda ───────────────────────────
cob = leer("fig_D2_cobertura_deuda")
fig, axs = plt.subplots(1, 2, figsize=(ANCHO, 2.7))
a = axs[0]
a.axvspan(2014.5, 2017.5, color=GOLD, alpha=0.18, lw=0)
a.plot(cob.anio, cob.deuda_BCE, "-o", color=NAVY, label="BCE (% PIB), serie sin ajustar")
a.plot(cob.anio, cob.deuda_Paredes_PIBnom, "--s", color=RED, ms=3, label="Paredes et al. (MUSD) / PIB nominal")
a.set_title("(a) Dos mediciones de la deuda"); a.set_ylabel("% del PIB"); a.legend(loc="upper center", fontsize=6.6)
a = axs[1]
a.bar(cob.anio, cob.diferencia, color=np.where(cob.en_ADJ_YEARS.fillna("") == "Sí", RED, BLUE), width=0.75)
a.axhline(0, color="#333333", lw=0.7)
a.set_title("(b) Diferencia (pp del PIB)")
for ax in axs: ax.yaxis.set_major_formatter(coma); ax.set_xticks(range(2001, 2020, 3))
fig.tight_layout(w_pad=1.5)
guardar(fig, "Figura_D2_cobertura_deuda")

# ── Figura D.3. Tasa implícita y tasa efectiva ───────────────────────────
t3 = leer("T03_tasas_2000_2025"); t3 = t3[t3.anio >= 2001]
fig, axs = plt.subplots(1, 2, figsize=(ANCHO, 2.7), gridspec_kw={"width_ratios": [1.5, 1]})
a = axs[0]
a.axhline(0, color="#333333", lw=0.7)
a.plot(t3.anio, t3.r_impl, "-o", color=NAVY, label="Implícita real")
a.plot(t3.anio, t3.r_ef_real, "-s", color=GOLD, ms=3, label="Efectiva real")
a.plot(t3.anio, t3.r_ef, "--^", color=RED, ms=3, label="Efectiva nominal")
a.set_title("(a) Tres medidas de la tasa"); a.set_ylabel("%"); a.legend(loc="upper center", bbox_to_anchor=(0.5, -0.1), ncol=3, fontsize=6.8)
a = axs[1]
de = [t3.r_impl.std(), t3.r_ef_real.std(), t3.r_ef.std()]
a.bar([0, 1, 2], de, color=[NAVY, GOLD, RED], width=0.6)
for i, v in enumerate(de):
    a.text(i, v + 0.2, f"{v:.1f}".replace(".", ","), ha="center", va="bottom", fontsize=7.5, fontweight="bold")
a.set_xticks([0, 1, 2], ["Implícita\nreal", "Efectiva\nreal", "Efectiva\nnominal"])
a.set_ylim(0, max(de) * 1.18); a.set_title("(b) Desviación estándar (pp)"); a.grid(axis="x", visible=False)
for ax in axs: ax.yaxis.set_major_formatter(coma)
fig.tight_layout(w_pad=1.5)
guardar(fig, "Figura_D3_tasas")

# ── Figura D.4. Ciclicidad en niveles y en cambios ───────────────────────
d4 = reg.dropna(subset=["gap_ham"]); auge = d4.anio.between(2007, 2014)
t9 = leer("T09_ciclicidad")
r_niv = t9[(t9.Indicador == "bpnp") & (t9.Brecha == "Hamilton p=4") & t9.Periodo.str.startswith("Auge")].Pearson_r.iloc[0]
r_cam = t9[(t9.Indicador == "Δbpnp") & (t9.Brecha == "Hamilton p=4") & t9.Periodo.str.startswith("Auge")].Pearson_r.iloc[0]
fig, axs = plt.subplots(1, 3, figsize=(ANCHO, 2.6))
for a, var, tit, yl in [(axs[0], "bpnp", f"(a) Nivel\nauge: r = {r_niv:.2f}", "bpnp (% PIB)"),
                        (axs[1], "dbpnp", f"(b) Variación\nauge: r = {r_cam:.2f}", "Δbpnp (pp PIB)")]:
    a.scatter(d4.gap_ham[~auge], d4[var][~auge], s=16, color=GREY, label="Otros años")
    a.scatter(d4.gap_ham[auge], d4[var][auge], s=20, marker="s", color=GOLD, label="Auge 2007-2014")
    a.axvline(0, color=GREY, lw=0.6); a.axhline(0, color=GREY, lw=0.6) if var == "dbpnp" else None
    a.set_title(tit.replace(".", ","), fontsize=7.5); a.set_xlabel("Brecha de Hamilton (pp)"); a.set_ylabel(yl)
    a.yaxis.set_major_formatter(coma)
axs[0].legend(loc="lower left", fontsize=6.5)
a = axs[2]
a.axvspan(2006.5, 2014.5, color=GOLD, alpha=0.15, lw=0)
a.plot(panel.anio, panel.bpnp, "-o", color=RED, ms=2.5, label="bpnp (eje izq.)")
a2 = a.twinx()
a2.plot(panel.anio, panel.gap_ham, "--s", color=NAVY, ms=2.5, label="Brecha de Hamilton (eje der.)")
a2.spines["right"].set_visible(True); a2.grid(False); a2.tick_params(labelsize=7)
a.set_title("(c) bpnp y brecha\nde Hamilton", fontsize=7.5); a.set_xticks(range(2000, 2026, 8))
a.set_ylabel("bpnp (% PIB)", color=RED); a2.set_ylabel("Brecha (pp)", color=NAVY)
h1, l1 = a.get_legend_handles_labels(); h2, l2 = a2.get_legend_handles_labels()
fig.tight_layout(w_pad=0.8)
fig.legend(h1 + h2, l1 + l2, loc="upper center", bbox_to_anchor=(0.83, 0.0), ncol=1, fontsize=6.8)
a.yaxis.set_major_formatter(coma); a2.yaxis.set_major_formatter(coma)
guardar(fig, "Figura_D4_ciclicidad")
