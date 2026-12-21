# 8. Resultados de la fase 0

Medido el 2026-12-21 con Flutter 3.44.7, Dart 3.12.2, un Intel i5-11400H y un emulador Android 15 (x86_64). **No se probó en ningún teléfono físico.**

## Compatibilidad de versiones

Todo el stack previsto resuelve junto con Dart 3.12.2, con dos límites:

| Paquete | Versión | Motivo |
|---|---|---|
| `printing` | 5.16.0 | La serie 6.x exige Dart ≥ 3.13 |
| `sqlite3` | 3.5.2 | Desde 3.6 necesita `meta ^1.19`; Flutter 3.44 fija `meta 1.18.0` |

El resto admite su versión más reciente. Ambos límites deberían desaparecer al actualizar Flutter.

## Cifrado con SQLite3MultipleCiphers

| Comprobación | Resultado |
|---|---|
| Motor cargado en Linux y Android | sqlite3mc 2.5.0 (SQLite 3.53.4), cifrado `chacha20` |
| Archivo cifrado sin texto legible | Sí, en ambos |
| `VACUUM INTO` de una base cifrada | La copia queda cifrada con la misma clave |
| Clave errada o ausente | Se rechaza sin modificar el archivo |

`configurarConexion` se niega a abrir si `PRAGMA cipher` no responde. Dart puede recurrir en silencio al SQLite del sistema cuando el propio no carga; con ese, `PRAGMA key` no haría nada y los datos quedarían en claro.

## Compilación de sqlite3mc desde las fuentes

Funciona con los *build hooks*, sin cambiar código. Por defecto se usa el binario publicado, que `package:sqlite3` verifica por SHA-256. Para compilarlo aquí:

1. `./tool/obtener_sqlite3mc.sh` descarga la misma versión y verifica su SHA-256.
2. En `pubspec.yaml`, se cambia `source: sqlite3mc` por:

   ```yaml
   source: source
   path: third_party/sqlite3mc/sqlite3mc_amalgamation.c
   ```

| Resultado | Detalle |
|---|---|
| Linux | Las 27 pruebas de base de datos pasan (54 s, compilación incluida) |
| Android | APK para arm64, armv7 y x86_64 (94 s), con NDK 28.2 |
| Páginas de 16 KB | Las tres bibliotecas están alineadas a `0x4000` |

Queda pendiente probarlo en el servidor de F-Droid, y ejecutar en un dispositivo el APK compilado así: solo se inspeccionó.

## Argon2id en Dart puro

Mediana de tres ejecuciones, `p = 1`. `cryptography` y `pointycastle` coinciden con el `argon2` de referencia.

| Memoria, iteraciones | `cryptography`, escritorio | `pointycastle`, escritorio | `cryptography`, emulador |
|---|---|---|---|
| 19 MiB, 2 | 102 ms | 131 ms | 132 ms |
| 32 MiB, 2 | 181 ms | 230 ms | 224 ms |
| 64 MiB, 2 | 345 ms | 463 ms | 390 ms |
| 64 MiB, 3 | 526 ms | 680 ms | 578 ms |

El emulador usa el procesador del computador: demuestra que funciona en Android, no lo que tarda un teléfono barato. Si uno de gama baja fuera 10 veces más lento (**supuesto sin medir**), 19 MiB tardaría cerca de 1 s y 64 MiB con 3 iteraciones, más de 5 s.

**Decisión:** `cryptography`, con parámetros calibrados en cada teléfono.

- **Mínimo:** 19 MiB y 2 iteraciones. Nunca se baja de ahí, aunque tarde.
- **Preferido:** 64 MiB y 3 iteraciones.
- Al crear un respaldo se mide el mínimo y se elige el escalón más alto de la tabla cuyo tiempo previsto no pase de 1,5 s.
- Los parámetros se guardan en la cabecera del respaldo, así que otro teléfono puede abrirlo.
- Al leer se rechazan más de 256 MiB o 10 iteraciones: un archivo malicioso podría agotar la memoria.
- Se ejecuta en otro *isolate* para no congelar la pantalla.

**Pendiente:** medir en un teléfono real de gama baja antes de publicar el formato de respaldo:

```
flutter run --profile -t tool/medir_argon2.dart
```

## Esquema y auditoría

- La base creada por drift se compara objeto por objeto con `docs/schema.sql`, y con el volcado congelado en `drift_schemas/`. Añadir una columna sin su migración hace fallar las pruebas.
- Toda escritura pasa por `Escritor`, que guarda el dato y su renglón en `change_log` en la misma transacción. Las pruebas provocan fallos en cada extremo y comprueban que no queda ni uno ni otro.
- Al cambiar un detalle (`fuel_fills`, `wash_details`…) también avanza la versión de su registro en `entries`, que es la que se sincroniza.
