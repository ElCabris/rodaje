# 12. Resultados de la fase 4

Ya se puede estimar un rango de precio de venta con anuncios anotados a mano, compartir un informe en PDF con solo lo elegido, exportar el historial, los gastos o las tanqueadas a CSV y cifrar los registros en el teléfono. Quedan abiertos algunos [límites conocidos](#lo-que-todavía-no-hace).

## Decisiones tomadas al construir

| Tema | Decisión | Motivo |
|---|---|---|
| Respaldo lento con contraseña y fotos | Se acepta la espera en la versión 1 y se muestra en qué paso va. El detalle está en la [fase 1](09-fase-1.md#2-medir-el-cifrado-y-la-restauración) | Una biblioteca nativa o cifrar por partes solo se justifican si el teléfono real lo exige |
| Rango de venta | 0–2 anuncios vigentes: sin cifra; 3–4: mínimo y máximo; 5 o más: percentiles 25 y 75; 8 o más, todos con km: cada precio llevado a los km de la moto con la pendiente de Theil-Sen. Fórmulas y vectores en [4.6](04-matematica.md#46-valoración-para-la-venta) | Pocos datos no aguantan un percentil, y la pendiente necesita varios puntos |
| Anuncios vigentes | Hasta 180 días, no del futuro y a no más de 2 años del modelo de la moto. Cada uno que no cuenta dice por qué | Un precio viejo o de otro modelo engaña sin que se note |
| Ajustes al precio | Los declara el dueño, entre −50 % y +50 %, y cada uno sale en su propio renglón. Se guardan en `vehicle_specs` (`sale.adjustments`) | El estado de la moto lo conoce él; esconder el ajuste dentro del rango lo haría pasar por mercado |
| Valor e inversión | Siempre en bloques separados, en la pantalla y en el PDF. Desde la [hoja de vida](#el-informe-como-hoja-de-vida), en el PDF van en secciones distintas | Lo invertido no sube el precio por sí solo |
| Modelo del informe | `armarInforme` recibe todo y devuelve un `InformeVenta` que **no tiene campos** para placa, VIN, estaciones, talleres, mecánicos ni direcciones. El generador solo ve ese modelo | No se puede tapar mal lo que nunca llega |
| Notas en el informe | Solo las de los mantenimientos, apagadas por defecto | Son lo único privado que tiene sentido para un comprador |
| Secciones omitidas | El aviso del principio las nombra y en su lugar dice «El propietario omitió esta sección.». Pedir fotos sin elegir ninguna es omitirlas. La valoración que falta [no se cuenta como omitida](#el-informe-como-hoja-de-vida) | El comprador debe saber que falta algo |
| Datos declarados | El aviso del principio y el pie de cada página lo dicen | Así no se pierde aunque se imprima una sola hoja |
| Precio de compra | No sale en el informe, y el bloque de inversión lo dice | Le daría al comprador el piso de la negociación |
| Fuente del PDF | Helvetica, que trae todo lector de PDF, sin descargar nada. Los guiones y comillas tipográficos se cambian por sus equivalentes; lo que no está en Latin-1 sale como `?` | Cubre el español sin incluir una fuente ni usar la red |
| Vista previa | Muestra el mismo archivo que se guarda o se comparte desde ella | Lo que se ve es lo que se entrega |
| Compartir | Guardar con el selector del sistema, o compartir desde la vista previa | La app no necesita permisos de almacenamiento. `printing` solo añade un `FileProvider` no exportado |
| CSV | Un archivo por conjunto, RFC 4180, comas, punto decimal, UTF-8 con BOM y fin de línea CRLF. Un texto que empieza por `=`, `+`, `-`, `@`, tabulador o retorno lleva un apóstrofo delante; los números de la app no | Excel lo abre bien en español y nada se ejecuta como fórmula; un reembolso sigue siendo un número negativo |
| Privado en el CSV | Notas y estaciones solo si se piden. Placa, VIN, mecánico y direcciones nunca. El nombre del archivo no lleva el apodo | El archivo puede terminar en cualquier parte |
| Cifrado | Opcional, con SQLite3MultipleCiphers (ChaCha20) y una clave de 256 bits al azar, envuelta por una llave AES del Android Keystore y guardada en `noBackupFilesDir`. El detalle está en [03](03-modelo-datos.md#cifrado-de-la-base) | Nadie tiene que recordar una contraseña, y la clave no sale del teléfono |
| Si está cifrada | Lo dice la cabecera del archivo, no un ajuste | Un ajuste podría quedar desincronizado y abrir con la clave equivocada |
| Cambiar el cifrado | Sobre una copia, que se abre con la clave nueva y se compara fila por fila antes de reemplazar el original con un `rename`. Las copias de migración y de restauración se convierten con la base | Si algo falla queda la base de antes, entera, y ninguna copia queda en claro |
| La clave, antes | Se guarda antes de tocar ningún archivo, y al descifrar se borra solo cuando la base ya está en claro | Un corte en medio no deja una base cifrada sin su clave |
| Fotos | No se cifran, y la pantalla lo dice antes de cifrar. Cambió en la [fase 5](13-fase-5.md#fotos-cifradas): ahora se cifran con la base | Cifrarlas obligaría a reescribir cada foto en cada cambio |
| iOS | La opción no aparece | Todavía no hay un llavero para iOS |

## Qué se comprobó

- **Valoración:** sus fórmulas están en [4.6](04-matematica.md#46-valoración-para-la-venta). El verificador tiene siete casos con trece anuncios ficticios, entre ellos uno con el ajuste por km: 46 comprobaciones superadas. El motor los reproduce exactos: 133 pruebas.
- **Privacidad:** [`test/privacidad`](../test/privacidad/marcadores_test.dart) siembra marcadores en placa, VIN, apodo, taller, mecánico, dirección, notas, estación y fuente del anuncio, desde una base real. Ninguno aparece en el PDF con todas las secciones, ni en el comprimido que se comparte, ni en ninguno de los tres CSV. Como control, lo que sí se comparte aparece en el mismo archivo, y la nota del mantenimiento aparece cuando se pide.
- **PDF:** se revisa su texto, no solo que exista. Las pruebas leen los flujos del archivo, también comprimidos: el aviso, las secciones omitidas, el rango con y sin ajustes, la inversión aparte, una foto que no se pudo leer y un emoji que no rompe nada.
- **Informe desde la interfaz:** quitar las reparaciones pendientes y elegir una de dos fotos. El PDF guardado dice qué se omitió, trae la foto elegida y no trae la nota, el taller, el mecánico ni el apodo. Con las notas encendidas, sí trae la nota. La vista previa guarda el mismo archivo.
- **CSV desde la interfaz:** un aditivo con el producto `=SUMA(A1:A9)` sale como `'=SUMA(A1:A9)`, y la nota solo cuando se pide.
- **Cifrado:** de en claro a cifrada y de vuelta, con las mismas huellas en la base y en sus dos copias. También se probó:
  - preparar con la base abierta;
  - un cambio en medio, que no reemplaza nada;
  - un diario pendiente;
  - la clave equivocada;
  - un intento interrumpido, que se termina;
  - una escritura justo antes de cerrar, que no se pierde.

  Restaurar un respaldo sobre la base cifrada la deja cifrada, incluida la copia `.antes-de-restaurar`.
- **A 200 %:** el informe, la valoración y el cifrado no cortan nada.
- La app pasa 390 pruebas, el motor 133 y el verificador 46 comprobaciones. Cada uno de los commits de la fase compila, respeta las capas y pasa todas las pruebas por separado.
- **APK de release:** pide los mismos cuatro permisos que antes y ninguno de Internet. `printing` solo añade un proveedor de archivos no exportado.
- **En un emulador aparte** (Android 15), sin tocar los datos del emulador de uso diario: las cuatro pruebas de integración pasan. Son el flujo completo, los avisos, la base cifrada y el cifrado con la clave del Android Keystore.

  La primera vez, el flujo completo falló: crear un respaldo con contraseña decía «No se pudo completar» en el teléfono. El aviso de avance se iba al otro isolate junto con el trabajo y arrastraba la pantalla, que no se puede enviar. En las pruebas unitarias el aviso era una simple lista, así que no se notaba. Ahora hay una prueba que lo reproduce, y la corrección está en su propio commit.

## El informe como hoja de vida

Después de la versión 1.1 el informe cambió para contar la historia de la moto, sin tocar el esquema, los permisos ni las fórmulas.

| Tema | Decisión | Motivo |
|---|---|---|
| Datos del mantenimiento | Una consulta propia trae tipo, trabajos, repuestos y descripción, cada uno en su campo. El `detalle` del historial y del CSV sigue igual | Ese texto elige uno solo: si hay trabajos, oculta los repuestos y la descripción, y no distingue limpiar de cambiar |
| Lo que costó cada repuesto | No tiene campo en el modelo | El dinero sale solo si se incluye lo financiero |
| Lo que se encontró en un trabajo | No se lee: la consulta solo dice si existe, y el PDF avisa que hay observaciones que no se muestran | Es texto privado, pero callarlo escondería que hay algo |
| Mantenimientos por bloques | Columnas alineadas, sin tabla. Los bloques cortos no se parten entre páginas; los largos, sí | La fila de una tabla de `pdf` no se parte. Con una nota más larga que la página daba error y, sin aserciones, creaba páginas sin fin |
| Consumo | Las cifras de la pantalla de consumo. El periodo va del llenado que abre el primer tanque válido al que cierra el último | No hay un segundo cálculo que se pueda desviar |
| Consumo antiguo | Con más de 90 días o 1.000 km entre la última medición y la última lectura, o más de 90 días hasta la fecha del informe, el PDF dice hasta cuándo se midió. La calidad se refiere siempre al periodo medido | «Definitivo» habla del cálculo, no de si la moto consume hoy lo mismo |
| Gastos sin anotar | «Sin anotar» si ese año no hay ninguno del grupo; `$ 0` solo si se anotó en cero | No anotar un gasto no es no haberlo tenido |
| Valoración | Apagada, y bloqueada con menos de 3 anuncios. Si falta, el PDF solo dice que no la incluye | El comprador no tiene por qué saber cuántos anuncios se anotaron |
| Resumen | Se arma con las secciones que ya trae el modelo | De una sección omitida no hay dato que mostrar |
| Número de mantenimientos | Sale con el historial, y ya no en la información general | Revelaba algo de una sección omitida |
| Pendientes | Fallas y mantenimientos vencidos por separado. Distingue no tener planes, no tener nada vencido y no tener con qué saberlo | «No hay reparaciones pendientes» parecía decir que todo estaba al día |
| Fotos | Dos columnas; cada factura, sola y a todo el ancho. Se marca al elegir la foto y vale solo para ese informe | Una factura en media columna no se lee, y la app no guarda qué foto lo es |
| Privacidad | Se excluyen los datos anotados en sus campos. El PDF y la pantalla ya no prometen nada sobre las fotos ni los textos libres | Una foto o una descripción pueden mostrar la placa o el taller |

**Qué se comprobó:**

- **De la base al PDF:** un mantenimiento con dos trabajos, dos repuestos y descripción sale completo, y limpiar y cambiar la misma pieza se leen distinto. También se probó sin fotos, sin planes, sin tanqueadas, con 2 anuncios, con 100 mantenimientos y con un consumo antiguo y otro reciente.
- **Textos de 5.000 caracteres** en la nota, la descripción y el síntoma, con palabras numeradas: no falta ninguna. Se repitió en un binario de Linux en modo release, que no lleva aserciones: 144 documentos con el corte a distintas alturas de la página, sin texto perdido.
- **Privacidad:** los marcadores cubren los hallazgos, el precio del galón y el costo de los repuestos. Además, cada sección incluida sola no trae nada de las demás.
- **A la vista:** un informe de ejemplo con datos ficticios, uno de 100 mantenimientos, uno vacío y uno con facturas, convertidos a imágenes. Ninguna palabra sale de los márgenes ni queda encima de otra.

## El emulador de uso diario

El 21 de diciembre de 2026, el emulador que guarda los datos de uso diario se cerró dos veces por falta de memoria. La primera fue con cuatro verificaciones en paralelo; al reabrirlo, el emulador esperaba el diálogo del informe de fallos y hubo que apartar el volcado. La segunda, cuando un emulador de pruebas y una compilación coincidieron con él abierto. Desde entonces, las pruebas en dispositivo se hacen con ese emulador cerrado y de a una tarea pesada.

Para comprobar que nada se perdió:

- Sus discos se revisaron en modo de solo lectura (`qemu-img check`). No hay errores, salvo un clúster perdido que no toca datos.
- Se copió la base antes de instalar la versión con la corrección del respaldo. Después de que la app la abriera, se comparó tabla por tabla con esa copia: mismo esquema (39 objetos, versión 2), y mismas filas y mismo contenido en las 24 tablas. `integrity_check` da `ok` y `foreign_key_check` no encuentra violaciones.
- Un respaldo con contraseña se creó, se comprobó y se guardó sin errores. Solo cambió la tabla de ajustes, con dos filas que recuerdan el último respaldo.

## Antes de publicar

Ya decidido: se publica con el correo actual, sin reescribir el historial, y con el identificador `app.rodaje` ([fase 1](09-fase-1.md#antes-del-primer-git-push)).

## Pendiente en un teléfono real

Se suma a las listas de las fases [1](09-fase-1.md#validación-en-un-teléfono-real), [2](10-fase-2.md#pendiente-en-un-teléfono-real) y [3](11-fase-3.md#pendiente-en-un-teléfono-real).

- [ ] Medir el respaldo con contraseña y fotos. Si tarda mucho más que en el emulador, retomar la biblioteca nativa o el cifrado por partes.
- [ ] Cifrar y descifrar una base con meses de datos, y medir cuánto tarda.
- [ ] Compartir el PDF con otra app y abrirlo en otro lector.
- [ ] Recorrer *Vender o compartir* y *Cifrado de los datos* con TalkBack.

## Lo que todavía no hace

- **Importar CSV**: llegó con la [fase 5](13-fase-5.md#importar-desde-csv).
- **Consumo en el informe**: llegó con la [hoja de vida](#el-informe-como-hoja-de-vida).
- **Recordar qué foto es una factura.** Se marca en cada informe.
- **Letras fuera de Latin-1 en el PDF.** Un nombre en otro alfabeto sale con `?`. Hace falta incluir una fuente.
- **Cifrado en iOS.** Las fotos se cifran desde la [fase 5](13-fase-5.md#fotos-cifradas).
- **Recuperar una base cifrada sin su clave.** Si el teléfono pierde la llave del Keystore, solo queda restaurar un respaldo.
- **Precios en línea.** La valoración usa solo los anuncios que anota el dueño.
