# 13. Resultados de la fase 5

Con esta fase la versión 1 queda completa. Se pueden traer tanqueadas, gastos y lecturas desde un CSV, de Rodaje o de otra app, viendo antes qué entra y qué no. Con el cifrado activo, las fotos también se guardan cifradas en el teléfono. La sincronización entre dispositivos queda para después: ver [lo que todavía no hace](#lo-que-todavía-no-hace).

## Decisiones confirmadas al empezar

- **Publicación:** con el correo que ya llevan los commits, sin reescribir el historial, y con `app.rodaje` como identificador definitivo ([fase 1](09-fase-1.md#antes-del-primer-git-push)).
- **Respaldo `.bmoto` v2:** se queda como está. Al crearlo o restaurarlo con contraseña y fotos, la pantalla dice en qué paso va ([fase 1](09-fase-1.md#2-medir-el-cifrado-y-la-restauración)).
- **Sincronización y conflictos:** fuera de la versión 1. El esquema ya la prepara: UUIDv7, reloj híbrido y `change_log`. Sus reglas siguen siendo diseño ([06](06-validaciones.md#respaldos-y-sincronización)).

## Importar desde CSV

Está en *Moto → Importar desde CSV* y lleva los datos a la moto activa.

El boceto de la pantalla está en [05](05-navegacion-wireframes.md#importar-desde-csv).

| Tema | Decisión | Motivo |
|---|---|---|
| Qué se importa | Tanqueadas, gastos y lecturas del odómetro. Del historial de Rodaje, solo las lecturas. Los demás tipos se omiten con su motivo: el combustible y los gastos tienen su propio CSV, y las lavadas, los aditivos, los mantenimientos y las fallas necesitan datos que el CSV no trae | Importar a medias un mantenimiento sin sus repuestos daría un historial que parece completo y no lo es |
| Reconocer el archivo | La interfaz `Importador` ([07](07-extensiones.md)) tiene `detectar` y `mapear`, y la vista previa es una función aparte. `ImportadorRodaje` reconoce los encabezados exactos de la exportación propia. `ImportadorGenerico` reconoce nombres de columna en español y en inglés, y cada columna se puede cambiar a mano | Un archivo propio vuelve sin preguntas; uno ajeno siempre se puede corregir |
| Leer el archivo | UTF-8 con o sin BOM, y si no lo es, Windows-1252. El separador es el más frecuente de la primera línea entre coma, punto y coma y tabulador. Comillas según RFC 4180. Hasta 8 MB | Es lo que escriben Excel en español y las apps de consumo más comunes |
| Separador decimal | Lo deciden las cifras que no dejan duda: `1,8` es coma decimal, `1.800` puede ser cualquiera de los dos. Si empatan, coma. El otro signo solo vale para agrupar miles de a tres: con coma decimal, `1.8` es un error y no 18 | En Colombia se escribe `1.234,5`; una cifra mal leída por mil no se nota a simple vista |
| Orden de la fecha | Se aceptan `aaaa-mm-dd`, `aaaa/mm/dd` y fechas con el año al final, con o sin hora. Con el año al final, el orden lo deciden las fechas que no dejan duda (`20/04` solo puede ser día y mes); si ninguna lo dice, primero el día. Se puede cambiar en la pantalla | Una app en inglés escribe `03/04/2026` por el 4 de marzo; leerla al revés pondría la fila en otro mes sin ningún aviso |
| Validar cada fila | Con las mismas revisiones del formulario (`revisarTanqueada`, `revisarGasto`, `ubicar`), en el orden del archivo y sobre una copia de la moto que ya incluye las filas anteriores. Lo que bloquea no se importa. Una advertencia se importa, y el registro queda marcado para revisar | Un archivo no puede saltarse las reglas que sí se le piden a quien escribe a mano |
| Posibles duplicados (L6) | Misma fecha y tipo, y mismo total o lectura, contra lo ya anotado y contra las filas anteriores del archivo. Un gasto también se compara con los pagos de los mantenimientos. No se importan, salvo que se pida; si se piden, quedan marcados para revisar | Importar dos veces el mismo archivo no debe duplicar nada |
| Apóstrofos | Solo en una exportación de Rodaje se quita el apóstrofo que va delante de `=`, `+`, `-`, `@`, tabulador o retorno. En un archivo ajeno se deja, porque puede ser parte del texto. El texto se guarda como texto y al exportar se vuelve a neutralizar | Revertir solo lo que la propia app añadió, sin abrir la puerta a fórmulas |
| Categorías | Por su nombre o su código. Una que no existe se guarda como Otros, y la vista previa lo dice. Un valor negativo es un reembolso | Ninguna fila se pierde por una categoría escrita distinto |
| Escribir | Una sola transacción, con cada cambio en `change_log`. Si una fila falla, no queda ninguna. Los ids (UUIDv7) se eligen en la vista previa, y el aviso de éxito ofrece deshacer todo | Lo que se ve es lo que se guarda, y un archivo equivocado se quita con un toque |

## Fotos cifradas

| Tema | Decisión | Motivo |
|---|---|---|
| Cuándo | Siempre que la base esté cifrada. No hay un interruptor aparte: *Cifrado de los datos* cifra los registros y las fotos | Un registro cifrado junto a su factura en claro protegería poco |
| Clave | Una subclave de la clave de la base, derivada con HKDF-SHA256 ([RFC 5869](https://www.rfc-editor.org/rfc/rfc5869)) e `info = rodaje/adjuntos/1`. La clave de la base sigue protegida por el Android Keystore | No se usa la misma clave para dos cosas, y no hay otra clave que guardar ni perder |
| Formato | `RDJF`, la versión (1 byte), un nonce al azar de 24 bytes, la foto cifrada con XChaCha20-Poly1305 y la etiqueta de 16 bytes. El encabezado y el nombre del archivo van como datos asociados | El mismo algoritmo de los respaldos. Un archivo cambiado de nombre o alterado no se puede leer |
| Nombre | Sigue siendo el SHA-256 de la foto limpia | La misma foto no se guarda dos veces y se sigue comprobando al leerla |
| Datos de la cámara | Se quitan antes de cifrar, como siempre | Al descifrar, la foto ya no tiene ubicación ni marca de cámara |
| Convertir las que había | Una por una. La copia nueva se escribe con un nombre propio, se lee de vuelta, se descifra si hace falta y se compara su SHA-256 con el de la anterior. Solo entonces la reemplaza con un `rename`. Una foto que no se puede descifrar se deja como está; una en claro que ya estaba dañada se cifra con sus mismos bytes | Si el teléfono se apaga, cada foto queda entera en una versión o en la otra |
| Orden al activar | Guardar la clave, cifrar las fotos y después la base | En cualquier corte, mientras quede una foto cifrada, la clave está guardada |
| Orden al desactivar | Descifrar las fotos, después la base, otra vez las que se hayan guardado mientras tanto, y al final borrar la clave | Ídem: la clave se borra cuando ya no hay nada cifrado |
| Un cambio interrumpido | Al abrir la app, las fotos se dejan como la base. Con la base en claro, las que sigan cifradas se descifran con la clave que sigue en el Keystore; sin ella no se tocan | Lo que quedó a medias se termina solo, sin pedir nada |
| Leer | La app pide los bytes y no la ruta: la miniatura, la lista del informe y el PDF reciben la foto ya descifrada y comprobada, leída en otro isolate | Ninguna pantalla tiene que saber si la foto está cifrada |
| Respaldos | El `.bmoto` lleva las fotos dentro del paquete, que protege su propia contraseña. Al restaurar quedan como la base: cifradas si lo está | El respaldo se sigue pudiendo abrir en otro teléfono, que no tiene esta clave |

## Qué se comprobó

- **Importar:**
  - Un archivo propio vuelve igual, incluido un texto que empezaba por `=`.
  - Faltan columnas.
  - Decimales con coma y miles con punto, `1.8` con coma decimal y la decisión por las cifras sin duda.
  - Fechas que no existen, ilegibles, vacías, futuras y con el mes primero.
  - Duplicados en el archivo y contra lo guardado, una lectura que retrocede, categorías, reembolsos y cifras en cero.
  - En la base: el orden y los ids, `change_log`, que una fila fallida no deje ninguna, y deshacer.
  - En la pantalla: la vista previa antes de escribir, un archivo ilegible, cambiar el separador o el orden de la fecha, y con el texto al 200 %.
- **Fotos:**
  - Con el cifrado activo, el archivo no tiene la firma de un JPEG (`FF D8 FF`) ni la de un PNG (`89 50 4E 47`), ni los bloques `JFIF`, `Exif`, `IHDR`, `IDAT` o `IEND`, ni los marcadores que llevan los metadatos de las imágenes de prueba.
  - Al quitar el cifrado vuelve el archivo idéntico, byte por byte.
  - Sin la clave, con otra, con otro nombre o alterado, no se lee.
  - Un cambio interrumpido se lee mezclado y se termina.
  - Activar y desactivar con un corte en medio deja las fotos como la base al abrir.
  - En la app completa se ve la misma foto antes, durante y después.
  - El respaldo lleva las fotos legibles y al restaurar sobre una base cifrada vuelven cifradas.
  - El PDF recibe la foto en claro.
- La subclave reproduce el caso 1 de la RFC 5869. El cifrado síncrono da los mismos bytes que el que usan los respaldos.
- La app pasa 438 pruebas, el motor 133 y el verificador 46 comprobaciones. El verificador de arquitectura no encuentra capas cruzadas. Cada commit de la fase, revisado por separado en un clon limpio, tiene el formato al día, compila sin avisos, respeta las capas y pasa todas las pruebas.
- **APK de release:** pide los mismos cuatro permisos que en la fase 4 (notificaciones, arranque, vibración y el permiso interno de `androidx`) y ninguno de Internet. Solo la actividad principal y el receptor de `profileinstaller` están exportados; los proveedores de archivos de las fotos y de `printing`, no.
- **El emulador de uso diario:** su base está en claro y no tiene fotos, así que al abrir no hay nada que convertir. La app que corre allí recibió el código nuevo con la recarga en caliente, sin reinstalarla.

## Pendiente en un teléfono real

Se suma a las listas de las fases [1](09-fase-1.md#validación-en-un-teléfono-real), [2](10-fase-2.md#pendiente-en-un-teléfono-real), [3](11-fase-3.md#pendiente-en-un-teléfono-real) y [4](12-fase-4.md#pendiente-en-un-teléfono-real).

- [ ] Activar y quitar el cifrado con unas cien fotos, y medir cuánto tarda. En un computador, cifrar una foto de 300 KB toma unos 30 ms.
- [ ] Importar el CSV que exporta otra app de consumo, en español y en inglés.
- [ ] Recorrer *Importar desde CSV* con TalkBack.

## Lo que todavía no hace

- **Sincronizar entre dispositivos** ni resolver conflictos. Fuera de la versión 1.
- **Importar mantenimientos, fallas, lavadas o aditivos.** El CSV no trae sus repuestos, productos ni detalles.
- **Ocultar el nombre de una foto cifrada.** Sigue siendo el SHA-256 de la foto: quien ya tenga esa misma foto puede comprobar que está en el teléfono, pero no puede ver ninguna otra.
- **Cifrado en iOS.**
- Siguen abiertos el consumo en el informe, las letras fuera de Latin-1 en el PDF, recuperar una base cifrada sin su clave y los precios en línea ([fase 4](12-fase-4.md#lo-que-todavía-no-hace)).
