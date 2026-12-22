# 14. Documentos y multas (versión 1.1)

Cada moto lleva la vigencia de sus documentos periódicos (en Colombia, el SOAT y la tecnomecánica) y sus multas o comparendos, con su estado. Todo lo anota el usuario: Rodaje no consulta el SIMIT, el RUNT ni ninguna otra entidad, y sigue sin pedir el permiso de Internet.

## Principios

| Principio | Cómo se cumple |
|---|---|
| Sin conexión y sin consultas | Los datos se escriben a mano. No hay llamadas a servicios externos, y el APK de publicación no declara `android.permission.INTERNET` ([cómo se comprobó](#qué-se-comprobó)) |
| Colombia es un dato | SOAT y tecnomecánica son entradas de `perfilColombia`, un `PerfilRegional` del motor. Un documento propio (un permiso, una póliza voluntaria) entra con su nombre. La lógica solo sabe de fechas ([04 §4.7](04-matematica.md#47-vigencia-de-documentos-y-multas)) |
| El dinero vive en `cost_lines` | Lo pagado por un documento o una multa es un gasto como cualquier otro, en la categoría `insurance`, `inspection`, `fine` o `paperwork`. El documento o la multa solo guarda el id de esa línea: los totales, el costo por km y el TCO lo cuentan una vez |
| Lo privado no sale | El número de póliza, de certificado o de comparendo y las notas quedan fuera del informe PDF siempre, y del CSV salvo que se pidan. La placa y el VIN nunca salen |

## Modelo de datos: esquema 3

| Tabla | Contenido | Reglas en el esquema |
|---|---|---|
| `vehicle_documents` | Tipo (`soat`, `rtm` o `custom` con su nombre), desde, vence, entidad, número, nota y, si se pagó, `cost_line_id` | Al menos una fecha; vence no antes de desde; un `custom` necesita nombre; el tipo es un código en minúsculas |
| `vehicle_fines` | Fecha, motivo, número, valor nominal, estado (`pending`, `paid`, `disputed`, `voided`), fecha de pago y `cost_line_id` | Pagada si y solo si tiene fecha de pago; solo una pagada tiene línea de costo; no se paga antes de la fecha de la multa |
| `attachments` | Ahora pertenece a un registro **o** a un documento, nunca a los dos | `CHECK ((entry_id IS NULL) <> (document_id IS NULL))` |

Las dos tablas nuevas llevan UUIDv7, `hlc`, `device_id` y `deleted_at`, y cada cambio va a `change_log` en la misma transacción, como el resto.

La migración 2 → 3 es un paso congelado ([`migracion_3.dart`](../lib/data/db/migracion_3.dart)). Crea las tablas y reconstruye `attachments`, porque SQLite no permite quitar un `NOT NULL`: crea la tabla nueva, copia las filas, borra la vieja y renombra. Es seguro porque ninguna tabla apunta a `attachments`. Antes de migrar se copia la base con `VACUUM INTO` (`rodaje.db.v2.copia`). Después corren `foreign_key_check` e `integrity_check`. El esquema 2 exportado ([`esquema_v2.dart`](../lib/data/db/esquema_v2.dart)) sirve para migrar en las pruebas y para restaurar respaldos viejos.

## Vigencia

Las reglas y los ejemplos están en [04 §4.7](04-matematica.md#47-vigencia-de-documentos-y-multas) y en el verificador (`vence_propuesto`, `vigencia`, `resumir_multas`).

- **Estados:** vigente, próximo (dentro del margen, que es de 30 días por defecto), vencido y sin base (sin ninguna fecha de vencimiento).
- **El vencimiento cuenta:** es el último día cubierto, incluido.
- **Renovaciones:** manda la última renovación que ya empezó. Una futura alarga la cobertura solo si llega sin hueco.

## Dinero

| Caso | Qué se escribe |
|---|---|
| Registrar o renovar con «Anotar lo pagado» | Un gasto en la categoría del perfil (`insurance` para el SOAT, `inspection` para la tecnomecánica, `paperwork` para uno propio), repartido entre los días que cubre: `[desde, vence + 1)` |
| Multa pagada | Un gasto `fine`, que no es recurrente, con la fecha del pago |
| Multa impugnada o anulada | Nada de dinero |
| Salir de pagada, o borrar | Se borra el gasto que se anotó con ella |
| Corregir un pago ya anotado | Se edita como gasto, en el historial |

El valor nominal de una multa no es dinero pagado. Solo sirve para el resumen «X pendiente(s) por $ Y».

## Pantallas

El boceto está en [05](05-navegacion-wireframes.md#documentos-y-multas).

- **Moto → Documentos y multas.** Una tarjeta por documento obligatorio con su estado y los días que faltan, el botón *Registrar* o *Renovar* y su historial. Debajo van los documentos propios y las multas, con «Sin multas registradas» o «1 pendiente por $ 604.275».
- **Inicio.** La tarjeta sube junto a mantenimiento solo si algo vence o hay multas pendientes; si no, queda al final.
- **Formularios.** La renovación propone desde = el día siguiente al último vencimiento, o hoy si ya pasó, y el vencimiento según el perfil, que el usuario corrige con el del documento. Las fotos del documento pasan por la misma limpieza de metadatos y el mismo cifrado que las demás.

## Avisos

| Situación | Cuándo avisa |
|---|---|
| Vigente o próximo | Al entrar en el margen, el día que vence y el primer día sin cobertura |
| Ya vencido | Cada semana desde el primer día sin cobertura, hasta que se anote la renovación |
| Sin fecha de vencimiento | No avisa |

Usan el programador de los planes y compiten con ellos por el límite de 40 avisos pendientes: quedan los más próximos. Tocar uno abre *Documentos y multas* de esa moto.

## Informe de venta

La sección *Documentos y multas* es opcional y no viene marcada. Si se incluye, lleva el estado de cada documento y hasta cuándo, y si hay multas pendientes («Sí, 2 declaradas» o «Ninguna declarada»). Termina con la nota «Declarado por el propietario: Rodaje no consulta a ninguna entidad». No lleva números, entidades, motivos ni valores. Si se deja fuera, el PDF lo dice como con las demás secciones. Las fotos de los documentos nunca entran en el informe.

## Respaldo

El formato `.bmoto` sigue en su versión 2. Las tablas se copian de forma genérica y el manifiesto dice `esquema: 3`. Un respaldo de los esquemas 1 o 2 se restaura en una base con su propio esquema y se migra. Hay uno auténtico de cada versión en `test/data/respaldo/publicados/`. Las fotos de los documentos viajan en el respaldo y la limpieza de fotos sin uso no las borra.

## CSV

| Conjunto | Columnas | Privadas, solo si se piden |
|---|---|---|
| Documentos | Documento, Desde, Vence, Entidad, Fecha de pago, Importe | Número, Nota |
| Multas | Fecha, Motivo, Valor, Estado, Fecha de pago, Importe | Número, Nota |

- **Neutralización.** Un texto que empieza por `=`, `+`, `-`, `@`, un tabulador o un retorno se exporta con un apóstrofo delante. Al importar una exportación propia se quita ese apóstrofo, y solo ese.
- **Importar.** Solo se reconocen las exportaciones de Rodaje. Cada fila pasa por las reglas del formulario: falta el nombre o las fechas, vence antes de empezar, estado desconocido, pagada sin fecha o pagada antes de la multa.
- **Repetidos.** Un documento con el mismo tipo o nombre y las mismas fechas, o una multa del mismo día con el mismo número (o, sin número, con el mismo motivo y valor), se marca como posible duplicado y no se importa salvo que se pida.
- **Sin doble conteo.** Si el pago ya está en los gastos (el mismo día, por el mismo importe, en su categoría y sin otro dueño), el documento o la multa se vincula a esa línea en vez de anotar otra. La vista previa lo dice. Es lo que pasa al importar primero el CSV de gastos. En el orden inverso, el gasto repetido ya se marcaba como duplicado.

## Qué se comprobó

- **Motor:** vigencia en año bisiesto, el 29 de febrero sin aniversario, vencimiento hoy, sin fecha, renovaciones con y sin hueco, y el resumen de multas por estado. También hay vectores comunes con el verificador.
- **Esquema:**
  - El verificador rechaza cada regla rota de las tablas nuevas.
  - La migración 2 → 3 conserva las fotos, deja las mismas columnas que una base nueva y no deja tablas a medias.
  - En un archivo real, la copia de la versión 2 queda antes de tocar nada.
- **Repositorio:** pago y documento en una transacción, deshacer, el cambio de estado que reemplaza o quita el pago, y una regla rota que no escribe nada.
- **Pantallas:** registrar y renovar el SOAT con su pago, editar y borrar con deshacer, un documento propio sin nombre, los estados de una multa y los resúmenes en Moto e Inicio.
- **Avisos:** las fechas de cada caso, que solo cuenta la última renovación, el límite compartido de 40 y tocar el aviso.
- **Privacidad:** con marcadores en el número de póliza, el de comparendo, la entidad, el motivo y las notas.
  - Ninguno aparece en el PDF, aunque se incluya todo.
  - En el CSV, el número y las notas solo aparecen si se piden.
- **CSV:** ida y vuelta sin pérdidas, con textos que parecían fórmulas; el pago que se vincula sin crear otra línea; el mismo archivo dos veces; y una fila con problemas, con su motivo.
- **APK:** el manifiesto del APK de publicación no declara el permiso de Internet.

## Lo que todavía no hace

- Solo existe el perfil de Colombia, y no hay una pantalla para elegir otro. Añadir un país es añadir un `PerfilRegional` con sus documentos.
- El margen de 30 días se puede cambiar en el motor, pero todavía no en la app.
- No consulta ni valida nada con las entidades, y no lo hará: lo que dice la app es lo que declaró el usuario.
