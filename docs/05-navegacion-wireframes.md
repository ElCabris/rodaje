# 5. Navegación y wireframes

Los datos de los wireframes son ficticios. Fijan contenido y jerarquía, no el estilo visual.

## Mapa

```mermaid
flowchart LR
  I[Inicio] --- H[Historial] --- M((Registrar)) --- N[Análisis] --- G[Moto]
  M --> T[Tanqueada]
  M --> E[Gasto o lavada]
  M --> S[Mantenimiento]
  M --> O[Solo odómetro]
  M --> F[Falla]
  I --> AL[Detalle de alerta]
  I --> PL[Planificador]
  H --> DR[Detalle y edición]
  N --> CK[Costo por km y TCO]
  N --> CO[Consumo]
  N --> AL
  G --> FT[Ficha técnica]
  G --> PL
  G --> CT[Cambio de tablero]
  G --> IV[Informe de venta]
  G --> CF[Ajustes y respaldo]
  G --> TP[Consejos]
```

Barra inferior de cinco posiciones, con **Registrar** en el centro. **Análisis** reúne alertas, costo por km, consumo y costo total de propiedad. La moto activa se cambia desde el encabezado de cualquier pantalla. Tocar una notificación abre directamente el plan o la alerta.

## Primer uso

1. Nombre, marca, modelo y odómetro actual. Nada más es obligatorio.
2. «¿Recuerdas tu último cambio de aceite?» Se puede omitir; queda `sin base`.
3. Inicio, con una sola acción: *Registra tu primera tanqueada*.

## Inicio

```
┌────────────────────────────────────┐
│ ▾ La Negra                      ⚙  │
│ 10.990 km      actualizado hoy     │
├────────────────────────────────────┤
│ ⚠ ADVERTENCIA                      │
│ Lubricar cadena: vencido hace      │
│ 120 km (intervalo de 500 km)     › │
├────────────────────────────────────┤
│ PRÓXIMO MANTENIMIENTO              │
│ Cambio de aceite         [próximo] │
│ faltan 150 km · hacia el 28 abr  › │
├─────────────────┬──────────────────┤
│ CONSUMO         │ ESTE MES         │
│ 115,6 km/gal    │ $ 186.400        │
│ 3 tanques       │ caja             │
├─────────────────┼──────────────────┤
│ COSTO POR KM    │ ACUMULADO        │
│ $ 212           │ $ 1.948.000      │
│ operativo · mes │ desde mar 2026   │
├─────────────────┴──────────────────┤
│ Último servicio: 8 feb · 9.140 km  │
│ Registros: 1 por revisar         › │
├────────────────────────────────────┤
│ Inicio Historial (+) Análisis Moto │
└────────────────────────────────────┘
```

Las alertas aparecen solo si existen. Cada tarjeta indica su muestra o su periodo. Una tarjeta sin datos suficientes dice qué falta: «Te falta 1 tanque lleno para calcular el consumo».

## Tanqueada rápida

```
┌────────────────────────────────────┐
│ ✕  Tanqueada            hoy 18:42  │
├────────────────────────────────────┤
│ Odómetro                           │
│ [ 11.185              ] km         │
│ +195 km desde la última            │
│                                    │
│ Pagaste            Precio          │
│ [ $ 28.000    ]    [ $ 16.000 ]/gal│
│ Cantidad                           │
│ [ 1,750       ] gal   calculado ↻  │
│                                    │
│ ¿Llenaste el tanque?               │
│ (●) Sí, lleno       ( ) Parcial    │
│ [ ] Olvidé registrar una anterior  │
│                                    │
│ ▸ Más: estación, nota, foto        │
├────────────────────────────────────┤
│ [            Guardar             ] │
└────────────────────────────────────┘
```

- Se escriben dos de los tres valores (total, precio, cantidad) y la app calcula el tercero.
- El precio se propone a partir de la tanqueada anterior. El teclado es numérico y el foco empieza en el odómetro.
- Meta de uso: tres campos y guardar, en menos de 15 segundos. Al guardar se muestra el resultado de la ventana, con opción de deshacer.

## Consumo

```
┌────────────────────────────────────┐
│ ‹ Consumo          km/gal ▾  6 m ▾ │
│ 115,6 km/gal      autonomía 366 km │
│ 3 tanques válidos      reserva 305 │
│ 120┤        ●                      │
│ 115┤  ●           ●                │
│ 110┤                    ○          │
│    └──mar───────abr────────may──   │
│ ● definitivo  ○ baja confianza     │
├────────────────────────────────────┤
│ 10 abr   ✕ Sin cálculo             │
│          olvidaste una tanqueada › │
│ 2 abr    113,9 km/gal    205 km  › │
│ 24 mar   116,7 km/gal    210 km  › │
│ 15 mar   116,0 km/gal    290 km  › │
└────────────────────────────────────┘
```

Tocar una fila muestra la operación completa: registros sumados, distancia y división.

## Planificador

```
┌────────────────────────────────────┐
│ ‹ Mantenimientos               (+) │
│ VENCIDO                            │
│ ● Lubricar cadena                  │
│   hace 120 km          [Ya lo hice]│
│ PRÓXIMO                            │
│ ◐ Cambio de aceite                 │
│   150 km · hacia el 28 abr  [Hecho]│
│ PENDIENTE                          │
│ ○ Filtro de aire          2.400 km │
│ SIN BASE                           │
│ ? Bujía     ¿Cuándo fue la última? │
└────────────────────────────────────┘
```

«Ya lo hice» abre la intervención prellenada. Guardarla reprograma el plan.

## Detalle de alerta

```
┌────────────────────────────────────┐
│ ‹ Consumo por encima   ADVERTENCIA │
│ 1 QUÉ SE DETECTÓ                   │
│ 3,95 L/100 km; lo habitual en tu   │
│ moto es 3,26 (+21 %), dos tanques  │
│ seguidos.                          │
│ 2 REGISTROS                        │
│ 12 may · 19 may          base: 8 › │
│ 3 CAUSAS POSIBLES                  │
│ Presión baja, filtro de aire sucio,│
│ freno que roza, tráfico o carga    │
│ 4 QUÉ INSPECCIONAR                 │
│ Llantas · filtro · frenos · cadena │
│ 5 QUÉ HACER                        │
│ Mide la presión en frío      [Ver] │
│                                    │
│ Es una diferencia estadística,     │
│ no un diagnóstico.                 │
├────────────────────────────────────┤
│ [Es real]  [Hay una razón]  [Listo]│
└────────────────────────────────────┘
```

Cada registro abre su corrección. Las tres acciones cambian el estado y se pueden deshacer; «Hay una razón» pregunta cuál. Una alerta obsoleta no tiene acciones.

## Consejos

```
┌────────────────────────────────────┐
│ ‹ Consejos                         │
│ ¿CÓMO USAS LA MOTO?                │
│ (Ciudad) (Lluvia ✓) (Destapado) …  │
│ Lubricar la cadena               ˅ │
│ Porque tu moto tiene cadena        │
│ Con lluvia                       ˅ │
│ Porque la usas: lluvia             │
│ Presión de las llantas           ˅ │
│ Para todas las motos               │
│                                    │
│ Son consejos generales. Si el      │
│ manual de tu moto dice otra cosa,  │
│ manda el manual.                   │
└────────────────────────────────────┘
```

Si la ficha no dice la transmisión o la alimentación, se pide en vez de suponerla.

## Costo por km

```
┌────────────────────────────────────┐
│ ‹ Costo por km     Trimestre ▾     │
│ ( Caja )  (● Causado )             │
│ $ 212 /km operativo                │
│ 1.940 km · 23 registros            │
│ Combustible  ████████████   $ 138  │
│ Mantenim.    ████           $ 52   │
│ Operación    ██             $ 22   │
│ ─────────────────────────────────  │
│ Propiedad (fuera del operativo)    │
│ SOAT, impuestos, accesorios  $ 61  │
│ [✓]Combust. [✓]Taller [ ]Accesorios│
│ [✓]Recurrentes  [ ]Extraordinarios │
│ Comparar con: trimestre anterior › │
│ Ver costo total de propiedad     › │
└────────────────────────────────────┘
```

## Cambio de tablero

```
┌────────────────────────────────────┐
│ ‹ Cambié el tablero          1 / 2 │
│ Fecha del cambio   [ 28 mar 2026 ] │
│ Última lectura del tablero viejo   │
│ [ 10.560              ] km         │
│ Lectura inicial del nuevo          │
│ [ 0                   ] km         │
│ ¿Rodaste sin tablero?              │
│ (●) No   ( ) Unos [    ] km        │
│ ( ) Sí, pero no sé cuánto          │
├────────────────────────────────────┤
│ Resultado: el tablero marcará      │
│ 145 km y la moto tendrá 10.705 km  │
│ [           Continuar            ] │
└────────────────────────────────────┘
```

El paso 2 lista los registros afectados, con su valor antes y después, y pide confirmar.

## Informe de venta

```
┌────────────────────────────────────┐
│ ‹ Informe de venta                 │
│ INCLUIR                            │
│ [✓] Información general            │
│ [✓] Historial de mantenimiento     │
│ [ ] Historial financiero           │
│ [✓] Reparaciones pendientes (1)    │
│ [ ] Fotos y facturas        elegir │
│ OCULTO POR PRIVACIDAD              │
│ 🔒 Placa y VIN                     │
│ 🔒 Notas, estaciones y direcciones │
│ VALORACIÓN                         │
│ 2 comparables: falta 1 para        │
│ estimar un rango         [Agregar] │
│ [ Vista previa ]  [ Exportar PDF ] │
└────────────────────────────────────┘
```

- La vista previa muestra exactamente lo que se comparte.
- Las reparaciones pendientes se pueden excluir, pero el PDF dirá que esa sección se omitió.
- El PDF indica que los datos fueron declarados por el propietario y no están verificados por terceros.

## Accesibilidad y formato

- Texto escalable al 200 % sin cortes, áreas táctiles de 48 dp y contraste AA en ambos temas.
- El estado nunca depende solo del color: lleva icono y texto.
- Formato `es_CO`: `$ 28.000`, `1,750 gal`, `21 dic 2026`. La coma y el punto se aceptan como separador decimal al escribir; un valor ambiguo como `1.750` se confirma en pantalla.
