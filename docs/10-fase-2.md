# 10. Resultados de la fase 2

Ya se pueden registrar mantenimientos con sus repuestos, su costo y fotos de la factura, y saber qué le toca a cada moto. La fase sigue abierta: ver [lo que falta](#lo-que-todavía-no-hace).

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

- **Fallas** (`incident_details`): registrar un problema y enlazarlo con su reparación.
- **Fotos en otros registros**, como una tanqueada o un gasto.
- **Ocultar lo que no aplica**: todas las motos ven, por ejemplo, la correa de transmisión. Falta preguntar el tipo de transmisión en la ficha.
- **Repuestos que se cambian demasiado seguido** y **mantenimientos omitidos** como alertas, que llegan con la fase 3.
- **Recuperar una foto si Android cierra la app** mientras la cámara está abierta. Puede pasar en teléfonos con poca memoria: hay que volver a llenar el formulario.
- **Respaldos muy grandes**: se arman en memoria. Con fotos de unos 300 KB, 60 fotos son 18 MB; falta medir cuántas admite un teléfono de gama baja.
