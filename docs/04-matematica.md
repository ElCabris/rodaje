# 4. Especificación matemática

Las fórmulas y los ejemplos están implementados en [`verificar_spec.py`](verificacion/verificar_spec.py). El motor en Dart deberá reproducir [`vectores.json`](verificacion/vectores.json). Los ejemplos usan datos ficticios.

Notación: `T` es la distancia real acumulada (no la lectura del tablero) y `V` el volumen.

## 4.1 Consumo

### Ventana entre llenados completos

Al llenar el tanque, lo que entra repone lo gastado desde el llenado anterior. Entre dos llenados consecutivos `i` y `j`:

```
distancia = T_j − T_i
volumen   = Σ V de todas las tanqueadas posteriores a i, hasta j inclusive
km/gal    = distancia / volumen        L/100 km = 100 · litros / km
```

El volumen de `i` no cuenta: ese combustible llena el punto de partida.

| Registro | Total (km) | Tipo | Galones | Resultado |
|---|---|---|---|---|
| T1 | 10.000 | completa | 2,100 | Ancla; aún no hay cifra |
| T2 | 10.120 | parcial | 1,000 | Se acumula |
| T3 | 10.290 | completa | 1,500 | 290 km / 2,500 gal = **116,0 km/gal** (30,6 km/L) |
| T4 | 10.500 | completa | 1,800 | 210 / 1,800 = **116,7 km/gal** |
| T5 | 10.705 | completa | 1,800 | 205 / 1,800 = **113,9 km/gal**, con cambio de tablero en medio |
| T6 | 10.890 | completa | 1,100 | Inválida: el usuario marcó que olvidó una tanqueada |
| T7 | 10.990 | parcial | 1,000 | Abierta: «se sabrá al próximo tanque lleno» |

### Calidad

| Calidad | Condición | Uso |
|---|---|---|
| `definitiva` | Cerrada, ≥ 80 km y ≥ 25 % del tanque | Promedios, alertas, comparaciones |
| `baja` | Cerrada, pero corta o con un salto de odómetro estimado | Se dibuja en gris; no entra en promedios |
| `estimada` | Abierta, con nivel de tanque declarado por el usuario | Se muestra con «≈»; no entra en promedios |
| `invalida` | Falta una tanqueada, salto desconocido o distancia ≤ 0 | Sin cifra; se explica el motivo |

El mínimo de volumen existe porque «lleno» no es un punto exacto. Si el nivel varía ±0,2 L en cada extremo (supuesto ajustable), el error relativo es `√2 · 0,2 / V`: ±18,9 % con 1,5 L, ±9,4 % con 3 L y ±4,7 % con 6 L.

Un llenado **sin odómetro** no puede cerrar la ventana, pero su volumen se acumula en ella.

### Promedio, autonomía y comparación

- **Promedio** = Σ distancia / Σ volumen de las ventanas definitivas. Nunca el promedio de los rendimientos: 100 km con 1 gal y 300 km con 2 gal son 133,3 km/gal, no 125. En el ejemplo: 705 km / 6,1 gal = 115,6 km/gal.
- **Autonomía** = promedio × capacidad, y aparte hasta la reserva. Con 12 L y 2 L de reserva: 366 km y 305 km. Con cinco ventanas o más se añade el peor caso (percentil 20).
- **Rango de referencia**, en este orden: (1) historial de la propia moto, con ≥ 5 ventanas; (2) valor del manual o de un paquete con fuente citada; (3) ninguno, y se dice así. No se incluyen rangos «típicos por cilindraje» sin fuente.

## 4.2 Distancia por periodo

Rara vez hay una lectura justo a medianoche del día 1. Se interpola linealmente entre las lecturas vecinas y se marca como estimado. Con 10.500 km el 24 de marzo y 10.705 km el 2 de abril, el 1 de abril empieza en 10.682,2 km.

No se extrapola: si el periodo empieza antes de la primera lectura o termina después de la última, se recorta y se indica «periodo parcial». Los costos se recortan igual, para no dividir gastos de un mes entre km de una semana.

`km/día` = distancia de los últimos 60 días / días cubiertos, con al menos 14 días y 2 lecturas.

## 4.3 Costos

**Caja** suma lo pagado en la fecha de pago. **Costo causado** reparte cada línea en el tiempo o la distancia que cubre.

```
por tiempo:     acum(d) = ⌊ importe · días(desde → d) / días totales ⌋
                parte del periodo = acum(fin) − acum(inicio)
por distancia:  importe · km del periodo dentro de la vida útil / vida útil
```

La resta de acumulados garantiza que las partes sumen el importe exacto. Un seguro de $365.000 del 15 de marzo al 15 de marzo siguiente causa $17.000 en marzo y $30.000 en abril. Si una pieza se reemplaza antes de agotar su vida prevista, el saldo se causa ese día.

| Indicador | Fórmula |
|---|---|
| Costo operativo por km | Σ (`fuel` + `maintenance` + `operation`) / km del periodo |
| Combustible por km | Costo de las ventanas definitivas / su distancia |
| Mantenimiento por km | Σ `maintenance` / km del periodo |
| TCO por km | [(compra − valor actual o de venta) + Σ de todas las líneas] / km desde la compra |

- **El combustible por km usa ventanas, no el mes.** Tanquear el día 31 cargaría a ese mes gasolina que se rueda en el siguiente. La versión de caja también se muestra, rotulada.
- **El TCO no suma compra y depreciación.** La depreciación *es* compra menos valor actual; sumar ambas cuenta la moto dos veces. Con compra de $8,0 M, valor de $6,2 M, gastos de $3,15 M y 9.000 km, el resultado es $550/km. El cálculo duplicado daría $1.439/km.
- **El valor actual** lo declara el usuario o sale de la valoración (4.6). Sin él, el TCO se muestra «sin depreciación», y se cuenta desde el primer registro.
- **Los km desde la compra** salen del odómetro que marcaba ese día o, si la compra cae dentro del historial, de sus lecturas. Sin ninguno de los dos se muestra el total pero no el TCO por km: dividir la depreciación de años entre los km de unos meses daría una cifra falsa.
- **Un periodo con menos de 100 km** no muestra costo por km.
- Los filtros por categoría y por `recurrente` / `extraordinario` se aplican antes de sumar. El indicador siempre nombra lo excluido.

### Comparar periodos

Se compara el **costo por km**, no el total: un periodo en el que se rodó el doble gasta más sin ser más caro.

```
periodo en curso:  [inicio, hoy + 1)  contra los mismos días desde el inicio del anterior
periodo completo:  entero contra entero
Δ = A / B − 1
por grupo:         a_g / km_A − b_g / km_B
```

- El anterior es el trimestre (o mes, o año) que va justo antes, o el mismo del año pasado.
- Las diferencias por grupo suman exactamente la diferencia total, así que dicen de dónde sale. Ejemplo: $240/km contra $180/km es +33 %, con mantenimiento +$70, operación −$10 y combustible igual.
- Los dos lados usan los mismos filtros y la misma base. Si alguno no tiene cifra, no hay comparación y se dice por qué.
- Es la diferencia entre dos periodos, no una tendencia: con dos valores no se puede afirmar que algo mejora o empeora.

**Proyección mensual** = mediana de los últimos 6 meses de gasto recurrente + mantenimientos previstos en ese mes (a su último costo propio) + vencimientos anuales. Se muestra como rango P25–P75 y exige 3 meses completos; con menos de 6 se marca como de baja confianza.

## 4.4 Intervalos de mantenimiento

```
km restantes   = T_última + intervalo_km − T_actual
fecha límite   = fecha_última + intervalo  (31 ago + 6 meses = 28 feb)
fecha prevista = la menor entre la fecha límite y fecha de la última lectura + km restantes / (km/día)
```

| Estado | Regla «el que ocurra primero» |
|---|---|
| `vencido` | Algún criterio por debajo de cero |
| `próximo` | Algún criterio dentro de su margen de aviso (200 km / 15 días) |
| `pendiente` | Todos fuera del margen |
| `sin base` | Nunca se registró ni se declaró la última vez |

Con la regla `last` los criterios deben cumplirse todos. `sin base` se añade a los tres estados pedidos porque sin punto de partida cualquier vencimiento sería inventado; la app pregunta «¿cuándo se hizo por última vez?».

- **Reprogramación:** cuenta desde lo realizado, no desde lo planeado. Inspeccionar no reinicia el plan de *reemplazar*, porque son procedimientos distintos.
- **Avisos por km:** el teléfono no conoce el odómetro. Se notifica al entrar en el margen, en la **fecha prevista** y, si sigue vencido, cada semana. Si pasan 14 días sin lecturas, se pide actualizar el kilometraje.
- **La proyección parte de la última lectura**, no de hoy: si no, cada día sin lecturas la aplazaría un día. Nunca da una fecha pasada, porque sin el odómetro no se puede afirmar que ya venció.
- **Margen en intervalos cortos:** como mucho, la cuarta parte del intervalo. Con 15 días de margen, algo semanal estaría siempre «próximo».
- **Valores por defecto:** la lista de procedimientos viene incluida; las cifras, solo con fuente citada. Si no hay paquete para el modelo, la app pide copiarlas del manual.

## 4.5 Anomalías

Se trabaja en L/100 km, donde subir es empeorar. Solo entran ventanas definitivas.

**Línea base:** las últimas 8 ventanas anteriores a la sospecha. Se congela mientras la sospecha siga abierta, para que el problema no se vuelva «normal». Excluye las anomalías confirmadas e incluye las descartadas por el usuario.

```
escala = máx(1,4826 · MAD, 4 % de la mediana)
z = (x − mediana) / escala          Δ = x / mediana − 1
```

El piso del 4 % evita que una base muy uniforme convierta una diferencia trivial en alerta. Ejemplo: mediana 3,255 y observado 3,95 L/100 km dan z = 5,3 y Δ = +21 %.

| Regla | Informativo | Advertencia | Atención prioritaria |
|---|---|---|---|
| **Pico de consumo** | z ≥ 2,5 y Δ ≥ 10 % | Dos ventanas seguidas | Tres seguidas con Δ medio ≥ 20 % |
| **Aumento progresivo** (Mann-Kendall, 8 ventanas, S ≥ 18, p = 0,016) | Subida Theil-Sen ≥ 8 % | ≥ 15 % | — |
| **Pieza reincidente** (misma pieza y posición) | Duró < 50 % de su intervalo o de su mediana | Dos veces seguidas | Igual, si es de seguridad |
| **Correctivos frecuentes** (binomial condicional por km, ≥ 3 recientes) | p ≤ 0,05 | p ≤ 0,01 | — |
| **Mantenimiento omitido** | Vencido | > 10 % del intervalo | > 25 %, si es de seguridad |
| **Gasto mensual alto** (≥ 6 meses de base, costo causado, sin extraordinarios) | z ≥ 2,5 y Δ ≥ 25 % | — | — |

De seguridad: frenos, llantas, dirección, rodamientos y transmisión final.

**Detalles que fijan el resultado:**
- Una racha de consumo se cierra con la primera ventana normal; sus ventanas vuelven a la base salvo que se hayan confirmado.
- La alerta se identifica por la regla y la primera ventana de la racha: al agravarse sube de nivel, no se duplica.
- Correctivos: se comparan los últimos 3.000 km con los 10.000 km anteriores. Con menos de 3.000 km previos no se evalúa.
- Pieza reincidente: sin intervalo en el plan se usa la mediana de sus duraciones previas, con al menos dos.

Ejemplo de correctivos: 2 en 10.000 km y luego 4 en 3.000 km dan p = 0,028, nivel informativo.

### Cuánto se equivoca la regla de consumo

Simulación de 200.000 casos por fila, con variación normal e independiente entre ventanas. La tasa es por cada oportunidad de disparo.

| Escenario | Regla ingenua z ≥ 2 | Informativo | Advertencia | Prioritaria |
|---|---|---|---|---|
| Nada cambia, variación 5 % | 4,71 % | 2,04 % | 0,12 % | 0,00 % |
| Nada cambia, variación 8 % | 7,56 % | 4,39 % | 0,65 % | 0,01 % |
| Nada cambia, variación 12 % | 8,27 % | 5,17 % | 0,92 % | 0,16 % |
| Nada cambia, variación 8 %, base de solo 5 | 10,11 % | 6,62 % | 1,41 % | 0,08 % |
| Sube 15 % (variación 5 %) | 77,98 % | 65,79 % | 48,08 % | 9,51 % |
| Sube 25 % (variación 5 %) | 98,09 % | 95,28 % | 91,52 % | 80,81 % |
| Sube 25 % (variación 8 %) | 81,35 % | 71,49 % | 56,15 % | 43,50 % |

De ahí salen tres decisiones:
- El nivel informativo aparece en el gráfico, pero **no envía notificación**.
- Con 5 a 7 ventanas de base, el nivel máximo es informativo; con menos de 5, no se evalúa.
- Una subida del 15 % puede tardar en detectarse; de eso se encarga la regla de aumento progresivo.

**Límite de la simulación:** la variación real no es independiente (una semana de lluvia afecta varias ventanas seguidas), así que las tasas reales de advertencia falsa pueden ser mayores. Los umbrales se revisan con datos reales donados y anonimizados.

### Qué muestra cada alerta

Comportamiento detectado, registros que lo sustentan (enlazados), causas posibles, componentes a inspeccionar y acciones preventivas. Las causas se listan sin orden de probabilidad, porque no hay datos para estimarla. Texto fijo: «Es una diferencia estadística, no un diagnóstico».

El usuario puede **confirmar**, **descartar** o **marcar como resuelta**. Tráfico, montaña, clima y carga solo explican un consumo; para las demás reglas quedan «registro errado» u «otra razón». Al editar un registro citado, la alerta se recalcula o pasa a `obsolete`.

### Cómo se guardan las alertas

Siempre se recalculan con los datos de ahora. Se guardan (`anomalies`, y sus registros en `anomaly_evidence`) para no olvidar lo que dijo el usuario, con la firma de cada registro citado: la distancia y el volumen de un tanque, o la fecha y los km de los demás.

| Estado | Si se vuelve a detectar | Si deja de detectarse |
|---|---|---|
| `new` | Se actualiza | `obsolete` |
| `confirmed` | Sigue igual | Sigue igual, como «ya no se cumple» |
| `dismissed` | Vuelve a `new` solo si sube de nivel | Sigue igual |
| `resolved` | Vuelve a `new` si sube de nivel o aparece en registros nuevos | Sigue igual |
| `obsolete` | Vuelve a `new` | — |

- Lo que el usuario revisó y ya no se detecta pasa a `obsolete` solo si cambió o se borró un registro que cita.
- Se guarda de nuevo cuando cambian el nivel, la versión de la regla, los registros citados o sus firmas. Los valores del cálculo no cuentan: un mantenimiento vencido cambiaría cada día. La pantalla muestra los de hoy.
- Solo los picos de consumo deciden la línea base: confirmada o resuelta la saca, descartada la deja. Confirmar una tendencia no vuelve anómalos sus ocho tanques.
- El identificador sale de la moto y la huella (UUIDv5), para que dos teléfonos que detectan lo mismo no la dupliquen.
- **Pieza reincidente** cuenta los trabajos de reemplazar, con el intervalo de su plan, y los repuestos por unidad. No cuenta los fluidos (aceites, refrigerante, líquido de frenos) ni lo que se anota en ml o g. La misma pieza dos veces en un registro cuenta una, y una llanta sin posición no se evalúa. Si la misma pieza se anotó como trabajo y como repuesto, queda una sola alerta.
- **Gasto mensual** suma lo recurrente de los meses completos desde el primer registro, en costo causado.
- En Inicio solo aparecen las nuevas de advertencia o prioritarias, menos los mantenimientos vencidos, que tienen su tarjeta. Todas se ven en *Análisis → Alertas*. No se notifican: aparecen al anotar, con la app abierta.

## 4.6 Valoración para la venta

| Comparables (≤ 180 días, mismo modelo, ±2 años) | Resultado |
|---|---|
| 0 a 2 | «Datos insuficientes»; no se da precio |
| 3 o 4 | Mínimo–máximo, baja confianza |
| 5 o más | Percentiles 25–75 |
| 8 o más, con kilometraje | Se añade el ajuste por km (pendiente Theil-Sen), solo si el precio baja con los km y la moto está dentro del rango de km observado |

- **Vigentes**: vistos hace 180 días o menos, nunca en una fecha futura. Un comparable sin año cuenta, y si la moto no tiene año no se filtra por año.
- **Percentiles** con interpolación lineal, como en el resto de este documento. Los extremos se redondean a la unidad de la moneda guardada.
- **Ajuste por km**: exige que todos los vigentes digan su kilometraje. Con la pendiente *b* de Theil-Sen (precio contra metros), cada precio se lleva a los km de la moto: *pᵢ + b · (km_moto − kmᵢ)*. El rango sale de esos precios llevados. Si un solo comparable no dice sus km, no se ajusta nada.
- **Ajustes declarados**: cada porcentaje se aplica a cada extremo y se muestra en su renglón.

Ejemplo ficticio, del verificador: con nueve vigentes de $7.900.000 a $9.300.000, una moto de 2022 con 21.500 km y una pendiente de −$54.779 por cada 1.000 km, el rango es $8.580.770 – $8.694.292. Con la misma moto en 45.000 km, fuera de lo visto, no se ajusta: $8.400.000 – $8.900.000.

El usuario registra cada comparable con precio, fecha y fuente. Los ajustes por estado, accesorios o reparaciones pendientes son porcentajes que él declara, y aparecen como renglones separados. Los anuncios son precios **pedidos**, no pagados, y el informe lo advierte.

El informe muestra en bloques distintos el **valor comercial estimado** y el **dinero invertido**. La inversión no eleva el rango por sí sola.

## 4.7 Vigencia de documentos y multas

Los documentos periódicos (en Colombia, SOAT y tecnomecánica) son datos del `PerfilRegional`: código, nombre, categoría de su pago y duración típica. El motor solo sabe de fechas.

| Días hasta el vencimiento | Estado |
|---|---|
| Más que el margen (30 por defecto) | Vigente |
| Del margen a 0 (vence hoy) | Próximo |
| Negativo | Vencido |
| Ningún documento con fecha de vencimiento | Sin base |

- **Fechas civiles.** El vencimiento es el último día que cubre, incluido, en la fecha local del teléfono. «Vence hoy» todavía cubre: 0 días, próximo.
- **Vencimiento propuesto.** Es el día antes del aniversario: un SOAT desde el 15 de enero cubre hasta el 14 de enero siguiente. Si el aniversario no existe, como el 29 de febrero de 2025, cubre hasta el último día del mes. El formulario lo propone y el usuario copia el del documento.
- **Renovaciones.** Manda la última renovación que ya empezó: una anterior no cuenta, aunque por un error diga que vence después. Una renovación que empieza más adelante alarga la cobertura solo si llega sin hueco. Si deja uno, hoy está vencido y se muestra cuándo empieza la nueva.
- **Multas.** Pendientes son solo las que están en estado pendiente; su total suma el valor nominal y avisa cuántas no lo dicen. Una impugnada se cuenta aparte, y una anulada no suma. Lo pagado está en `cost_lines` (categoría `fine`) y no se vuelve a sumar aquí.

Ejemplo ficticio, del verificador: con un SOAT del 15 de enero de 2025 al 14 de enero de 2026 y su renovación hasta el 14 de enero de 2027, el 1 de junio de 2026 está vigente con 227 días. Si el anterior hubiera vencido el 1 de diciembre de 2025, el 21 de diciembre estaría vencido hace 20 días, con la renovación por empezar el 15 de enero.
