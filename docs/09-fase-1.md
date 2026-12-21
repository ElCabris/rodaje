# 9. Resultados de la fase 1

La app ya sirve para el uso diario: crear motos, registrar tanqueadas, gastos, lavadas, aditivos y odómetro, cambiar el tablero, ver el consumo y respaldar o restaurar todo.

## Decisiones tomadas al construir

| Tema | Decisión | Motivo |
|---|---|---|
| Orden dentro del día | Se deduce del odómetro. Los registros dejan huecos de 1.000 en `day_seq` y solo se renumera el día cuando se agotan | Anotar algo antiguo no debe tocar los demás registros |
| Día de un cambio de tablero | Se prueban los dos tableros y gana el que da menos objeciones | Ese día son válidas lecturas de ambos |
| Cambio de tablero anotado tarde | Los registros posteriores pasan al tablero nuevo y se muestra su distancia antes y después | Nadie lo anota el mismo día |
| Moto activa | Se guarda en `app_settings`: no se audita ni se respalda | Es una preferencia de cada teléfono |
| Tanqueada con dos valores | Mandan los dos últimos que se escribieron. La cantidad se redondea a tres decimales antes de multiplicar | El total coincide con lo que marca el surtidor |
| Combustible como gasto suelto | No se ofrece | Se contaría dos veces |
| Borrar una tanqueada | Se pregunta si ocurrió. Si ocurrió, la siguiente queda marcada y su tanque no da consumo | Si no, parecería que la moto gastó menos |
| Sin capacidad del tanque | Los tanques quedan en «baja confianza», no hay promedio y se pide el dato | No se puede juzgar si una carga alcanza para medir |
| Respaldo | [Formato documentado](03-modelo-datos.md#respaldo) y descifrable con [`tool/abrir_respaldo.py`](../tool/abrir_respaldo.py) | Tus datos no dependen de la app |
| Permisos | Ninguno: el archivo se elige con el selector del sistema | Menos superficie que explicar y auditar |

## Qué se comprobó

- El ejemplo de [04](04-matematica.md), guardado en la base con su cambio de tablero, da las cifras publicadas: 116,0, 116,7 y 113,9 km/gal, promedio 115,6 con 3 tanques, y 366 km de autonomía.
- El respaldo se rechaza, sin tocar la base, si se altera un bit, se trunca, se reordenan sus trozos, falta una fila, una referencia queda rota o viene de una versión más nueva.
- El sobre cifrado es compatible en los dos sentidos con libsodium: la app abre un vector creado con PyNaCl, y el script de Python abre archivos creados por la app.
- `integration_test/flujo_completo_test.dart` recorre en el emulador el alta, las tanqueadas, el cambio de tablero, el respaldo, la pérdida de los datos y su restauración, con la base en disco y el cifrado reales.
- A mano, en el emulador con Android 15: se guardó un respaldo en Descargas con el selector del sistema, se descifró en un PC con el script de Python, se borraron los datos de la app y se restauró el mismo archivo. La contraseña errada se rechaza y permite reintentar.
- Las pantallas se prueban con el texto al 200 %. Inicio y Tanqueada, además, con las guías de contraste, tamaño táctil y etiquetas.

## Lo que todavía no hace

- **Editar un registro.** Para corregirlo hay que borrarlo y anotarlo de nuevo.
- **La marca «por revisar».** Las advertencias se confirman al guardar, pero no queda constancia en el registro.
- **Gráfico de consumo**, `Fusionar` un respaldo y respaldar adjuntos, que llegan con sus fases.
- **Avisar que hace tiempo no se respalda.** Nada lo recuerda todavía.

## Pendiente en un dispositivo real

Se suma a la [lista de la fase 0](08-fase-0.md#pendiente-en-un-dispositivo-real).

- [ ] Ejecutar el flujo completo: `flutter test integration_test/flujo_completo_test.dart -d <dispositivo>`.
- [ ] Guardar un respaldo en la memoria del teléfono y en una carpeta en la nube, y restaurarlo desde cada una con el selector del sistema.
- [ ] Medir cuánto tarda registrar una tanqueada. La meta son 15 segundos.
- [ ] Recorrer Inicio, Tanqueada e Historial con TalkBack.
