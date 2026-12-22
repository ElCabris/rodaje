# 2. Módulos y responsabilidades

La columna «§» indica la sección de los requisitos que cubre cada módulo.

## Motor (`packages/motor`, Dart puro)

| Módulo | Recibe | Entrega | § |
|---|---|---|---|
| `unidades` | Cantidad y unidad | Metros, mililitros, centésimas; conversión exacta | 13 |
| `odometro` | Tramos de tablero y lecturas | Distancia real, interpolación entre fechas, km/día | 1, 15 |
| `consumo` | Tanqueadas ordenadas, capacidad del tanque | Ventanas con calidad, promedio, autonomía | 3 |
| `intervalos` | Planes, última intervención, km y fecha actuales | Estado, km y días restantes, fecha prevista | 5 |
| `costos` | Líneas de costo, periodo, filtros | Caja, costo causado, costo por km, TCO, proyección | 2, 9 |
| `anomalias` | Resultados de los anteriores | Alertas con evidencia, causas y acciones | 7, 10 |
| `valoracion` | Comparables, ajustes declarados | Rango o «datos insuficientes» | 11 |
| `validacion` | Registro candidato y sus vecinos | Errores que bloquean, advertencias que informan | 15 |

Contrato común de resultados: `valor`, `calidad`, `n` (tamaño de muestra), `periodo` y `registros` (los identificadores usados). Así cualquier cifra de la interfaz puede responder «¿de dónde sale esto?».

## Funcionalidades (`lib/features`)

| Módulo | Responsabilidad | No hace | § |
|---|---|---|---|
| `garage` | Motos, perfil versionado, cambio de tablero, moto activa | Calcular consumo | 1 |
| `timeline` | Orden y validación de todos los registros, historial, borrado con deshacer, lectura de odómetro | Conocer el detalle de cada tipo | 1, 15 |
| `fuel` | Captura rápida, historial y gráficos de tanqueadas | Crear gastos aparte: el costo es parte de la tanqueada | 3 |
| `expenses` | Gastos, lavadas, aditivos, reembolsos, prorrateo | Volver a sumar costos de taller | 2 |
| `maintenance` | Intervenciones, tareas, repuestos, fallas, adjuntos | Decidir cuándo toca la próxima | 4 |
| `planner` | Planes, estados, notificaciones, reprogramación | Registrar la intervención | 5 |
| `documents` | Vigencia de documentos periódicos, multas y su estado, avisos de vencimiento ([14](14-documentos-y-multas.md)) | Consultar entidades; guardar dinero fuera de `cost_lines` | — |
| `specs` | Ficha técnica, valores propios, paquetes de modelo | Guardar valores sin fuente como si fueran del fabricante | 6 |
| `analysis` | Panel de rendimiento, costo/km, comparar periodos, alertas | Diagnosticar | 7, 9, 10 |
| `tips` | Consejos filtrados por tipo de moto y clima de uso | Usar datos externos | 8 |
| `report` | Informe de venta, valoración, selección y anonimización | Consultar precios en línea | 11 |
| `dashboard` | Componer tarjetas de los demás módulos | Tener cálculos propios | 12 |
| `settings` | Región, unidades, tema, privacidad, respaldo, sync | — | 13, 14 |

## Infraestructura (`lib/data`)

| Módulo | Responsabilidad |
|---|---|
| `db` | Esquema, migraciones, DAOs, escritura en `change_log` dentro de cada transacción |
| `adjuntos` | Fotos nombradas por su SHA-256, limpieza de EXIF y demás metadatos, cifrado cuando la base está cifrada, borrado de las que nadie usa |
| `avisos` | Notificaciones locales. `lib/avisos.dart` decide cuáles a partir de los datos |
| `csv` | Escribir y leer CSV: codificación, separador y comillas. Al exportar neutraliza celdas que empiezan por `=`, `+`, `-` o `@`. Reconocer, mapear y revisar lo importado vive en `features/report/domain/importar.dart` |
| `pdf` | Informe vectorial a partir de un modelo **ya anonimizado** |
| `respaldo` | Crear, verificar y restaurar |
| `sync` | Interfaz `DestinoSync` (`listar`, `leer`, `escribir`) y un adaptador por servicio |

La anonimización ocurre antes de generar el PDF: el generador recibe un modelo que no contiene los campos ocultos. No se tapan datos con un recuadro encima.

## Composición

`lib/composicion.dart` es el único sitio que une las interfaces de `domain` con sus implementaciones. Las pantallas piden los datos ahí y no conocen drift. `lib/rutas.dart` y `lib/armazon.dart` arman la navegación. Ninguno pertenece a una capa.

## Reglas de dependencia

- Una funcionalidad no importa la capa `presentation` ni `data` de otra; se comunican por interfaces de `domain`.
- El dominio de `timeline` lo usan todas: ubicar un registro es igual para una tanqueada que para una lavada. Aparte de eso, `dashboard` y `report` son los únicos que leen de varias funcionalidades.
- Una prueba en CI analiza los `import` y falla si se rompe alguna regla.
