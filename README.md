# Rodaje

Aplicación móvil open source y offline-first para llevar el historial técnico, operativo y financiero de una o varias motocicletas.

**Estado:** versión 1.2.0-beta. Se puede registrar el uso diario (tanqueadas, gastos, odómetro) y los mantenimientos con sus repuestos y facturas, ver el consumo y el costo por km, compararlo entre periodos, saber cuánto cuesta tener la moto, revisar alertas con su sustento, saber qué le toca a cada moto y respaldar o restaurar todo. Para vender, se puede estimar un rango de precio con anuncios anotados, compartir un informe en PDF que sirve como hoja de vida de la moto y exportar a CSV. El informe lleva los mantenimientos con sus repuestos y, si se elige, el consumo, el dinero, la valoración y las fotos; deja fuera los datos anotados como placa, VIN, taller o estación. Se pueden traer tanqueadas, gastos y lecturas desde un CSV de Rodaje o de otra app, con una vista previa antes de guardar. Los registros y las fotos se pueden cifrar en el teléfono. Desde la 1.1 lleva la vigencia del SOAT, la tecnomecánica y otros documentos, con avisos antes de que venzan, y las multas con su estado. Todo se anota a mano: la app no consulta el SIMIT ni el RUNT, ni usa Internet. Todavía no se ha probado en un teléfono físico.

## Documentos

1. [Arquitectura y matriz offline / online](docs/01-arquitectura.md)
2. [Módulos y responsabilidades](docs/02-modulos.md)
3. [Modelo de datos y migraciones](docs/03-modelo-datos.md) · [`schema.sql`](docs/schema.sql)
4. [Especificación matemática](docs/04-matematica.md)
5. [Navegación y wireframes](docs/05-navegacion-wireframes.md)
6. [Validaciones y casos borde](docs/06-validaciones.md)
7. [Puntos de extensión](docs/07-extensiones.md)
8. [Resultados de la fase 0](docs/08-fase-0.md)
9. [Resultados de la fase 1](docs/09-fase-1.md)
10. [Resultados de la fase 2](docs/10-fase-2.md)
11. [Resultados de la fase 3](docs/11-fase-3.md)
12. [Resultados de la fase 4](docs/12-fase-4.md)
13. [Resultados de la fase 5](docs/13-fase-5.md)
14. [Documentos y multas (versión 1.1)](docs/14-documentos-y-multas.md)

El esquema, las fórmulas y los umbrales se comprueban con (requiere `pip install -r docs/verificacion/requirements.txt`):

```
python3 docs/verificacion/verificar_spec.py
```

## Desarrollo

Requiere Flutter 3.44 (Dart 3.12). Android es la primera plataforma.

```
flutter pub get
flutter analyze && flutter test
cd packages/motor && dart pub get && dart analyze && dart test
```

Después de cambiar un archivo `.drift` hay que regenerar el código, que se incluye en el commit:

```
dart run build_runner build
```

Los textos de la app están en `lib/l10n/app_es.arb`; al cambiarlos hay que ejecutar `flutter gen-l10n`.

Las reglas para contribuir están en [`CONTRIBUTING.md`](CONTRIBUTING.md).

### Compartir un APK

Un APK para instalar en otros teléfonos se firma con la clave de publicación, que nunca entra al repositorio. Android solo acepta una actualización firmada con la misma clave: si se pierde, quien tenga la app tendría que desinstalarla, y perder sus datos, para instalar la siguiente versión. Guárdala con una copia fuera del computador.

```
keytool -genkeypair -keystore rodaje-publicacion.jks -storetype PKCS12 \
  -alias rodaje -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Rodaje"
```

El archivo `key.properties` dice dónde está y con qué se abre:

```
storeFile=/ruta/absoluta/rodaje-publicacion.jks
storePassword=…
keyAlias=rodaje
keyPassword=…
```

```
RODAJE_FIRMA=/ruta/a/key.properties flutter build apk --release
```

Sin `RODAJE_FIRMA` ni `android/key.properties`, el release se firma con la clave de depuración, que sirve para probar pero no para compartir. Antes de publicar un APK, compara su certificado con `apksigner verify --print-certs`.

## Diferencias con los requisitos originales

| Requisito | En el diseño | Motivo |
|---|---|---|
| TCO = compra + … + depreciación | (compra − valor actual) + gastos | Sumar ambas cuenta la moto dos veces |
| Cifrado tipo SQLCipher | SQLite3MultipleCiphers | Es lo que recomienda drift, no enlaza OpenSSL en Android y sigue versiones más recientes de SQLite |
| Estados `pendiente`, `próximo`, `vencido` | Se añade `sin base` | Sin última fecha conocida, el vencimiento sería inventado |
| Rangos de consumo por cilindraje | Solo historial propio o fuente citada | Los requisitos prohíben datos inventados |
| Recordatorios por km | Aviso en la fecha prevista según km/día, contada desde la última lectura | El teléfono no conoce el odómetro |
| Valoración automática para la venta | Rango a partir de 3 comparables registrados | No hay una fuente abierta de precios confiable |
| Estado del SOAT, la tecnomecánica y las multas | Lo anota el usuario y el informe lo marca como declarado | Consultar el SIMIT o el RUNT exigiría Internet y extraer datos de sus páginas |

## Orden de construcción

| Fase | Resultado utilizable |
|---|---|
| 0. Base | Repositorio, CI, esquema v1, motor con los vectores en verde y riesgos técnicos probados |
| 1. Uso diario | Moto, tanqueadas, gastos, odómetro, consumo, inicio y respaldo a archivo |
| 2. Taller | Mantenimientos, repuestos, adjuntos, planificador y notificaciones |
| 3. Análisis | Costo por km, TCO, comparación de periodos, alertas y consejos |
| 4. Compartir | Informe PDF, anonimización, valoración, CSV y cifrado de la base |
| 5. Cierre de la versión 1 | Importar CSV y cifrar las fotos en el teléfono |
| 1.1 Documentos y multas | Vigencia de documentos con avisos, multas con su estado y su pago en los gastos, en el informe, el respaldo y el CSV |

El respaldo va en la fase 1 porque nadie debería registrar datos reales sin poder recuperarlos.

**Fuera de la versión 1.** La sincronización entre varios teléfonos y la resolución de conflictos quedan para después. El esquema ya trae lo que necesitan (UUIDv7, reloj lógico y `change_log`), pero ninguna pantalla las ofrece. Mientras tanto, los datos pasan de un teléfono a otro con un respaldo `.bmoto`. Ese formato se queda en su versión 2 y muestra el progreso por pasos al crear o restaurar ([decisión](docs/09-fase-1.md#2-medir-el-cifrado-y-la-restauración)).

## Licencia

Rodaje es software libre: puedes redistribuirlo y modificarlo según los términos de la GNU General Public License publicada por la Free Software Foundation, en su versión 3 o cualquier versión posterior (`GPL-3.0-or-later`). Se distribuye sin garantía alguna. El texto completo está en [`LICENSE`](LICENSE).
