# Rodaje

Aplicación móvil open source y offline-first para llevar el historial técnico, operativo y financiero de una o varias motocicletas.

**Estado:** diseño previo. Todavía no hay código de producto.

## Documentos

1. [Arquitectura y matriz offline / online](docs/01-arquitectura.md)
2. [Módulos y responsabilidades](docs/02-modulos.md)
3. [Modelo de datos y migraciones](docs/03-modelo-datos.md) · [`schema.sql`](docs/schema.sql)
4. [Especificación matemática](docs/04-matematica.md)
5. [Navegación y wireframes](docs/05-navegacion-wireframes.md)
6. [Validaciones y casos borde](docs/06-validaciones.md)
7. [Puntos de extensión](docs/07-extensiones.md)

El esquema, las fórmulas y los umbrales se comprueban con (requiere `pip install -r docs/verificacion/requirements.txt`):

```
python3 docs/verificacion/verificar_spec.py
```

## Diferencias con los requisitos originales

| Requisito | En el diseño | Motivo |
|---|---|---|
| TCO = compra + … + depreciación | (compra − valor actual) + gastos | Sumar ambas cuenta la moto dos veces |
| Cifrado tipo SQLCipher | SQLite3MultipleCiphers | Es lo que recomienda drift, no enlaza OpenSSL en Android y sigue versiones más recientes de SQLite |
| Estados `pendiente`, `próximo`, `vencido` | Se añade `sin base` | Sin última fecha conocida, el vencimiento sería inventado |
| Rangos de consumo por cilindraje | Solo historial propio o fuente citada | Los requisitos prohíben datos inventados |
| Recordatorios por km | Aviso en la fecha prevista según km/día | El teléfono no conoce el odómetro |
| Valoración automática para la venta | Rango a partir de 3 comparables registrados | No hay una fuente abierta de precios confiable |

## Orden de construcción

| Fase | Resultado utilizable |
|---|---|
| 0. Base | Repositorio, CI, esquema v1, motor con los vectores en verde y riesgos técnicos probados |
| 1. Uso diario | Moto, tanqueadas, gastos, odómetro, consumo, inicio y respaldo a archivo |
| 2. Taller | Mantenimientos, repuestos, adjuntos, planificador y notificaciones |
| 3. Análisis | Costo por km, TCO, comparación de periodos, alertas y consejos |
| 4. Compartir | Informe PDF, anonimización, valoración, CSV y cifrado de la base |
| 5. Varios dispositivos | Sincronización opcional y resolución de conflictos |

El respaldo va en la fase 1 porque nadie debería registrar datos reales sin poder recuperarlos.

## Licencia

Rodaje es software libre: puedes redistribuirlo y modificarlo según los términos de la GNU General Public License publicada por la Free Software Foundation, en su versión 3 o cualquier versión posterior (`GPL-3.0-or-later`). Se distribuye sin garantía alguna. El texto completo está en [`LICENSE`](LICENSE).
