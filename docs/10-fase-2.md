# 10. Resultados de la fase 2

Ya se pueden registrar mantenimientos y fallas, con sus repuestos, su costo y fotos, y saber qué le toca a cada moto. Quedan abiertos algunos [límites conocidos](#lo-que-todavía-no-hace).

## Decisiones tomadas al construir

| Tema | Decisión | Motivo |
|---|---|---|
| Procedimientos | Vienen 35 en la app, sin intervalos. Se pueden crear otros, y uno igual a otro no se duplica | Una cifra necesita su fuente; el nombre de un trabajo, no |
| Revisar y cambiar | Son procedimientos distintos | Mirar las pastillas no reinicia la cuenta de cambiarlas |
| Dinero del taller | Cada repuesto con costo apunta a su línea en `cost_lines`, y la mano de obra tiene la suya | Una factura no se puede contar dos veces |
| Factura sin desglose | El total se anota como mano de obra | Queda en el grupo «mantenimiento», así que el costo por km es correcto |
| Clave del repuesto | «Bujía NGK» y «BUJIA ngk» dan `bujia-ngk` | Permitirá notar que algo se cambia demasiado seguido |
| Fotos | Solo se conserva lo que hace falta para verlas: una lista de lo permitido, no de lo prohibido | Un tipo de metadato desconocido también se elimina |
| Formato de foto desconocido | Se rechaza | No se podría asegurar que quedó limpia |
| Copias del selector | Se borran de la carpeta temporal al terminar | Conservaban la ubicación |
| Servicios de Google | Se quita del manifiesto la referencia que añade `image_picker` | La app no depende de servicios propietarios |
| Fotos en el respaldo | Van dentro del `.bmoto`, que pasa a [`formato: 2`](03-modelo-datos.md#respaldo) | Un respaldo sin las facturas estaría incompleto |
| Fotos sin uso | Se borran al abrir la app, salvo las que use la copia anterior a una restauración | Borrar un registro debe borrar sus fotos |
| Reprogramación | No se guarda nada: el estado se calcula siempre desde la última vez | Corregir o borrar una intervención la actualiza sola |
| Última vez, antes de usar la app | Se declara en el plan. Si después se registra una, cuenta la más reciente | Sin punto de partida el vencimiento sería inventado |
| Proyección por km | Parte de la última lectura, no de hoy | Si no, el aviso se aplazaría un día por cada día sin lecturas |
| Margen de aviso | 200 km o 15 días, y como mucho la cuarta parte del intervalo | Con 15 días de margen, algo semanal estaría siempre «próximo» |
| Notificaciones | Al entrar en el margen, al tocar y cada semana si sigue vencido. Lo del mismo día va en una sola | Muchos avisos juntos se ignoran |
| De qué motos | De todas las que están en uso; al tocar el aviso se cambia a esa moto | El teléfono no sabe cuál se usó hoy |

| Mantenimientos que no aplican | Se ocultan según la transmisión y la alimentación de la ficha, o porque el usuario los apaga. Se siguen encontrando al buscarlos por su nombre | Una lista más corta sin que nada quede fuera de alcance |
| Sin ese dato en la ficha | No se oculta nada | Esconder un mantenimiento por no saber es peor que mostrar uno de más |
| Quién decide | Primero el usuario; después, lo que ya se hizo o tiene un plan; al final, la ficha | Si se lubricó la cadena, la moto tiene cadena |
| Embrague | Se oculta con transmisión automática de scooter. En una semiautomática hay que apagarlo a mano si no se ajusta | La ficha no distingue ese caso, y suponerlo ocultaría un ajuste real |
| Fallas | Quedan pendientes hasta enlazarlas con un mantenimiento, ya anotado o nuevo | Se ve qué se arregló y con qué |
| Borrar la reparación de una falla | La falla vuelve a quedar pendiente, sin tocarla | El enlace se comprueba al leer |
| Parte de la moto en una falla | Es opcional y dice dónde se nota | Quien la anota no tiene por qué saber la causa |
| Fotos | En cualquier registro menos los de solo odómetro. Todas pasan por la misma limpieza y el mismo guardado | Una sola puerta que revisar |

## Qué se comprobó

- Una foto con ubicación, fecha, marca, modelo, XMP, comentario y un video pegado al final queda solo con su orientación, y sus píxeles son idénticos. Lo confirma también un lector independiente (Pillow).
- Cualquier recorte de una foto se rechaza sin otro tipo de error.
- El respaldo devuelve las fotos a su sitio. Si falta una o llega dañada, se dice de qué fecha es y se recupera lo demás. Un nombre con `../` no sale de su carpeta.
- Corregir una intervención cambia solo lo que se tocó, y «Deshacer» devuelve trabajos, repuestos, importes y fotos.
- Un plan pasa por los cuatro estados y se reprograma al registrar, corregir o borrar la intervención.
- En un emulador con Android 15, la prueba de `integration_test` registra un mantenimiento con una foto, respalda con contraseña, borra todo y lo recupera con la foto. Otra comprueba que Android acepta, reemplaza y cancela los avisos programados.
- A mano, en el mismo emulador y con la versión de publicación: el permiso de notificaciones se pide al activarlas; la de un plan vencido llega en su día y, al tocarla, abre los planes de esa moto; «Ya lo hice» lo reprograma; tras reiniciar siguen programadas. Con la galería y con la cámara, en el disco solo queda la foto limpia.
- Abrir la app otro día no mueve las notificaciones ya calculadas.
- El APK de publicación pide los [permisos acordados](09-fase-1.md#4-comprobar-los-permisos-del-apk) y ninguno más.

## Antes de publicar

Nada se ha subido: el repositorio sigue solo en local hasta confirmar el correo y el identificador `app.rodaje`. Si cambias el correo, el comando es este, con tu dirección en lugar de `CORREO_NUEVO`:

```
git config --local user.email 'CORREO_NUEVO'
git bundle create ../rodaje-historial-anterior.bundle main
git filter-branch --env-filter '
  GIT_AUTHOR_EMAIL="$(git config user.email)"
  GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
  export GIT_AUTHOR_EMAIL GIT_COMMITTER_EMAIL
' -- main
```

Cómo comprobarlo y borrar los restos del anterior está en la [lista de la fase 1](09-fase-1.md#antes-del-primer-git-push).

## Pendiente en un teléfono real

Se suma a la [lista de la fase 1](09-fase-1.md#validación-en-un-teléfono-real).

- [ ] Con la ubicación de la cámara activada, tomar una foto desde *Registrar → Mantenimiento* y elegir otra de la galería. La factura debe leerse bien.
- [ ] Crear un respaldo sin contraseña y comprobar que las fotos salen limpias: `unzip respaldo.bmoto 'attachments/*'` y `exiftool attachments/*` no deben mostrar GPS, fecha ni modelo.
- [ ] Activar los avisos con un plan próximo y esperar a que llegue la notificación. Android puede entregarla hasta una hora después de las 9:00, y algunos fabricantes las bloquean para ahorrar batería.
- [ ] Tocarla con la app cerrada: debe abrir los planes de esa moto.

## Lo que todavía no hace

- **Dar por arreglada una falla sin anotar un mantenimiento.** Si desapareció sola, se puede anotar una revisión general con lo que se vio y enlazarla.
- **Repuestos que se cambian demasiado seguido** y **mantenimientos omitidos** como alertas: llegaron con la [fase 3](11-fase-3.md).
- **Recuperar una foto si Android cierra la app** mientras la cámara está abierta. Puede pasar en teléfonos con poca memoria: hay que volver a llenar el formulario.
- **Respaldos muy grandes**: se arman en memoria. Con 60 fotos de unos 300 KB, 18 MB, un emulador con la CPU limitada tardó 15,5 s en crearlo con contraseña y 14,5 s en cargarlo; la meta es 5 s. Las cifras y lo que hay que decidir están en la [medición de la fase 1](09-fase-1.md#2-medir-el-cifrado-y-la-restauración). En un teléfono real sigue sin medirse.
