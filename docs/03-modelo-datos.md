# 3. Modelo entidad-relación y migraciones

El esquema completo y ejecutable está en [`schema.sql`](schema.sql). Este documento explica su forma.

## Diagrama

```mermaid
erDiagram
  vehicles ||--o{ vehicle_specs : "ficha versionada"
  vehicles ||--|{ odometer_segments : "tableros"
  vehicles ||--o{ entries : "bitacora"
  vehicles ||--o{ maintenance_plans : "planes"
  vehicles ||--o{ anomalies : "alertas"
  vehicles ||--o{ market_comparables : "precios vistos"
  vehicles ||--o{ vehicle_documents : "SOAT, tecnomecanica..."
  vehicles ||--o{ vehicle_fines : "multas"
  odometer_segments ||--o{ entries : "lectura"
  places |o--o{ entries : "lugar"
  entries ||--o| fuel_fills : "si es tanqueada"
  entries ||--o| maintenance_details : "si es taller"
  entries ||--o| additive_details : "si es aditivo"
  entries ||--o| wash_details : "si es lavada"
  entries ||--o| incident_details : "si es falla"
  entries ||--o{ cost_lines : "dinero"
  entries ||--o{ maintenance_tasks : "tareas"
  entries ||--o{ part_usages : "repuestos"
  entries ||--o{ attachments : "fotos y facturas"
  vehicle_documents ||--o{ attachments : "fotos del documento"
  cost_lines |o--o| vehicle_documents : "lo pagado"
  cost_lines |o--o| vehicle_fines : "lo pagado"
  expense_categories ||--o{ cost_lines : "clasifica"
  cost_lines |o--o{ part_usages : "costo del repuesto"
  procedures ||--o{ maintenance_tasks : "que se hizo"
  procedures ||--o{ maintenance_plans : "que toca"
  anomalies ||--o{ anomaly_evidence : "sustento"
  entries ||--o{ anomaly_evidence : "registro citado"
```

Tablas sin relación directa: `reference_values`, `change_log`, `sync_conflicts` y `app_settings`.

## Decisiones

**Una sola bitácora.** Tanqueadas, taller, lavadas y fallas comparten `entries` (fecha, odómetro, lugar, nota). La coherencia de fechas y kilometrajes se valida una vez, contra todos los registros a la vez.

**El dinero vive solo en `cost_lines`.** Una tanqueada tiene una línea; un servicio, varias (aceite, filtro, mano de obra). Todo total es una suma sobre esa tabla, así que un cambio de aceite no puede contarse como mantenimiento y también como gasto. Un documento o una multa pagados solo guardan el id de su línea ([14](14-documentos-y-multas.md#dinero)).

**El odómetro se guarda crudo y por tramos.** Cada tablero es un tramo. La vista `v_timeline` calcula la distancia real:

```
total = base(tramo) + lectura − lectura_inicial(tramo)
base(k) = apertura + Σ (lectura_final − lectura_inicial) de los tramos anteriores + Σ saltos hasta k
```

Corregir la lectura final de un tablero viejo desplaza todo lo posterior, sin editar un solo registro.

**La ficha técnica se versiona dato por dato.** Hay dos acciones distintas en la interfaz:
- *Corregir*: el valor estaba mal; se edita la fila y queda en auditoría.
- *Cambiar*: la moto cambió (otra medida de llanta); se cierra la fila con `valid_to` y se abre otra.

En `vehicle_specs` va también lo que el usuario decide sobre su moto, porque es de la moto y no del teléfono: así se audita y entra en el respaldo.

| `spec_key` | Contenido |
|---|---|
| `fuel.tank_capacity_ml`, `fuel.reserve_ml` | Capacidad y reserva del tanque |
| `use.conditions` | Cómo se usa: `city`, `highway`, `unpaved`, `rain`, `coast`, `load`, `idle`, separados por comas. Elige los consejos |
| `purchase.odometer_m` | Lo que marcaba el tablero al comprarla. La fecha y el precio están en `vehicles` |
| `value.current_minor` | Lo que vale hoy según el usuario; `valid_from` es el día en que lo dijo |
| `procedure.<id>` | `shown` u `hidden`: mostrar u ocultar ese mantenimiento. Sin fila, decide la ficha según `procedures.applies_when` |
| `sale.adjustments` | Ajustes declarados al precio de venta, en JSON: `[{"label": "Llanta trasera por cambiar", "pct": -5}]`, entre −50 % y +50 % |

**Orden total y explícito.** La línea de tiempo se ordena por `(occurred_on, day_seq, id)`. La hora es opcional y sirve para proponer `day_seq`, que el usuario puede cambiar.

**Unidades enteras.** Metros, mililitros y centésimas de moneda. Un mililitro basta para que cualquier valor en galones con tres decimales se recupere idéntico (comprobado de 0,001 a 10,000 gal). El galón es el estadounidense: 3,785411784 L.

**Fechas civiles.** `occurred_on` es la fecha local, sin zona horaria. Una tanqueada del 31 de diciembre a las 23:50 pertenece a diciembre aunque el teléfono cambie de zona.

**Borrado lógico.** `deleted_at` permite deshacer y propagar el borrado al sincronizar. Se purga a los 180 días y, si hay sincronización, solo cuando todos los dispositivos vinculados lo recibieron; de lo contrario, un teléfono atrasado reviviría el registro.

## Migraciones

1. `user_version` de SQLite guarda la versión. Cada cambio de esquema es un paso `vN → vN+1` que no se modifica después de publicado.
2. Antes de migrar se copia la base con `VACUUM INTO`. Si el paso falla, la transacción se revierte y la app ofrece exportar la copia.
3. En CI se guarda el esquema exportado de **cada** versión publicada. Las pruebas migran desde todas ellas con datos dentro y comparan el resultado con el esquema esperado.
4. Después de migrar se ejecutan `PRAGMA foreign_key_check` e `integrity_check`, y se comparan los conteos por tabla.
5. Los cambios incompatibles van en dos versiones: primero se añade y se copia, luego se retira.
6. Una app antigua no abre una base más nueva: lo explica y no toca el archivo.
7. Un respaldo antiguo se carga en una base con su propio esquema y se migra igual que una instalada. Hay uno auténtico de cada versión en `test/data/respaldo/publicados/`.

| Versión | Cambio |
|---|---|
| 1 | Esquema inicial |
| 2 | `entries.review_json`, la marca «por revisar», y la lista de procedimientos del taller |
| 3 | `vehicle_documents` y `vehicle_fines`; `attachments` pertenece a un registro o a un documento ([14](14-documentos-y-multas.md#modelo-de-datos-esquema-3)) |

## Respaldo

```
respaldo-2026-12-21.bmoto
├─ manifest.json                   versión de formato y de esquema; filas y SHA-256 por tabla; fotos
├─ data/<tabla>.jsonl              una fila por línea, legible sin la app
└─ attachments/<sha256>            las fotos de los registros vigentes, sin comprimir de nuevo
```

Las fotos van descifradas dentro del paquete, que protege la contraseña del respaldo y no la clave del teléfono: así se puede restaurar en otro. Al restaurar quedan como la base, cifradas si ella lo está.

| `formato` | Contenido |
|---|---|
| 1 | Solo tablas. Se sigue leyendo |
| 2 | Añade `adjuntos` (SHA-256 y tamaño de cada foto) y `adjuntos_faltantes` (las que ya no estaban al crearlo) |

Una foto que falta o llega dañada no impide restaurar: se dice de qué fecha es su registro y se recupera el resto. Una tabla dañada sí lo impide.

Por dentro es un ZIP corriente. `app_settings` no se incluye: son preferencias de cada teléfono.

**Cifrado.** Con contraseña, el ZIP va dentro de un sobre:

| Bytes | Contenido |
|---|---|
| 6 | `BMOTO` y la versión del sobre (`0x01`) |
| 4 | Longitud de la cabecera, `u32` big-endian |
| n | Cabecera JSON: parámetros de Argon2id, sal (16), prefijo del nonce (19) y tamaño de trozo |
| resto | Trozos de 64 KiB cifrados con XChaCha20-Poly1305, cada uno seguido de su MAC (16) |

El nonce de cada trozo es el prefijo, su número (`u32` big-endian) y un byte que vale 1 solo en el último. La cabecera se autentica con todos. Así se detecta que falte, sobre o cambie de lugar cualquier parte. [`tool/abrir_respaldo.py`](../tool/abrir_respaldo.py) lo descifra sin usar código de la app.

Sin contraseña, el SHA-256 detecta daños accidentales, pero no un cambio hecho a propósito.

**Restaurar.** Siempre en una base temporal, donde se comprueban las reglas del esquema, `integrity_check`, las referencias y que cada tabla vuelva a dar el mismo SHA-256. Solo entonces el usuario confirma el reemplazo, y la base anterior queda junto a la nueva en `rodaje.db.antes-de-restaurar`. **Fusionar** llega con la sincronización (reglas en [06](06-validaciones.md#respaldos-y-sincronización)).

## Cifrado de la base

Es opcional y se activa en la pantalla de la moto. La base se cifra con SQLite3MultipleCiphers (ChaCha20-Poly1305) y una clave de 256 bits generada al azar en el teléfono. El usuario no escribe ni recuerda ninguna contraseña.

| Dónde | Qué guarda |
|---|---|
| `rodaje.db` | La base, cifrada o no. Lo dice su cabecera: una en claro empieza con `SQLite format 3`. No hay un ajuste aparte que pueda contradecirla |
| `rodaje.db.v<N>.copia`, `rodaje.db.antes-de-restaurar` | Las copias que se guardan junto a la base. Se cifran y descifran con ella |
| `noBackupFilesDir/clave_base` | La clave, cifrada con AES-GCM por una llave del Android Keystore (`rodaje_base`) que no sale del hardware. Android nunca respalda esa carpeta |
| `adjuntos/` | Las fotos. Se cifran con la base ([abajo](#fotos-cifradas)) |

**Cambiar el cifrado.** Nunca se reescribe el original:

1. Se guarda la clave en el Keystore, antes de tocar ningún archivo.
2. Con la base todavía abierta, `VACUUM INTO` copia un estado coherente de la base y de cada copia en `<archivo>.cifrado.tmp`. Cada copia se convierte con `PRAGMA rekey` y se vuelve a abrir con la clave nueva. Se comprueba `integrity_check` y que la huella de todos los datos (esquema y filas de cada tabla) sea la misma.
3. Se cierra la base. Si quedó un diario pendiente o la huella cambió, no se reemplaza nada. Si cambió porque algo se escribió mientras tanto, se repite el paso 2 con la base ya cerrada.
4. Cada copia ocupa el lugar de su original con un `rename`, que es atómico. La base va de última.
5. Al descifrar, la clave se borra del Keystore solo cuando la base ya está en claro.

Al abrir, se borran los `*.cifrado.tmp` que haya dejado un intento interrumpido, porque pueden estar en claro. Una copia que ya alcanzó a convertirse se reconoce y no se convierte dos veces.

### Fotos cifradas

Con la base cifrada, cada foto se guarda así:

| Bytes | Qué es |
|---|---|
| 4 | `RDJF` |
| 1 | Versión del formato: 1 |
| 24 | Nonce al azar |
| n | La foto, ya sin metadatos, cifrada con XChaCha20-Poly1305 |
| 16 | Etiqueta de autenticación |

La llave es `HKDF-SHA256(clave de la base, sal vacía, info = "rodaje/adjuntos/1")`, 32 bytes. Los datos asociados son el encabezado y el nombre del archivo, que sigue siendo el SHA-256 de la foto en claro: un archivo cambiado de nombre o alterado no se descifra. Una foto en claro nunca empieza por `RDJF`, así que la app lee las dos clases y sabe cuál es cuál con los primeros cinco bytes.

Al activar el cifrado, las fotos se cifran antes que la base; al quitarlo, se descifran antes que la base y la clave se borra al final. Cada foto se escribe aparte, se lee de vuelta y se compara su SHA-256 con el de la anterior antes de reemplazarla con un `rename`. Al abrir la app, las que hayan quedado distintas de la base se convierten. El detalle está en la [fase 5](13-fase-5.md#fotos-cifradas).

Si el teléfono pierde la llave del Keystore, por ejemplo al restablecerlo, la base cifrada no se puede abrir. La pantalla lo advierte antes de cifrar y propone hacer un respaldo. Los respaldos no dependen de esta clave: guardan las filas, no el archivo, y se protegen con su propia contraseña.
