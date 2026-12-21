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
| Permisos | Solo los de las notificaciones, en una [lista cerrada](../tool/verificar_permisos.sh). Sin Internet, almacenamiento ni cámara | Menos superficie que explicar y auditar |
| Corregir un registro | Se validan solo los datos que cambiaron y conserva su sitio en el día si no cambian la fecha ni el odómetro | Arreglar una nota no debe mover nada ni repetir preguntas |
| Marca «por revisar» | `entries.review_json` guarda los códigos confirmados. Se quita al corregir el dato o al darlo por bueno | Saber qué era raro, no solo que algo lo era |
| Recordar el respaldo | Cada mes por defecto y solo si hay cambios nuevos. Se ve en Inicio siempre; como notificación, si se activa | Insistir sin motivo enseña a ignorar los avisos |
| Hora de las notificaciones | Hacia las 9:00, sin el permiso de alarmas exactas | Un recordatorio no necesita precisión de minutos |

## Qué se comprobó

- El ejemplo de [04](04-matematica.md), guardado en la base con su cambio de tablero, da las cifras publicadas: 116,0, 116,7 y 113,9 km/gal, promedio 115,6 con 3 tanques, y 366 km de autonomía.
- El respaldo se rechaza, sin tocar la base, si se altera un bit, se trunca, se reordenan sus trozos, falta una fila, una referencia queda rota o viene de una versión más nueva.
- El sobre cifrado es compatible en los dos sentidos con libsodium: la app abre un vector creado con PyNaCl, y el script de Python abre archivos creados por la app.
- `integration_test/flujo_completo_test.dart` recorre en el emulador el alta, las tanqueadas, el cambio de tablero, el respaldo, la pérdida de los datos y su restauración, con la base en disco y el cifrado reales.
- A mano, en el emulador con Android 15: se guardó un respaldo en Descargas con el selector del sistema, se descifró en un PC con el script de Python, se borraron los datos de la app y se restauró el mismo archivo. La contraseña errada se rechaza y permite reintentar.
- Las pantallas se prueban con el texto al 200 %. Inicio y Tanqueada, además, con las guías de contraste, tamaño táctil y etiquetas.

## Lo que todavía no hace

- **Gráfico de consumo** y `Fusionar` un respaldo, que llegan con sus fases.

## Validación en un teléfono real

Hay que completarla antes de dar por definitivo el formato `.bmoto`: después, cualquier cambio obliga a seguir leyendo el formato anterior. Se suma a la [lista de la fase 0](08-fase-0.md#pendiente-en-un-dispositivo-real).

Usa un teléfono con la depuración USB activa. Conviene que sea de gama baja, que es el caso difícil. `<dispositivo>` es el identificador que muestra `adb devices`.

### 1. Anotar el teléfono

```
adb -s <dispositivo> shell getprop ro.product.model
adb -s <dispositivo> shell getprop ro.build.version.release
adb -s <dispositivo> shell cat /proc/meminfo | head -1
```

### 2. Medir el cifrado y la restauración

- [ ] Ejecutar la medición en modo profile. Crea una base ficticia de 2.000 registros y 60 fotos en la carpeta temporal y no lee la tuya:

  ```
  flutter run --profile -t tool/medir_respaldo.dart -d <dispositivo>
  ```

- [ ] Esperar la línea `Listo.` y copiar las líneas `RESPALDO`. Cada tiempo es la mediana de tres intentos.
- [ ] Salir con `q` y volver a instalar la app, porque la medición la reemplaza. Tus datos se conservan: `flutter install --release -d <dispositivo>`.

| Dato | Meta | Resultado |
|---|---|---|
| Teléfono y versión de Android | — | |
| Argon2id elegido | 19 MiB, t=2 o más | |
| Crear con contraseña | Menos de 5 s | |
| Comprobar y cargar con contraseña | Menos de 5 s | |

Como referencia, el emulador con Android 15 y el procesador de un PC, que es mucho más rápido que un teléfono de gama baja: Argon2id con 64 MiB y t=3; 3,4 s para crear y 2,3 s para comprobar y cargar, con contraseña; 0,7 s y 1,0 s sin ella. No sirve para dar por cumplida la meta: indica que con muchas fotos puede no cumplirse.

**Aproximación de un teléfono lento (21 de diciembre de 2026).** Sin un teléfono de gama baja a mano, se repitió la medición en un emulador aparte, con Android 15 y la CPU limitada al 20 % de un núcleo del PC. Así resultó entre 6 y 8 veces más lento que sin límite. Cuánto más lento que eso es un teléfono concreto no se ha medido: esto no sustituye la tabla de arriba.

| Con 2.000 registros y 60 fotos (18 MB) | Sin límite | CPU al 20 % |
|---|---|---|
| Argon2id elegido | 64 MiB, t=3 | 19 MiB, t=2, el mínimo |
| Crear sin contraseña | 0,7 s | 4,2 s |
| Comprobar y cargar sin contraseña | 1,0 s | 8,6 s |
| Crear con contraseña | 3,2 s | 15,5 s |
| Comprobar y cargar con contraseña | 2,2 s | 14,5 s |

En esa aproximación **la meta de 5 s no se cumple**, ni siquiera sin contraseña: armar y comprobar un archivo de 18 MB en Dart puro ya pasa de 4 s, y la contraseña suma entre 6 y 11 s más con el Argon2id mínimo. Bajar `limiteMs` no ayuda, porque ya está en el mínimo.

**Decisión para la versión 1 (21 de diciembre de 2026): se acepta la espera y se muestra el progreso.** Al crear o restaurar un respaldo, la pantalla dice en qué paso va, cuántos faltan y que puede tardar cerca de un minuto en un teléfono lento. Lo anuncia también a TalkBack. El formato `.bmoto` v2 no cambia:

| Al crear | Al restaurar |
|---|---|
| 1. Leyendo tus datos | 1. Abriendo el respaldo |
| 2. Juntando las fotos | 2. Cargando los datos y las fotos |
| 3. Cifrando con tu contraseña, o Armando el archivo | 3. Comprobando los datos |
| 4. Comprobando que el respaldo se puede abrir | 4. Reemplazando tus datos |

Quedan como mejora futura, solo si las mediciones en un teléfono real lo exigen: cifrar y comprobar con una biblioteca nativa, o cifrar por partes para no tener el archivo entero en memoria. Las dos se pueden añadir sin cambiar lo que ya está guardado. Mientras no haya esa medición, la meta de 5 s queda como objetivo, no como requisito.

Para repetirla, con un emulador que no tenga datos tuyos, porque la medición reemplaza la app:

```
avdmanager create avd -n rodaje_pruebas -k "system-images;android-35;google_apis;x86_64" -d pixel_4
systemd-run --user --scope --unit=rodaje-emu-pruebas -- emulator -avd rodaje_pruebas -port 5580 -no-window -no-snapshot -memory 2048 -cores 2
flutter build apk --profile -t tool/medir_respaldo.dart
adb -s emulator-5580 install -r build/app/outputs/flutter-apk/app-profile.apk
systemctl --user set-property --runtime rodaje-emu-pruebas.scope CPUQuota=20%
adb -s emulator-5580 shell monkey -p app.rodaje -c android.intent.category.LAUNCHER 1
adb -s emulator-5580 logcat -s flutter:I | grep RESPALDO
```

Las metas son una propuesta, no una medida. Si no se cumplen, compara con los tiempos «sin contraseña»: la diferencia es el cifrado. Entonces hay que decidir si se baja `limiteMs` en `ParametrosKdf.elegir` o se pasa a una biblioteca nativa, antes de publicar.

### 3. Probar el recorrido completo

- [ ] `flutter test integration_test/flujo_completo_test.dart -d <dispositivo>`. **Borra los datos de la app instalada**: hazlo antes de usarla de verdad.
- [ ] Guardar un respaldo en la memoria del teléfono y otro en una carpeta en la nube, y restaurar cada uno con el selector del sistema.
- [ ] Abrir uno en el computador, sin la app: `python3 tool/abrir_respaldo.py respaldo.bmoto salida.zip`.
- [ ] Medir cuánto tarda registrar una tanqueada. La meta son 15 segundos.
- [ ] Recorrer Inicio, Tanqueada e Historial con TalkBack.

### 4. Comprobar los permisos del APK

- [ ] Compilar y comprobar la versión de publicación. La de depuración pide Internet para conectarse con las herramientas, así que no sirve para esto:

  ```
  flutter build apk --release
  tool/verificar_permisos.sh build/app/outputs/flutter-apk/app-release.apk
  ```

  El script falla si aparece alguno fuera de esta lista:

  | Permiso | Para qué |
  |---|---|
  | `POST_NOTIFICATIONS` | Recordatorios. Android lo pregunta al activarlos, no al abrir la app |
  | `RECEIVE_BOOT_COMPLETED` | Volver a programarlos al reiniciar el teléfono |
  | `VIBRATE` | Lo añade la biblioteca de notificaciones |
  | `app.rodaje.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | Lo crea AndroidX para uso interno. No da acceso a nada |

- [ ] Confirmarlo en el teléfono: `adb -s <dispositivo> shell dumpsys package app.rodaje | grep 'android.permission'` no debe mostrar `INTERNET`, `CAMERA`, `STORAGE` ni `EXACT_ALARM`.
- [ ] Activar los avisos en *Moto → Avisos*, reiniciar el teléfono y comprobar que siguen programados: `adb -s <dispositivo> shell dumpsys alarm | grep app.rodaje`.

## Antes del primer `git push`

- [ ] **Revisar el correo de git.** Quedará público en cada commit:

  ```
  git config user.email
  git log --format='%an <%ae>%n%cn <%ce>' | sort -u
  ```

  Si prefieres uno privado, GitHub ofrece una dirección `noreply` en *Settings → Emails*.
- [ ] **Si decides cambiarlo, reescribir el historial antes de publicar.** Después obligaría a todos a volver a clonar. Con el árbol limpio (`git status`), y con tu dirección en lugar de `CORREO_NUEVO`:

  ```
  git config --local user.email 'CORREO_NUEVO'
  git bundle create ../rodaje-historial-anterior.bundle main
  git filter-branch --env-filter '
    GIT_AUTHOR_EMAIL="$(git config user.email)"
    GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
    export GIT_AUTHOR_EMAIL GIT_COMMITTER_EMAIL
  ' -- main
  ```

  Cambia el correo del autor y del *committer* en todos los commits. El contenido, las fechas y los mensajes se conservan; el identificador de cada commit sí cambia. Git muestra una advertencia sobre `filter-branch`: se puede ignorar en un historial lineal como este.

  Para comprobarlo, el primer comando no debe mostrar nada y el segundo solo el correo nuevo:

  ```
  git diff refs/original/refs/heads/main main
  git log --format='%ae%n%ce' main | sort -u
  ```

  Con eso confirmado, quita del repositorio los commits con el correo anterior:

  ```
  git update-ref -d refs/original/refs/heads/main
  git reflog expire --expire=now --all
  git gc --prune=now
  ```

  El archivo `rodaje-historial-anterior.bundle`, junto a la carpeta del proyecto, conserva el historial de antes: no lo publiques. Para volver a él: `git fetch ../rodaje-historial-anterior.bundle main && git reset --hard FETCH_HEAD`.
- [ ] **Confirmar `app.rodaje`** como identificador definitivo. Después de publicar la app no se puede cambiar sin perder a los usuarios y sus datos.
- [ ] Comprobar que no se cuela información personal: `git ls-files | grep -E '\.(db|bmoto|jks|keystore)$|key\.properties|\.env'` solo debe mostrar los respaldos ficticios de `test/data/respaldo/publicados/`.
