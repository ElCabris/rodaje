#!/usr/bin/env python3
"""Verifica la especificación: esquema SQL, fórmulas y umbrales de alerta.

No es código de producto. Es la implementación de referencia contra la que se
contrastará el motor en Dart. Genera vectores.json (casos de prueba compartidos).
Uso:  python3 verificar_spec.py            (solo stdlib + numpy para la simulación)
"""
import calendar, json, math, sqlite3, statistics as st
from datetime import date, timedelta
from pathlib import Path

HERE = Path(__file__).parent
GAL_ML = 3785.411784          # galón estadounidense, exacto
OK = 0

def check(name, cond, detail=""):
    global OK
    if not cond:
        raise SystemExit(f"FALLA  {name}  {detail}")
    OK += 1
    print(f"ok  {name}{'  → ' + str(detail) if detail != '' else ''}")

# ───────── 1. Combustible ─────────
def fuel_windows(fills, tank_ml, min_m=80_000, min_tank=0.25):
    """fills en orden de bitácora: total_m (None si no hay odómetro), ml, full, missed, gap.
    gap = estado del peor salto de odómetro desde la tanqueada anterior."""
    out, anchor, ml, flags = [], None, 0, set()
    for f in fills:
        if anchor is None:
            if f["full"] and f["total_m"] is not None:
                anchor = f
            continue
        ml += f["ml"]
        if f.get("missed"): flags.add("falta_tanqueada")
        if f.get("gap", "none") != "none": flags.add("salto_" + f["gap"])
        if not f["full"]: continue
        if f["total_m"] is None:            # llenado sin odómetro: no puede cerrar
            flags.add("lleno_sin_odometro"); continue
        d = f["total_m"] - anchor["total_m"]
        if d <= 0 or "falta_tanqueada" in flags or "salto_unknown" in flags: q = "invalida"
        elif d < min_m or ml < min_tank * tank_ml or "salto_estimated" in flags: q = "baja"
        else: q = "definitiva"
        out.append(dict(id=f["id"], d_m=d, ml=ml, calidad=q, marcas=sorted(flags)))
        anchor, ml, flags = f, 0, set()
    return out, dict(desde=anchor and anchor["id"], ml=ml)

def km_gal(d_m, ml): return d_m / 1000 / (ml / GAL_ML)
def km_l(d_m, ml): return d_m / ml
def l_100(d_m, ml): return ml / d_m * 100

def g(gal): return round(gal * GAL_ML)
check("galones con 3 decimales sobreviven al guardar en ml",
      all(round(round(i / 1000 * GAL_ML) / GAL_ML, 3) == i / 1000 for i in range(1, 10_001)))

F = [dict(id="T1", total_m=10_000_000, ml=g(2.1), full=True),
     dict(id="T2", total_m=10_120_000, ml=g(1.0), full=False),
     dict(id="T3", total_m=10_290_000, ml=g(1.5), full=True),
     dict(id="T4", total_m=10_500_000, ml=g(1.8), full=True),
     dict(id="T5", total_m=10_705_000, ml=g(1.8), full=True),      # tras cambio de tablero sin salto
     dict(id="T6", total_m=10_890_000, ml=g(1.1), full=True, missed=True),
     dict(id="T7", total_m=10_990_000, ml=g(1.0), full=False)]
W, tail = fuel_windows(F, 12_000)
check("ventanas", [(w["id"], w["calidad"]) for w in W] ==
      [("T3", "definitiva"), ("T4", "definitiva"), ("T5", "definitiva"), ("T6", "invalida")])
for w in W[:3]:
    print(f"    {w['id']}: {w['d_m']/1000:.0f} km / {w['ml']/GAL_ML:.3f} gal = "
          f"{km_gal(w['d_m'], w['ml']):.1f} km/gal = {km_l(w['d_m'], w['ml']):.1f} km/L = {l_100(w['d_m'], w['ml']):.2f} L/100 km")
D = sum(w["d_m"] for w in W[:3]); V = sum(w["ml"] for w in W[:3])
prom = km_gal(D, V)
check("promedio = Σkm/Σvol", abs(prom - 705 / 6.1) < 0.05, f"{prom:.1f} km/gal")
check("autonomía", True, f"lleno {km_l(D, V)*12:.0f} km; hasta reserva (2 L) {km_l(D, V)*10:.0f} km")
check("cola abierta sin cifra", tail["desde"] == "T6" and tail["ml"] == g(1.0))
check("promedio de promedios engaña", (100/1 + 300/2) / 2 == 125 and round(400 / 3, 1) == 133.3, "125 vs 133.3")
# borrar un parcial intermedio debe cambiar la ventana, nunca romperla
check("borrar T2 recalcula T3", round(km_gal(*[fuel_windows(F[:1] + F[2:], 12_000)[0][0][k] for k in ("d_m", "ml")]), 1) == 193.3, "116.0 → 193.3 km/gal")
check("lleno sin odómetro se acumula", fuel_windows([F[0], dict(id="X", total_m=None, ml=g(1), full=True), F[2]], 12_000)[0][0]["ml"] == g(1) + g(1.5))
for ml in (1500, 3000, 6000, 10000):
    print(f"    incertidumbre por nivel de llenado (±0,2 L en cada extremo), {ml/1000:.1f} L: ±{(2**.5)*200/ml*100:.1f} %")

# ───────── 2. Odómetro, esquema y restricciones ─────────
db = sqlite3.connect(":memory:"); db.executescript((HERE.parent / "schema.sql").read_text())
M = (0, 0, "0", "dev")
db.execute("INSERT INTO vehicles(id,nickname,make,model,created_at,updated_at,hlc,device_id) VALUES('v','Prueba','X','Y',?,?,?,?)", M)
def seg(i, seq, why, on, start, end, opening, gap=0, gs="none"):
    db.execute("INSERT INTO odometer_segments(id,vehicle_id,seq,reason,started_on,start_reading_m,end_reading_m,opening_total_m,gap_m,gap_status,created_at,updated_at,hlc,device_id) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)", (i, "v", seq, why, on, start, end, opening, gap, gs, *M))
def entry(i, kind, on, s, odo, ds=0):
    db.execute("INSERT INTO entries(id,vehicle_id,kind,occurred_on,day_seq,segment_id,odometer_m,created_at,updated_at,hlc,device_id) VALUES(?,?,?,?,?,?,?,?,?,?,?)", (i, "v", kind, on, ds, s, odo, *M))
seg("s1", 1, "initial", "2026-03-01", 10_000_000, 10_560_000, 10_000_000)
seg("s2", 2, "cluster_replaced", "2026-03-28", 0, 99_990_000, None)
seg("s3", 3, "rollover", "2030-01-01", 0, None, None, 10_000, "estimated")
entry("e1", "reading", "2026-03-24", "s1", 10_500_000); entry("e2", "reading", "2026-04-02", "s2", 145_000)
entry("e3", "reading", "2030-02-01", "s3", 5_000)
T = dict(db.execute("SELECT id,total_m FROM v_timeline"))
check("distancia real a través de tableros", T == {"e1": 10_500_000, "e2": 10_705_000, "e3": 110_565_000}, T)
db.execute("UPDATE odometer_segments SET end_reading_m=10580000 WHERE id='s1'")
check("corregir la lectura final desplaza todo lo posterior",
      db.execute("SELECT total_m FROM v_timeline WHERE id='e2'").fetchone()[0] == 10_725_000)

def rejects(name, sql, args=()):
    try: db.execute(sql, args)
    except sqlite3.IntegrityError as e: check("rechaza: " + name, True, str(e)[:60]); return
    raise SystemExit(f"FALLA  la base aceptó: {name}")
db.commit()
CL = "INSERT INTO cost_lines(id,entry_id,category_code,amount_minor,is_refund,accrual_from,accrual_to,created_at,updated_at,hlc,device_id) VALUES(?,?,?,?,?,?,?,0,0,'0','d')"
rejects("costo negativo sin marcar reembolso", CL, ("c1", "e1", "wash", -500, 0, None, None))
rejects("prorrateo con fin anterior al inicio", CL, ("c2", "e1", "insurance", 500, 0, "2026-05-01", "2026-04-01"))
rejects("categoría inexistente", CL, ("c3", "e1", "nope", 500, 0, None, None))
rejects("fecha imposible (30 de febrero)", "INSERT INTO entries(id,vehicle_id,kind,occurred_on,created_at,updated_at,hlc,device_id) VALUES('x','v','wash','2026-02-30',0,0,'0','d')")
rejects("odómetro sin tramo", "INSERT INTO entries(id,vehicle_id,kind,occurred_on,odometer_m,created_at,updated_at,hlc,device_id) VALUES('x','v','wash','2026-02-20',5,0,0,'0','d')")
rejects("volumen cero", "INSERT INTO fuel_fills(entry_id,fill_kind,volume_ml,entered_unit) VALUES('e1','full',0,'l')")
rejects("dos tableros activos", "INSERT INTO odometer_segments(id,vehicle_id,seq,reason,started_on,start_reading_m,created_at,updated_at,hlc,device_id) VALUES('s4','v',4,'reset','2031-01-01',0,0,0,'0','d')")
rejects("plan 'manual' sin citar fuente", "INSERT INTO maintenance_plans(id,vehicle_id,procedure_id,interval_m,source_kind,created_at,updated_at,hlc,device_id) VALUES('p','v','q',3000000,'manual',0,0,'0','d')")
rejects("referencia sin fuente", "INSERT INTO reference_values(id,metric,low,high,source_ref,created_at,updated_at,hlc,device_id) VALUES('r','m',1,2,' ',0,0,'0','d')")
db.execute(CL, ("c9", "e1", "part", -5000, 1, None, None)); check("reembolso explícito aceptado", True)
DOC = "INSERT INTO vehicle_documents(id,vehicle_id,doc_type,custom_name,valid_from,expires_on,created_at,updated_at,hlc,device_id) VALUES(?,'v',?,?,?,?,0,0,'0','d')"
rejects("documento propio sin nombre", DOC, ("d1", "custom", "  ", "2026-01-15", "2027-01-14"))
rejects("documento sin ninguna fecha", DOC, ("d1", "soat", None, None, None))
rejects("documento que vence antes de empezar", DOC, ("d1", "soat", None, "2026-01-15", "2026-01-14"))
rejects("tipo de documento que no es un código", DOC, ("d1", "SOAT", None, None, "2027-01-14"))
db.execute(DOC, ("d1", "soat", None, "2026-01-15", "2027-01-14")); check("el tipo es un dato: la base no conoce países", True)
db.execute(DOC, ("d2", "itv", None, None, "2027-01-14")); check("otro país, otro código, mismo esquema", True)
MUL = "INSERT INTO vehicle_fines(id,vehicle_id,issued_on,amount_minor,status,paid_on,cost_line_id,created_at,updated_at,hlc,device_id) VALUES(?,'v',?,?,?,?,?,0,0,'0','d')"
rejects("multa pagada sin fecha de pago", MUL, ("m1", "2026-04-01", 100, "paid", None, None))
rejects("multa pendiente con dinero en cost_lines", MUL, ("m1", "2026-04-01", 100, "pending", None, "c9"))
rejects("multa pagada antes del comparendo", MUL, ("m1", "2026-04-01", 100, "paid", "2026-03-31", None))
rejects("estado de multa desconocido", MUL, ("m1", "2026-04-01", 100, "olvidada", None, None))
ADJ = "INSERT INTO attachments(id,entry_id,document_id,sha256,mime,bytes,kind,created_at,updated_at,hlc,device_id) VALUES(?,?,?,?,'image/jpeg',1,'document',0,0,'0','d')"
rejects("foto de un registro y de un documento a la vez", ADJ, ("f1", "e1", "d1", "a" * 64))
rejects("foto sin registro ni documento", ADJ, ("f1", None, None, "a" * 64))
db.execute(ADJ, ("f1", None, "d1", "a" * 64)); check("foto de un documento aceptada", True)
db.commit()

# ───────── 3. Intervalos ─────────
def add_months(d, n):
    y, m = divmod(d.month - 1 + n, 12); y += d.year; m += 1
    return date(y, m, min(d.day, calendar.monthrange(y, m)[1]))
check("suma de meses recorta al último día", add_months(date(2026, 8, 31), 6) == date(2027, 2, 28), "31-ago + 6 meses = 28-feb")

def plan_state(now_m, today, last_m, last_on, iv_m, months, lead_m, lead_d, combine="first"):
    if last_m is None and last_on is None: return "sin_base", None, None
    rem_m = None if iv_m is None else last_m + iv_m - now_m
    rem_d = None if months is None else (add_months(last_on, months) - today).days
    crit = [(r < 0, r <= l) for r, l in ((rem_m, lead_m), (rem_d, lead_d)) if r is not None]
    agg = any if combine == "first" else all
    s = "vencido" if agg(c[0] for c in crit) else "proximo" if agg(c[1] for c in crit) else "pendiente"
    return s, rem_m, rem_d
P = dict(last_m=10_000_000, last_on=date(2026, 3, 1), iv_m=3_000_000, months=6, lead_m=200_000, lead_d=15)
check("vence por fecha aunque falten km", plan_state(12_000_000, date(2026, 9, 5), **P) == ("vencido", 1_000_000, -4))
check("próximo por km", plan_state(12_850_000, date(2026, 6, 1), **P)[0] == "proximo")
check("'last' exige ambos", plan_state(12_000_000, date(2026, 9, 5), combine="last", **P)[0] == "pendiente")
check("sin base no inventa vencimiento", plan_state(1, date(2026, 1, 1), None, None, 1, 1, 0, 0)[0] == "sin_base")

# ───────── 4. Dinero: caja, prorrateo y TCO ─────────
def accrue(amount, a, b, p0, p1):
    """Parte de `amount` imputable a [p0,p1). La diferencia de acumulados evita perder centésimas."""
    n = (b - a).days
    cum = lambda x: amount * min(max((x - a).days, 0), n) // n
    return cum(p1) - cum(p0)
soat, a, b = 36_500_000, date(2026, 3, 15), date(2027, 3, 15)     # $365.000 ficticios, en centésimas
meses = [accrue(soat, a, b, date(2026, 3, 1) if i == 0 else add_months(date(2026, 3, 1), i), add_months(date(2026, 3, 1), i + 1)) for i in range(13)]
check("el prorrateo suma exactamente el total", sum(meses) == soat, f"marzo ${meses[0]/100:,.0f}, abril ${meses[1]/100:,.0f}")
check("también con importes no divisibles", sum(accrue(10_000_001, a, b, a + timedelta(i), a + timedelta(i + 1)) for i in range(365)) == 10_000_001)

def odo_at(points, d):
    """Interpolación lineal del acumulado en la medianoche con que empieza d. None fuera de rango."""
    for (d0, m0), (d1, m1) in zip(points, points[1:]):
        if d0 <= d <= d1: return m0 if d1 == d0 else m0 + (m1 - m0) * (d - d0).days / (d1 - d0).days
R = [(date(2026, 3, 24), 10_500_000), (date(2026, 4, 2), 10_705_000)]
check("km al cambio de mes por interpolación", round(odo_at(R, date(2026, 4, 1)) / 1000, 1) == 10_682.2, "10.682,2 km (estimado)")

compra, valor_hoy, gastos, km = 8_000_000, 6_200_000, 3_150_000, 9_000
check("TCO sin contar dos veces la compra", (compra - valor_hoy + gastos) / km == 550, "$550/km; sumando compra + depreciación daría $%.0f/km" % ((compra + compra - valor_hoy + gastos) / km))

def comparable(a, b, meses, hoy):
    """El periodo [a,b) recortado a hoy y con qué compararlo, `meses` atrás. En curso: los mismos días."""
    a0, b0 = add_months(a, -meses), add_months(b, -meses)
    if not a <= hoy < b - timedelta(1): return (a, b), (a0, b0)
    fin = hoy + timedelta(1)
    return (a, fin), (a0, min(a0 + (fin - a), b0))
q3, q4 = (date(2026, 7, 1), date(2026, 10, 1)), (date(2026, 10, 1), date(2027, 1, 1))
check("en curso se comparan los mismos días", comparable(*q4, 3, date(2026, 12, 21)) == ((q4[0], date(2026, 12, 22)), (q3[0], date(2026, 9, 21))), "82 días contra 82")
check("completo, entero contra entero", comparable(*q3, 3, date(2026, 12, 21)) == (q3, (date(2026, 4, 1), q3[0])) and comparable(*q4, 3, date(2026, 12, 31)) == (q4, q3))
check("marzo en curso no se sale de febrero", comparable(date(2026, 3, 1), date(2026, 4, 1), 1, date(2026, 3, 30))[1] == (date(2026, 2, 1), date(2026, 3, 1)))
ga, ka = {"fuel": 130_000, "maintenance": 90_000, "operation": 20_000}, 1_000
gb, kb = {"fuel": 195_000, "maintenance": 30_000, "operation": 45_000}, 1_500
dif = {x: ga[x] / ka - gb[x] / kb for x in ga}
pa, pb = sum(ga.values()) / ka, sum(gb.values()) / kb
check("las diferencias por grupo suman la total", (pa, pb) == (240, 180) and dif == {"fuel": 0, "maintenance": 70, "operation": -10} and sum(dif.values()) == pa - pb, f"$240/km contra $180/km: {100 * (pa / pb - 1):+.0f} %")

# ───────── 5. Anomalías ─────────
def robust(base, x, floor=0.04):
    med = st.median(base); mad = st.median(abs(v - med) for v in base)
    scale = max(1.4826 * mad, floor * med)
    return (x - med) / scale, x / med - 1
BASE = [3.20, 3.26, 3.31, 3.18, 3.25, 3.29, 3.22, 3.27]
z, dlt = robust(BASE, 3.95)
check("z robusto", z > 3.5, f"mediana {st.median(BASE):.3f} L/100 km, z={z:.1f}, Δ={dlt:+.0%}")
z0, d0 = robust([3.2] * 8, 3.3)
check("MAD=0 no dispara", z0 < 2.5, f"z={z0:.2f}, Δ={d0:+.0%}")

def mk_p(n):
    """P exacta de una cola P(S≥s) de Mann-Kendall por inversiones de permutaciones."""
    c = [1]
    for k in range(2, n + 1): c = [sum(c[max(0, i - k + 1):i + 1]) for i in range(len(c) + k - 1)]
    tot, m = sum(c), n * (n - 1) // 2
    return {m - 2 * i: sum(c[:i + 1]) / tot for i in range(len(c))}
for n in (6, 8, 10):
    s, p = min(((s, p) for s, p in mk_p(n).items() if p <= 0.02), key=lambda t: t[0])
    print(f"    Mann-Kendall n={n}: S ≥ {s} (p una cola = {p:.4f})")

from math import comb
def binom_tail(k0, e0, k1, e1):
    """P de ver ≥k1 correctivos en e1 km si la tasa fuera la misma que en e0 km."""
    n, q = k0 + k1, e1 / (e0 + e1)
    return sum(comb(n, i) * q**i * (1 - q)**(n - i) for i in range(k1, n + 1))
check("frecuencia de correctivos", round(binom_tail(2, 10_000, 4, 3_000), 3) == .028, "2 en 10.000 km y luego 4 en 3.000 km: p = 0.028")

import numpy as np
rng = np.random.default_rng(2026)
def simulate(cv, step=0.0, n=200_000, nb=8):
    """n motos con nb ventanas de base y 4 nuevas; variación normal cv; devuelve tasas de cada regla."""
    x = 1 + rng.normal(0, cv, (n, nb + 4)); x[:, nb:] *= 1 + step
    lev = []
    for k in range(4):
        b = x[:, :nb]                                    # base congelada mientras haya sospecha
        med = np.median(b, 1); sc = np.maximum(1.4826 * np.median(abs(b - med[:, None]), 1), .04 * med)
        lev.append(((x[:, nb + k] - med) / sc, x[:, nb + k] / med - 1))
    z1, d1 = lev[0]; z2, d2 = lev[1]; z3, d3 = lev[2]
    info = (z1 >= 2.5) & (d1 >= .10)
    info2 = (z2 >= 2.5) & (d2 >= .10); info3 = (z3 >= 2.5) & (d3 >= .10)
    warn = info & info2
    prio = info & info2 & info3 & ((d1 + d2 + d3) / 3 >= .20)
    ingenua = z1 >= 2.0
    return [float(v.mean()) for v in (ingenua, info, warn, prio)]
print("    Simulación (tasa por oportunidad):           z≥2 ingenua   info    advertencia  prioritaria")
SIM = {}
for lbl, cv, stp in (("variación normal 5 %", .05, 0), ("variación normal 8 %", .08, 0), ("variación normal 12 %", .12, 0),
                     ("sube 15 % de golpe (var. 5 %)", .05, .15), ("sube 25 % de golpe (var. 5 %)", .05, .25), ("sube 25 % de golpe (var. 8 %)", .08, .25)):
    SIM[lbl] = simulate(cv, stp); print(f"      {lbl:<38}" + "".join(f"{100*v:11.2f} %" for v in SIM[lbl]))
corta = simulate(.08, nb=5)
print(f"      {'base de solo 5 ventanas, var. 8 %':<38}" + "".join(f"{100*v:11.2f} %" for v in corta))
check("advertencia falsa < 1 % con variación de hasta 8 %", SIM["variación normal 8 %"][2] < .01)

# ───────── 6. Valoración para la venta ─────────
def rnd(x):
    """Redondeo a la unidad, la mitad lejos de cero (como `round` de Dart)."""
    return int(math.copysign(math.floor(abs(x) + 0.5), x))
def pct(v, q):
    """Percentil con interpolación lineal (el de NumPy por defecto)."""
    v = sorted(v); r = (len(v) - 1) * q / 100; i = math.floor(r)
    return v[-1] if i + 1 >= len(v) else v[i] + (v[i + 1] - v[i]) * (r - i)
def theil_sen(x, y):
    s = [(y[j] - y[i]) / (x[j] - x[i]) for i in range(len(x)) for j in range(i + 1, len(x)) if x[i] != x[j]]
    return pct(s, 50) if s else None
def rango_venta(comps, hoy, anio=None, km=None, ajustes=()):
    """Rango de precio pedido para la moto. None si hay menos de 3 comparables vigentes."""
    v = [c for c in comps if c["fecha"] <= hoy and (hoy - c["fecha"]).days <= 180
         and (anio is None or c["anio"] is None or abs(c["anio"] - anio) <= 2)]
    res = dict(n=len(v), vigentes=[c["id"] for c in v])
    if len(v) < 3: return res
    precios, por_km = [c["precio"] for c in v], False
    kms = [c["km_m"] for c in v]
    if km is not None and len(v) >= 8 and None not in kms and min(kms) <= km <= max(kms):
        b = theil_sen(kms, precios)
        if b is not None and b < 0:
            precios, por_km = [p + b * (km - k) for p, k in zip(precios, kms)], True
    lo, hi = (0, 100) if len(v) < 5 else (25, 75)
    bajo, alto = rnd(pct(precios, lo)), rnd(pct(precios, hi))
    return res | dict(bajo=bajo, alto=alto, por_km=por_km, baja=len(v) < 5,
                      ajustes={e: [rnd(bajo * f), rnd(alto * f)] for e, f in ajustes})
HOY_V = date(2026, 12, 21)
C = [dict(id=i, fecha=f, precio=p * 100, anio=y, km_m=None if k is None else k * 1000) for i, f, p, y, k in (
    ("c1", date(2026, 11, 30), 8_900_000, 2022, 15_200), ("c2", date(2026, 11, 2), 8_400_000, 2021, 24_800),
    ("c3", date(2026, 10, 15), 9_300_000, 2023, 12_100), ("c4", date(2026, 9, 20), 8_100_000, 2021, 31_500),
    ("c5", date(2026, 8, 28), 8_700_000, 2022, 19_000), ("c6", date(2026, 8, 1), 7_900_000, 2020, 36_000),
    ("c7", date(2026, 7, 10), 9_000_000, 2023, 16_400), ("c8", date(2026, 6, 28), 8_600_000, 2022, 22_900),
    ("c9", date(2026, 6, 20), 8_200_000, 2022, 27_300), ("c10", date(2026, 11, 20), 6_500_000, 2019, 40_000),
    ("c11", date(2026, 12, 28), 8_000_000, 2022, 20_000), ("c12", date(2026, 10, 1), 8_800_000, None, 18_000),
    ("c13", date(2026, 12, 1), 8_500_000, 2022, None))]
def de(*ids): return [c for c in C if c["id"] in ids]
AJ = (("Llanta trasera por cambiar", -0.05), ("Accesorios", 0.02))
V_CASOS = [dict(entrada=ids, anio=y, km_m=k, declarados=[list(a) for a in aj], **rango_venta(de(*ids), HOY_V, y, k, aj))
           for ids, y, k, aj in (
    (("c1", "c2"), 2022, None, ()),
    (("c1", "c2", "c3", "c10"), 2022, None, ()),
    (("c1", "c2", "c3", "c4", "c5", "c6"), 2022, None, AJ),
    (tuple(f"c{i}" for i in range(1, 13)), 2022, 21_500_000, ()),
    (tuple(f"c{i}" for i in range(1, 13)), 2022, 45_000_000, ()),
    (tuple(f"c{i}" for i in range(1, 14)), 2022, 21_500_000, ()),
    (tuple(f"c{i}" for i in range(1, 12)), None, None, ()))]
v0, v1, v2, v3, v4, v5, v6 = V_CASOS
check("con 2 comparables no hay precio", "bajo" not in v0 and v0["n"] == 2)
check("los de hace más de 180 días, futuros o de otro año no cuentan", v3["vigentes"] == ["c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8", "c12"],
      "c9 tiene 184 días, c10 es de 3 años antes, c11 es futuro; c12 no dice el año y cuenta")
check("con 3 o 4, mínimo y máximo", (v1["n"], v1["bajo"], v1["alto"], v1["baja"]) == (3, 840_000_000, 930_000_000, True), "$8.400.000 – $9.300.000, baja confianza")
check("con 5 o más, percentiles 25 y 75", (v2["bajo"], v2["alto"]) == (rnd(pct([p["precio"] for p in de("c1", "c2", "c3", "c4", "c5", "c6")], 25)), rnd(pct([p["precio"] for p in de("c1", "c2", "c3", "c4", "c5", "c6")], 75))),
      f"${v2['bajo'] / 100:,.0f} – ${v2['alto'] / 100:,.0f}")
check("los ajustes declarados van aparte", v2["ajustes"]["Llanta trasera por cambiar"] == [rnd(-0.05 * v2["bajo"]), rnd(-0.05 * v2["alto"])])
pend = theil_sen([c["km_m"] for c in de(*v3["vigentes"])], [c["precio"] for c in de(*v3["vigentes"])])
check("con 8 o más y km, se lleva cada precio al km de la moto", v3["por_km"] and pend < 0,
      f"${-pend * 1000 * 1000 / 100:,.0f} menos por cada 1.000 km; ${v3['bajo'] / 100:,.0f} – ${v3['alto'] / 100:,.0f}")
check("no se extrapola fuera de los km vistos", not v4["por_km"])
check("si a uno le falta el km, no se ajusta", v5["n"] == 10 and not v5["por_km"])
check("sin el año de la moto no se filtra por año", v6["n"] == 9 and "c10" in v6["vigentes"], "c10 entra")

# ───────── 7. Documentos y multas ─────────
def vence_propuesto(d, n):
    """Último día cubierto: el día antes del aniversario, o el último del mes si el aniversario no existe."""
    a = add_months(d, n)
    return a if a.day != d.day else a - timedelta(days=1)
check("el SOAT cubre hasta el día antes del aniversario", vence_propuesto(date(2026, 1, 15), 12) == date(2027, 1, 14))
check("desde un 29 de febrero cubre hasta el 28", vence_propuesto(date(2024, 2, 29), 12) == date(2025, 2, 28))
check("hacia un año bisiesto cubre hasta el 29", vence_propuesto(date(2027, 3, 1), 12) == date(2028, 2, 29))

def vigencia(docs, hoy, margen=30):
    """Manda la última renovación que ya empezó; una futura solo alarga si llega sin hueco."""
    docs = sorted([(d, v) for d, v in docs if v is not None], key=lambda r: (r[0] or r[1], r[1]))
    if not docs: return ("sinBase", None, None, None)
    empezados = [i for i, (d, _) in enumerate(docs) if d is None or d <= hoy]
    if not empezados: return ("vencido", None, None, docs[0][0])
    j = empezados[-1] + 1; vence = docs[j - 1][1]
    while j < len(docs) and docs[j][0] <= vence + timedelta(days=1): vence = docs[j][1]; j += 1
    dias = (vence - hoy).days
    if dias < 0: return ("vencido", vence, dias, docs[j][0] if j < len(docs) else None)
    return ("proximo" if dias <= margen else "vigente", vence, dias, None)
D = date
SA, SB = (D(2025, 1, 15), D(2026, 1, 14)), (D(2026, 1, 15), D(2027, 1, 14))
VIG = [(hoy, m, docs) for hoy, m, docs in (
    (D(2026, 6, 1), 30, [SA, SB]),                                   # la renovación manda
    (D(2026, 12, 15), 30, [SB]), (D(2026, 12, 14), 30, [SB]),         # justo en el margen y un día antes
    (D(2026, 12, 14), 45, [SB]),                                      # margen configurable
    (D(2027, 1, 14), 30, [SB]), (D(2027, 1, 15), 30, [SB]),           # vence hoy; venció ayer
    (D(2026, 6, 1), 30, []), (D(2026, 6, 1), 30, [(D(2026, 1, 1), None)]),  # sin base
    (D(2025, 12, 20), 30, [SA, SB]),                                  # renovada antes de tiempo, sin hueco
    (D(2025, 12, 21), 30, [(D(2025, 1, 15), D(2025, 12, 1)), SB]),    # con hueco: hoy está vencido
    (D(2025, 12, 21), 30, [SB]),                                      # la primera aún no empieza
    (D(2026, 6, 1), 30, [(D(2025, 1, 15), D(2027, 12, 31)), SB]),     # una anterior no cuenta aunque diga más
    (D(2026, 6, 1), 30, [(D(2023, 5, 2), D(2024, 5, 1)), (D(2024, 5, 2), D(2025, 5, 1)), (D(2025, 5, 2), D(2026, 5, 1))]),
    (D(2025, 2, 28), 30, [(D(2024, 2, 29), D(2025, 2, 28))]), (D(2025, 3, 1), 30, [(D(2024, 2, 29), D(2025, 2, 28))]),
    (D(2024, 2, 29), 30, [(None, D(2024, 3, 30))]),                   # cuenta el 29 de febrero
    (D(2026, 6, 1), 30, [(None, D(2026, 7, 1))]))]
check("la renovación vigente manda sobre las vencidas", vigencia([SA, SB], D(2026, 6, 1)) == ("vigente", D(2027, 1, 14), 227, None))
check("vence hoy: próximo, 0 días", vigencia([SB], D(2027, 1, 14))[:3] == ("proximo", D(2027, 1, 14), 0))
check("renovar antes de tiempo alarga la cobertura", vigencia([SA, SB], D(2025, 12, 20))[1] == D(2027, 1, 14))
check("un hueco antes de la nueva deja hoy vencido", vigencia([(D(2025, 1, 15), D(2025, 12, 1)), SB], D(2025, 12, 21)) == ("vencido", D(2025, 12, 1), -20, D(2026, 1, 15)))
check("sin fecha de vencimiento no hay base", vigencia([(D(2026, 1, 1), None)], D(2026, 6, 1))[0] == "sinBase")

def resumir_multas(ms):
    pend = [v for e, v in ms if e == "pendiente"]
    return dict(registradas=len(ms), pendientes=len(pend), total_pendiente=sum(v for v in pend if v is not None),
                sin_valor=sum(v is None for v in pend), impugnadas=sum(e == "impugnada" for e, _ in ms))
MULTAS = [("pendiente", 60_427_500), ("pagada", 30_000_000), ("anulada", 120_000_000), ("impugnada", 60_427_500), ("pendiente", None), ("pendiente", 21_150_000)]
RM = resumir_multas(MULTAS)
check("lo pagado, anulado o impugnado no se debe", RM["total_pendiente"] == 81_577_500 and RM["pendientes"] == 3, f"${RM['total_pendiente'] / 100:,.0f} en {RM['pendientes']} pendientes")

# ───────── Vectores compartidos ─────────
(HERE / "vectores.json").write_text(json.dumps({
    "nota": "Datos ficticios de prueba. No representan consumos reales de ninguna moto.",
    "combustible": {"tanque_ml": 12000, "tanqueadas": F, "ventanas": W, "cola": tail, "promedio_km_gal": round(prom, 4)},
    "prorrateo": {"importe_minor": soat, "desde": str(a), "hasta": str(b), "meses_desde": "2026-03", "partes_minor": meses},
    "anomalia": {"base_l100": BASE, "observado": 3.95, "z": round(z, 4), "delta": round(dlt, 4)},
    "odometro": {
        "tramos": [dict(id="s1", seq=1, inicio_m=10_000_000, fin_m=10_560_000, apertura_m=10_000_000, salto_m=0, salto="none"),
                   dict(id="s2", seq=2, inicio_m=0, fin_m=99_990_000, apertura_m=None, salto_m=0, salto="none"),
                   dict(id="s3", seq=3, inicio_m=0, fin_m=None, apertura_m=None, salto_m=10_000, salto="estimated")],
        "lecturas": [dict(tramo="s1", lectura_m=10_500_000, total_m=T["e1"]), dict(tramo="s2", lectura_m=145_000, total_m=T["e2"]),
                     dict(tramo="s3", lectura_m=5_000, total_m=T["e3"])],
        "interpolacion": {"puntos": [[str(d), m] for d, m in R], "fecha": "2026-04-01", "total_m": round(odo_at(R, date(2026, 4, 1)), 4)}},
    "intervalos": {
        "plan": {"intervalo_m": P["iv_m"], "meses": P["months"], "aviso_m": P["lead_m"], "aviso_dias": P["lead_d"]},
        "ultima": {"total_m": P["last_m"], "fecha": str(P["last_on"])},
        "casos": [dict(total_m=m, hoy=str(h), combinar=c, **dict(zip(("estado", "restante_m", "restante_dias"), plan_state(m, h, combine=c, **P))))
                  for m, h in ((10_500_000, date(2026, 4, 1)), (12_850_000, date(2026, 6, 1)), (12_800_000, date(2026, 6, 1)), (13_000_000, date(2026, 6, 1)),
                               (13_000_001, date(2026, 6, 1)), (12_000_000, date(2026, 9, 1)), (12_000_000, date(2026, 9, 2)), (13_100_000, date(2026, 9, 5)))
                  for c in ("first", "last")],
        "meses": [[str(d), n, str(add_months(d, n))] for d, n in ((date(2026, 8, 31), 6), (date(2024, 2, 29), 12), (date(2026, 1, 31), 1), (date(2026, 11, 15), 14))]},
    "estadistica": {
        "mann_kendall_p": [[n, s, round(mk_p(n)[s], 10)] for n, s in ((6, 13), (8, 16), (8, 18), (10, 25))],
        "binomial": [[k0, e0, k1, e1, round(binom_tail(k0, e0, k1, e1), 10)] for k0, e0, k1, e1 in ((2, 10_000, 4, 3_000), (0, 10_000, 3, 3_000), (5, 10_000, 3, 3_000))]},
    "tco": {"compra": compra, "valor_actual": valor_hoy, "gastos": gastos, "km": km, "por_km": (compra - valor_hoy + gastos) / km},
    "comparacion": {
        "periodos": [dict(desde=str(p[0]), hasta=str(p[1]), meses=m, hoy=str(h), actual=[str(x) for x in comparable(*p, m, h)[0]], anterior=[str(x) for x in comparable(*p, m, h)[1]])
                     for p, m, h in ((q4, 3, date(2026, 12, 21)), (q4, 3, date(2026, 12, 31)), (q3, 3, date(2026, 12, 21)), (q4, 12, date(2026, 10, 1)),
                                     ((date(2026, 3, 1), date(2026, 4, 1)), 1, date(2026, 3, 30)), ((date(2024, 1, 1), date(2025, 1, 1)), 12, date(2024, 3, 1)))],
        "costos": {"a": ga, "km_a": ka, "b": gb, "km_b": kb, "diferencias": dif, "delta": pa / pb - 1}},
    "valoracion": {"hoy": str(HOY_V), "comparables": [c | dict(fecha=str(c["fecha"])) for c in C], "casos": V_CASOS},
    "documentos": {
        "propuestos": [[str(d), n, str(vence_propuesto(d, n))] for d, n in ((D(2026, 1, 15), 12), (D(2024, 2, 29), 12), (D(2027, 3, 1), 12), (D(2026, 1, 31), 1), (D(2026, 8, 31), 6))],
        "casos": [dict(hoy=str(h), margen=m, renovaciones=[[d and str(d), v and str(v)] for d, v in docs],
                       **dict(zip(("estado", "vence", "dias", "empieza"), (x if not isinstance(x, date) else str(x) for x in vigencia(docs, h, m)))))
                  for h, m, docs in VIG],
        "multas": {"multas": [list(x) for x in MULTAS], "resumen": RM}},
}, ensure_ascii=False, indent=1) + "\n")
print(f"\n{OK} comprobaciones superadas; vectores.json escrito")
