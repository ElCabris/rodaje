# 1. Arquitectura general y matriz offline / online

## Principios que deciden los empates

1. **La base local es la verdad.** Ninguna pantalla espera a la red; la app funciona completa en modo avión.
2. **El dato crudo se guarda; lo calculado se deriva.** Se almacena la lectura del tablero, no los km acumulados. Corregir un registro recalcula todo lo que depende de él.
3. **Sin muestra no hay cifra.** Todo resultado lleva tamaño de muestra y calidad. Si no alcanza, la interfaz dice qué falta.
4. **El motor de cálculo no conoce Flutter ni SQLite.** Son funciones puras: mismas entradas, mismo resultado.

## Capas

```mermaid
flowchart TB
  P["presentation<br/>pantallas, estado, gráficos"] --> D
  A["data<br/>drift, archivos, respaldo, sync"] --> D
  D["domain<br/>entidades, casos de uso, motor de cálculo"]
  C["core<br/>unidades, dinero, fechas, errores, tema"]
  P --> C
  A --> C
  D --> C
```

`domain` no importa nada de `data` ni de `presentation`: declara interfaces de repositorio y `data` las implementa. El motor vive en un paquete Dart propio (`packages/motor`), sin dependencia de Flutter, de modo que el compilador impide romper la regla.

```
rodaje/
├─ packages/motor/          Dart puro: consumo, odómetro, intervalos, costos, anomalías
├─ lib/
│  ├─ core/                 tema, formato regional, resultados y errores, logger
│  ├─ data/                 drift + migraciones, DAOs, adjuntos, CSV, PDF, respaldo, sync
│  └─ features/             garage, fuel, expenses, maintenance, planner,
│     └─ <feature>/         analysis, specs, tips, report, dashboard, settings
│        ├─ domain/  data/  presentation/
├─ test/  integration_test/
└─ docs/
```

## Flujo de una escritura

```mermaid
sequenceDiagram
  participant U as Formulario
  participant C as Caso de uso
  participant V as Validador (motor)
  participant R as Repositorio
  participant DB as SQLite
  U->>C: guardar tanqueada
  C->>V: validar contra vecinos de la línea de tiempo
  V-->>C: errores / advertencias
  C->>R: guardar
  R->>DB: transacción: registro + detalle + costo + change_log
  DB-->>U: las consultas observadas se actualizan solas
  C->>C: recalcular alertas y reprogramar avisos
```

Los resultados derivados no se guardan en tablas. Diez años con dos tanqueadas por semana son unas 1.000 filas, que se recalculan en memoria. Si las mediciones en un teléfono de gama baja lo desmienten, se añade una caché con clave en el último `change_log.seq`.

## Matriz offline / online

| Función | Sin red | Con red | Dato que sale del teléfono |
|---|---|---|---|
| Registrar, editar, borrar, consultar | Completa | Igual | Ninguno |
| Cálculos, gráficos, alertas, TCO | Completa | Igual | Ninguno |
| Recordatorios y notificaciones | Completa (locales) | Igual | Ninguno |
| Ficha técnica y consejos | Completa (incluidos en la app) | Igual | Ninguno |
| Exportar CSV / PDF | Completa | Igual | Solo si el usuario comparte el archivo |
| Respaldo a archivo o carpeta local | Completa | Igual | Archivo cifrado, donde el usuario elija |
| Paquetes de modelo (intervalos con fuente) | Importar archivo | Descargar del repositorio | Petición HTTP, sin datos de la moto |
| Sincronización WebDAV / S3 / PocketBase (después de la versión 1) | En cola | Opcional, apagada por defecto | Cambios cifrados antes de subir |
| Comparables de mercado | Ingreso manual | Ingreso manual | Ninguno: no hay *scraping* ni API en v1 |

No hay telemetría ni reporte automático de fallos. El usuario puede exportar un registro de errores sin datos personales.

## Stack

Versiones consultadas en pub.dev el 2026-12-21.

| Pieza | Elección | Por qué |
|---|---|---|
| App | Flutter 3.44 / Dart 3.12 | Ya instalado; una base de código para Android e iOS |
| Base de datos | drift 2.36 sobre sqlite3 3.5 | SQL tipado, migraciones con pruebas, consultas observables |
| Cifrado de BD | **SQLite3MultipleCiphers** | Ver nota |
| Estado e inyección | Riverpod 3 | Cubre ambos con una sola dependencia |
| Navegación | go_router | Enlaces profundos desde las notificaciones |
| Gráficos | fl_chart 1.3 | Suficiente para líneas y barras; licencia MIT |
| PDF | pdf 3.14 + printing 5.16 | Vectorial y sin red |
| Respaldo | archive + cryptography | ZIP con Argon2id y cifrado autenticado |
| Avisos | flutter_local_notifications | Sin servicios de Google |

**Por qué no SQLCipher.** El paquete `sqlcipher_flutter_libs` llegó a su fin de vida (`0.7.0+eol`). SQLCipher sigue disponible con `source: sqlcipher` en `package:sqlite3`, pero enlaza OpenSSL en Android y [puede traer un SQLite más antiguo](https://github.com/simolus3/sqlite3.dart/blob/main/sqlite3/doc/hook.md). La [documentación de drift](https://drift.simonbinder.eu/platforms/encryption/) recomienda SQLite3MultipleCiphers, que se activa con `hooks.user_defines.sqlite3.source: sqlite3mc`. Se incluye desde la primera versión aunque el cifrado quede apagado, para no cambiar de motor con datos reales dentro.

**Dos versiones quedan fijadas** por el Flutter instalado: `printing` 5.x y `sqlite3` 3.5.x. El detalle está en los [resultados de la fase 0](08-fase-0.md).

## Privacidad y cifrado

| Dato | Protección |
|---|---|
| Base de datos | Aislamiento del sistema operativo; cifrado opcional con una clave aleatoria guardada con el Android Keystore. En iOS todavía no se ofrece. El detalle está en [03](03-modelo-datos.md#cifrado-de-la-base) |
| Respaldo | Cifrado con contraseña por defecto; exportarlo sin cifrar exige confirmación |
| Fotos | Se eliminan los metadatos EXIF (incluida la ubicación GPS) al adjuntarlas. Con la base cifrada, se cifran con una subclave de su clave ([03](03-modelo-datos.md#fotos-cifradas)) |
| Placa, VIN, mecánico, dirección, notas | Marcados como sensibles; excluidos de toda exportación salvo que se incluyan a mano. En el informe de venta, placa, VIN, estaciones, talleres, mecánicos y direcciones no tienen sitio en el modelo. Las notas de los mantenimientos salen solo si se piden. Las descripciones, los síntomas y las fotos elegidas salen tal cual y podrían mostrar esos datos: la pantalla lo advierte ([fase 4](12-fase-4.md#el-informe-como-hoja-de-vida)) |
| Copia automática de Android | Desactivada: una base cifrada restaurada sin su clave sería ilegible |

La contraseña del respaldo no se puede recuperar. La app lo advierte al crearla y verifica cada respaldo abriéndolo después de escribirlo.

## Riesgos técnicos

| Riesgo | Estado |
|---|---|
| F-Droid compila desde el código fuente, y `sqlite3` descarga un binario | [Compila localmente](08-fase-0.md#compilación-de-sqlite3mc-desde-las-fuentes); falta probar en su servidor |
| Argon2id en Dart puro puede ser lento en gama baja | [Parámetros calibrados por teléfono](08-fase-0.md#argon2id-en-dart-puro); falta medir en uno real |
| iOS conserva como máximo 64 notificaciones locales pendientes | Se programan las más próximas y se renuevan al abrir la app |
| Compilar para iOS exige macOS | Android primero; iOS se compilará en CI |
