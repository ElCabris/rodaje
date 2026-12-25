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
  G --> DM[Documentos y multas]
  I --> DM
  G --> CT[Cambio de tablero]
  G --> VC[Vender o compartir]
  VC --> VA[Valoración]
  VC --> IV[Informe de venta]
  VC --> CSV[Exportar a CSV]
  G --> IM[Importar desde CSV]
  G --> CF[Respaldo, avisos y cifrado]
  G --> TP[Consejos]
```

Barra inferior de cinco posiciones, con **Registrar** en el centro. **Análisis** reúne alertas, costo por km, consumo y costo total de propiedad. La moto activa se cambia desde el encabezado de cualquier pantalla. Tocar una notificación abre directamente el plan, la alerta o los documentos de la moto.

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

## Valoración para la venta

```
┌────────────────────────────────────┐
│ ‹ Valoración para la venta         │
│ VALOR COMERCIAL ESTIMADO           │
│ $ 7.980.000 – $ 8.835.000          │
│ Mínimo y máximo de 3 anuncios.     │
│ Baja confianza: con 5 o más se     │
│ usan los percentiles 25 y 75.      │
│ Según los anuncios           rango │
│ Llanta trasera, −5 %   diferencia  │
│ Con tus ajustes              rango │
│ Son precios pedidos, no pagados.   │
│ [+ Agregar anuncio] [+ Ajuste]     │
│ DINERO INVERTIDO                   │
│ Compra · Mantenimiento · Total     │
│ ANUNCIOS (4)                       │
│ $ 7.000.000 · 2024                 │
│ 16 nov 2025 · Clasificados         │
│ No cuenta: tiene más de 180 días   │
└────────────────────────────────────┘
```

- El valor comercial y el dinero invertido van en bloques separados: lo invertido no sube el precio por sí solo.
- Con 0 a 2 anuncios vigentes dice cuántos faltan y no muestra cifra.
- Cada anuncio que no cuenta dice por qué: la fecha es futura, tiene más de 180 días o el año del modelo se aleja más de 2 del de la moto.
- La fuente de un anuncio es solo para el dueño: no sale en el informe.

## Informe de venta

```
┌────────────────────────────────────┐
│ ‹ Informe de venta                 │
│ INCLUIR                            │
│ [✓] Información general            │
│ [✓] Historial de mantenimiento     │
│     ⓘ La descripción es texto      │
│       libre y se comparte tal como │
│       la escribiste. Revísala.     │
│ [✓] Consumo                        │
│     [ ] Incluir la tabla de        │
│         tanqueadas                 │
│ [ ] Historial financiero           │
│     El PDF dirá que omitiste esta  │
│     sección.                       │
│ [✓] Reparaciones pendientes        │
│     Fallas sin arreglar: 1. …      │
│     ⓘ El síntoma es texto libre…   │
│ [ ] Documentos y multas            │
│     Vigencias y si hay multas      │
│     pendientes, sin números        │
│ [–] Valoración (bloqueada)         │
│     No se puede incluir todavía.   │
│     2 anuncios vigentes. Falta 1.  │
│     [+ Agregar anuncio]            │
│ [✓] Fotos y facturas               │
│     1 de 2 elegidas                │
│     ⓘ Pueden mostrar la placa, tu  │
│       nombre, el taller o una      │
│       dirección. Revísalas.        │
│     [✓] ▣ Mantenimiento del 20 abr │
│         [ ] Es una factura         │
│ OCULTO POR PRIVACIDAD              │
│ 🔒 Placa y VIN                     │
│ 🔒 Estaciones, talleres, mecánicos │
│    y direcciones                   │
│ ( ) Incluir las notas de los       │
│     mantenimientos                 │
│ [ Vista previa ]  [ Exportar PDF ] │
└────────────────────────────────────┘
```

- La vista previa muestra exactamente lo que se comparte: es el mismo archivo que se guarda o se comparte desde ahí.
- Vienen marcadas la información general, el historial de mantenimiento y las reparaciones pendientes. Lo demás se pide a propósito.
- El PDF empieza con un resumen: km con la fecha de su última lectura, periodo registrado, mantenimientos, el último y lo pendiente. Cada renglón sale solo si su sección está incluida.
- Cada mantenimiento lleva su tipo, los trabajos con su acción («Cambiar filtro de aire»), los repuestos y la descripción, sin que uno oculte a otro. Lo que costó no sale ahí.
- Lo que se encontró en cada trabajo no sale. Si hay algo anotado, el PDF dice que existen observaciones que no se muestran, y la pantalla lo avisa.
- Consumo usa las cifras de la pantalla de consumo. Sin muestra suficiente lo dice y no da cifra. Si la última medición ya es antigua, dice hasta cuándo se midió. La tabla de tanqueadas es una casilla aparte, dentro de Consumo, sin estación, precio ni notas.
- El dinero invertido va en el historial financiero. Un grupo sin gastos en un año dice «Sin anotar», no `$ 0`.
- Valoración no se puede marcar con menos de 3 anuncios vigentes, y el motivo se dice solo en la pantalla. Al marcarla, avisa que el comprador verá el rango completo.
- Toda sección que no se incluye, como las reparaciones pendientes, aparece en el PDF con «El propietario omitió esta sección.», y el aviso del principio la nombra. La valoración es la excepción: el aviso solo dice que el informe no la incluye.
- Una sección incluida sin datos lo dice, como «No hay mantenimientos anotados». Las fotos dicen «No hay fotos anotadas» si la moto no tiene ninguna; pedirlas sin elegir es omitirlas.
- Las fotos van en dos columnas. Al elegir una se puede marcar «Es una factura»: va sola y a todo el ancho. La marca vale solo para ese informe.
- Si lleva fotos, el PDF aclara que la exclusión cubre los datos escritos y no el contenido de las imágenes. Si lleva descripciones, notas o síntomas, aclara que salen tal como se escribieron.
- El PDF indica en el aviso del principio y al pie de cada página que los datos fueron declarados por el propietario y no están verificados por terceros.
- Placa, VIN, estaciones, talleres, mecánicos y direcciones no se pueden incluir: el modelo que recibe el generador no tiene campos para ellos. Las notas de los mantenimientos sí, apagadas por defecto.
- El precio de compra no sale: el dinero invertido lo dice.
- Documentos y multas va sin marcar. Si se incluye, lleva el estado de cada documento y si hay multas pendientes, como declarados por el propietario. Nunca lleva números de póliza, de certificado o de comparendo, entidades, motivos ni valores.

## Documentos y multas

```
┌────────────────────────────────────┐
│ ‹ Documentos y multas              │
│ Todo lo anotas tú: la app no       │
│ consulta a ninguna entidad.        │
├────────────────────────────────────┤
│ ✓ SOAT                 [ Renovar ] │
│   Vigente                          │
│   Vence en 210 días · Cubre hasta  │
│   el 19 abr 2027                   │
│   1 mar 2026 – 19 abr 2027 · $ …  ›│
├────────────────────────────────────┤
│ ? Tecnomecánica      [ Registrar ] │
│   Sin registrar                    │
├────────────────────────────────────┤
│ [ + Otro documento ]               │
├────────────────────────────────────┤
│ Multas                 [Registrar] │
│ 1 pendiente por $ 604.275          │
│ 20 abr 2026 · $ 604.275 · Pendi… › │
└────────────────────────────────────┘
```

- El estado no depende solo del color: lleva icono y texto.
- Inicio muestra la misma tarjeta resumida: sube junto a mantenimiento si algo vence o hay multas pendientes.
- El número de póliza o de comparendo y la nota llevan la ayuda «Privado: no sale en el informe ni en las exportaciones».
- Una multa pasa a pagada con lo que se pagó y su fecha, que van a los gastos; impugnada o anulada no mueve dinero ([14](14-documentos-y-multas.md#dinero)).

## Exportar a CSV

```
┌────────────────────────────────────┐
│ ‹ Exportar a CSV                   │
│ (•) Historial (12)                 │
│ ( ) Gastos (9)                     │
│ ( ) Tanqueadas (5)                 │
│ ( ) Documentos (2)                 │
│ ( ) Multas (1)                     │
│ ( ) Incluir las notas              │
│ VISTA PREVIA                       │
│ Fecha,Tipo,Odómetro (km),…         │
│ 2026-04-20,Aditivo,,…,'=SUMA(…     │
│ Y 9 filas más                      │
│                        [ Exportar ]│
└────────────────────────────────────┘
```

- Un archivo por conjunto, en UTF-8 con BOM, separado por comas y con punto decimal.
- Un texto que empieza por `=`, `+`, `-`, `@`, tabulador o retorno de carro lleva un apóstrofo delante, para que una hoja de cálculo no lo ejecute como fórmula. Los números de la app no: un reembolso sigue siendo un número negativo.
- Las notas y las estaciones van solo si se piden, y lo mismo los números de póliza o de comparendo. Placa, VIN, mecánico y direcciones nunca.

## Importar desde CSV

```
┌────────────────────────────────────┐
│ ‹ Importar desde CSV               │
│ [Elegir archivo]                   │
│ ▤ otra-app.csv                     │
│   4 filas · De otra app            │
│ QUÉ CONTIENE                       │
│ [Tanqueadas │ Gastos │ Lecturas]   │
│ COLUMNAS DEL ARCHIVO               │
│ Fecha            [Fecha        ▾]  │
│ Odómetro (km)    [Kilometraje  ▾]  │
│ Galones          [Galones      ▾]  │
│ ORDEN DE LA FECHA                  │
│ [Día/mes: 20/04 │ Mes/día: 04/20]  │
│ SEPARADOR DECIMAL                  │
│ [Coma: 1.234,5 │ Punto: 1,234.5]   │
│ ────────────────────────────────── │
│ ANTES DE IMPORTAR                  │
│ ↓ Se importarán 2 registros        │
│ ⧉ 1 posible duplicado              │
│ Importar también los posibles  ( ) │
│   duplicados                       │
│ ⊘ 1 con errores: no se importa     │
│ Fila 4 · La fecha 30/02/2026 no    │
│   existe                           │
│           [Importar 2 registros]   │
└────────────────────────────────────┘
```

- Nada se escribe hasta tocar *Importar*. Lo que sale en la vista previa, con sus ids, es lo que se guarda, en una sola transacción que se puede deshacer desde el aviso.
- El orden de la fecha solo aparece si hay fechas con el año al final, y el separador decimal solo si el archivo no es de Rodaje.
- Cada fila que no entra o queda por revisar dice por qué: la regla que incumple, la cifra que no se entiende o el CSV que le corresponde.

## Cifrado de los datos

```
┌────────────────────────────────────┐
│ ‹ Cifrado de los datos             │
│ Cifra tus registros y fotos en     │
│ este teléfono con una clave que se │
│ guarda en el almacén seguro de     │
│ Android.                           │
│ ▣ Las fotos también se cifran,     │
│   sin ubicación ni datos de cámara.│
│ ▣ Si el teléfono pierde la clave,  │
│   los registros no se pueden abrir.│
│ ▣ Los respaldos no usan esta clave.│
│ [Hacer un respaldo]                │
│ ─────────────────────────────────  │
│ Cifrar mis registros y fotos  (  ) │
│ Desactivado                        │
└────────────────────────────────────┘
```

- Antes de cifrar o descifrar se pide confirmar, repitiendo la advertencia.
- Mientras trabaja dice qué hace y que no se cierre la app.
- Donde no hay un almacén seguro que la app sepa usar, como iOS por ahora, la opción no aparece.

## Accesibilidad y formato

- Texto escalable al 200 % sin cortes, áreas táctiles de 48 dp y contraste AA en ambos temas.
- El estado nunca depende solo del color: lleva icono y texto.
- Formato `es_CO`: `$ 28.000`, `1,750 gal`, `21 dic 2026`. La coma y el punto se aceptan como separador decimal al escribir; un valor ambiguo como `1.750` se confirma en pantalla.
