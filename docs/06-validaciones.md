# 6. Validaciones y casos borde

- **Bloquea:** guardar corrompería los datos.
- **Advierte:** es raro, pero posible; se guarda con confirmación y queda marcado como «por revisar».

La columna «Dónde» indica si lo garantiza la base (BD) o el motor. Los casos de BD con ✔ ya se probaron contra `schema.sql`.

## Validación de campos

| # | Regla | Respuesta | Dónde |
|---|---|---|---|
| V1 | Fecha inexistente (30 de febrero) | Bloquea | BD ✔ |
| V2 | Fecha futura | Bloquea, salvo en planes | Motor |
| V3 | Costo negativo sin marcar «reembolso» | Bloquea | BD ✔ |
| V4 | Costo cero (garantía, regalo) | Permite | — |
| V5 | Volumen ≤ 0 | Bloquea | BD ✔ |
| V6 | Volumen > 110 % de la capacidad del tanque | Advierte: ¿capacidad errada o llevaste un bidón? | Motor |
| V7 | `cantidad × precio` difiere del total en más de 0,5 % o $100 (el mayor) | Advierte; el total pagado manda | Motor |
| V8 | Precio a más de ±40 % de la mediana propia | Advierte: ¿litro en vez de galón? | Motor |
| V9 | Prorrateo que termina antes de empezar | Bloquea | BD ✔ |
| V10 | Lectura de odómetro sin tablero asociado | Bloquea | BD ✔ |
| V11 | Referencia o intervalo de terceros sin fuente | Bloquea | BD ✔ |

## Línea de tiempo

Cada registro con odómetro se compara con el anterior y el siguiente en el orden `(fecha, day_seq, id)`, sin importar su tipo.

| # | Caso | Respuesta |
|---|---|---|
| L1 | El total es menor que el anterior o mayor que el siguiente | Bloquea y ofrece: corregir la lectura, corregir la fecha, reordenar el día o **registrar un cambio de tablero** |
| L2 | Total igual al anterior | Permite (dos gastos en la misma parada, o la primera tanqueada al crear la moto). Advierte en una tanqueada completa si ya hay otra con esa lectura |
| L3 | Más de 1.000 km por día entre registros | Advierte: ¿un dígito de más? |
| L4 | Registro sin odómetro | Permite. Suma dinero, no participa en distancias |
| L5 | Dos registros el mismo día sin hora | Se propone el orden por odómetro; el usuario puede cambiarlo |
| L6 | Posible duplicado: mismo tipo y fecha, y mismo total u odómetro | Advierte y muestra ambos |

## Cambio de tablero

| # | Caso | Respuesta |
|---|---|---|
| T1 | Tablero nuevo en cero | Nuevo tramo; la distancia real continúa ✔ |
| T2 | Tablero usado que ya marcaba km | Igual, con su lectura inicial propia |
| T3 | El contador da la vuelta (99.999 → 0) | Tramo `rollover`; se ofrece cuando la lectura anterior supera el 95 % del máximo ✔ |
| T4 | Se rodó sin tablero, distancia aproximada | Salto `estimated`; la ventana que lo cruza queda en calidad `baja` |
| T5 | Se rodó sin tablero, distancia desconocida | Salto `unknown`; ventana inválida y advertencia en km y TCO |
| T6 | Se corrige la lectura final del tablero viejo | Todo lo posterior se desplaza sin editar registros ✔ |
| T7 | Se registra el cambio meses después | Los registros posteriores a la fecha pasan al tramo nuevo, con vista previa y en una sola transacción |
| T8 | Dos tableros activos a la vez | Bloquea (BD ✔) |
| T9 | Se borra un cambio de tablero | Solo si la línea de tiempo resultante es válida; si no, se explica qué registros chocan |

## Ediciones retroactivas

| # | Caso | Efecto esperado |
|---|---|---|
| E1 | Borrar una tanqueada **parcial** intermedia | La ventana pierde volumen y parece mejorar: borrar T2 en el ejemplo sube T3 de 116,0 a 193,3 km/gal ✔. La app pregunta «¿nunca ocurrió, o ya no tienes el dato?». En el segundo caso marca `missed_before` |
| E2 | Borrar una **completa** intermedia | Las dos ventanas vecinas se unen y su volumen se conserva según la respuesta anterior |
| E3 | Insertar una tanqueada antigua | Divide o alimenta la ventana; se recalculan esa y la siguiente |
| E4 | Cambiar `completa` a `parcial` | Las ventanas vecinas se unen |
| E5 | Cambiar la fecha a otra posición | Se valida en el origen y en el destino |
| E6 | Editar una intervención que reinició un plan | El vencimiento se recalcula desde la más reciente que quede |
| E7 | Editar un registro citado por una alerta | La alerta se recalcula. Si nadie la había revisado y ya no se cumple, pasa a `obsolete`; si el usuario la revisó, solo cuando cambia un registro que cita ([4.5](04-matematica.md#cómo-se-guardan-las-alertas)) |
| E8 | Corregir la capacidad del tanque | Recalcula calidad y autonomía. *Cambiar* el tanque solo afecta desde esa fecha |

Toda edición retroactiva guarda en `change_log` el valor anterior, el nuevo y el motivo. Se puede deshacer.

## Divisiones y muestras

| # | Caso | Respuesta |
|---|---|---|
| D1 | Distancia o volumen cero en una ventana | Sin cifra, con motivo; nunca `Infinity` ni `NaN` |
| D2 | Periodo sin km o con menos de 100 km | «Rodaste muy poco para calcular el costo por km» |
| D3 | Primera tanqueada | «Este es tu punto de partida» |
| D4 | MAD igual a cero | Se aplica el piso del 4 % ✔ |
| D5 | Llenado completo sin odómetro | Acumula volumen y no cierra ventana ✔ |
| D6 | Periodo fuera del rango de lecturas | Se recorta y se rotula «periodo parcial» |

## Respaldos y sincronización

La sincronización queda fuera de la versión 1: estas reglas son el diseño para cuando llegue. Las de respaldo (S10 a S13) ya rigen.

Cada fila lleva un UUIDv7, un reloj lógico híbrido (`hlc`) y el dispositivo que la escribió. El reloj lógico evita que un teléfono con la hora mal puesta gane siempre.

| # | Caso | Política |
|---|---|---|
| S1 | Fila presente en un solo lado | Se agrega |
| S2 | Ambos lados iguales | Nada |
| S3 | Un lado desciende del otro (según `change_log`) | Gana el más reciente |
| S4 | Editada en los dos, campos distintos | Se fusionan los campos |
| S5 | Editada en los dos, mismo campo no crítico | Gana el `hlc` mayor; el otro valor queda en auditoría |
| S6 | Editada en los dos: odómetro, volumen, fecha o importe | Va a `sync_conflicts` y decide el usuario; mientras tanto rige el valor local |
| S7 | Borrada en un lado y editada en el otro | Se conserva la edición y se avisa |
| S8 | La misma tanqueada registrada en dos teléfonos (distinto UUID) | Se detecta con L6 y se propone fusionar; nunca automático |
| S9 | La fusión rompe la línea de tiempo | Se acepta la fila marcada «por revisar» y se excluye de los cálculos hasta corregirla |
| S10 | Respaldo de una versión más nueva de la app | No se restaura; se pide actualizar |
| S11 | Respaldo dañado o contraseña errada | Se detecta antes de tocar la base actual |
| S12 | Se interrumpe la restauración | La base original sigue intacta: el reemplazo es un cambio de nombre atómico |
| S13 | Falta un adjunto | Se restaura el resto y se listan los faltantes |

## Pruebas

| Nivel | Contenido |
|---|---|
| Vectores compartidos | El motor en Dart reproduce `vectores.json` |
| Propiedades | Las partes de un prorrateo suman el total; insertar y borrar un registro devuelve el estado inicial; ningún resultado es `NaN` |
| Migraciones | Desde cada versión publicada, con datos |
| Widgets y *golden* | Pantallas clave en tema claro y oscuro, texto al 200 % |
| Integración | Primer uso → tanqueadas → cambio de tablero → respaldo → restauración → mismas cifras |
| Privacidad | Se genera un informe con marcadores en cada campo sensible y se verifica que ninguno aparezca en el PDF ni en el CSV ([`test/privacidad`](../test/privacidad/marcadores_test.dart)) |

Los datos semilla son anónimos, se generan con semilla fija y están rotulados como ficticios. Nunca se cargan en la app publicada.
