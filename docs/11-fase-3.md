# 11. Resultados de la fase 3

Ya se puede ver cuánto cuesta cada kilómetro y en qué se va, compararlo con otro periodo, saber cuánto ha costado tener la moto, revisar alertas con su sustento y leer consejos para esa moto. Quedan abiertos algunos [límites conocidos](#lo-que-todavía-no-hace).

## Decisiones tomadas al construir

| Tema | Decisión | Motivo |
|---|---|---|
| Costo por km | El dinero, los km y las barras se toman del mismo tramo: el que cubren las lecturas del odómetro | Si no, se dividiría el dinero de un mes entre los km de otro |
| Con menos de 100 km | Se muestra el total en dinero y por qué no hay costo por km | Una cifra por km con tan poca distancia sería ruido |
| Periodo en curso | Va hasta hoy y se compara con los mismos días del anterior, o del mismo periodo del año pasado | Un trimestre a medias siempre parecería más barato |
| Comparación | Diferencia de costo por km, repartida por grupo; las partes suman el total | Dice de dónde sale la diferencia sin inventar la causa |
| Filtros | Se aplican antes de sumar, valen para los dos periodos y lo que se excluye se nombra | Una cifra filtrada sin decirlo engaña |
| Caja o causado | Causado por defecto, como en Inicio | Un SOAT pagado en enero no es un gasto solo de enero |
| Propiedad | SOAT, impuestos y accesorios van aparte del costo operativo | No dependen de cuánto se rueda |
| Tarjeta de Inicio | Abre el costo por km en el mes que muestra | La misma cifra en los dos sitios |
| Compra y valor | La fecha y el precio, en `vehicles`; el odómetro de la compra y lo que vale hoy, en `vehicle_specs`, con la fecha en que se dijo | Todo cabía en el esquema 2: no hubo migración |
| Costo total de propiedad | Lo que perdió de valor más todo lo gastado. El precio de compra no se suma aparte | Se contaría la moto dos veces |
| Sin el valor de hoy | «Sin depreciación», desde el primer registro | Rodaje no estima cuánto vale una moto |
| Sin el odómetro de la compra | Se muestra el total, no la cifra por km. Si la compra cae dentro del historial, se interpola | Repartir años de depreciación entre los km de unos meses daría una cifra falsa |
| Alertas | Se recalculan siempre; se guardan solo para recordar lo que dijo el usuario. Las reglas de cada estado están en [4.5](04-matematica.md#cómo-se-guardan-las-alertas) | La regla puede cambiar y los datos corregirse |
| Cuándo se guardan | Cuando los datos dejan de cambiar, y nunca mientras se cargan los de otra moto | Justo después de guardar, cada consulta se actualiza por su lado y un plan podría parecer vencido |
| Alertas en Inicio | Solo las nuevas de advertencia o prioritarias, menos los mantenimientos vencidos | En la simulación de [4.5](04-matematica.md#cuánto-se-equivoca-la-regla-de-consumo), el nivel informativo salta entre un 2,0 % y un 6,6 % de las veces sin que nada cambie; lo vencido ya tiene tarjeta |
| Notificar alertas | No | Aparecen al anotar, con la app abierta |
| Borrar evidencia | `Escritura.quitar` borra de verdad, queda auditado y se puede deshacer | `anomaly_evidence` no tiene `deleted_at` |
| Consejos | Catálogo dentro de la app, sin cifras y con el motivo de cada uno. Sin la transmisión o la alimentación en la ficha, se pide el dato en vez de suponerlo | El manual de cada moto manda |
| Uso de la moto | En `vehicle_specs`, clave `use.conditions` | Es de la moto: se audita y entra en el respaldo |

## Qué se comprobó

- La comparación de periodos tiene su fórmula en [04](04-matematica.md#comparar-periodos) y sus vectores en el verificador: 37 comprobaciones superadas. El motor los reproduce: 126 pruebas.
- La app pasa 323 pruebas. Entre ellas: el trimestre en curso contra los mismos 82 días del anterior; que la llanta del día 30 queda fuera; que los filtros valen para los dos lados; que el costo total del ejemplo de 04 da $ 4.950.000 y $ 550/km con la compra, el odómetro y el valor de hoy; y que sin el odómetro de la compra no se divide la depreciación.
- Las alertas pasan por todos los estados, contra una base real: lo que no cambió no escribe nada, ni siquiera en la auditoría, y una evidencia que sale se borra y se puede deshacer.
- Desde la interfaz: once tanqueadas ficticias, dos de ellas un 28 % más caras por km, dan una advertencia en Inicio con sus cifras (93,8 km/gal frente a 120,0). Se descarta por carga, se deshace y se confirma; un tanque normal después deja «ya no se cumple» la que nadie revisó.
- Al probar se encontró que el gasto mensual se sumaba en caja y no en costo causado, como pide la regla. Se corrigió antes de confirmar el cambio.
- En un emulador aparte con Android 15, las tres pruebas de `integration_test` pasan, ahora también por el costo por km.
- La medición de `.bmoto` en un emulador con la CPU limitada **no cumple la meta de 5 s** con 18 MB de fotos. Las cifras y la decisión tomada están en la [fase 1](09-fase-1.md#2-medir-el-cifrado-y-la-restauración).

## Antes de publicar

Nada se ha subido: el repositorio sigue solo en local hasta confirmar el correo y el identificador `app.rodaje`. El comando para cambiar el correo de todos los commits está en la [fase 1](09-fase-1.md#antes-del-primer-git-push) y en la [fase 2](10-fase-2.md#antes-de-publicar).

## Pendiente en un teléfono real

Se suma a las listas de las fases [1](09-fase-1.md#validación-en-un-teléfono-real) y [2](10-fase-2.md#pendiente-en-un-teléfono-real).

- [ ] Medir el respaldo. Si tarda mucho más de lo medido en el emulador, retomar la biblioteca nativa o el cifrado por partes.
- [ ] Recorrer *Análisis*, una alerta y *Consejos* con TalkBack.

## Lo que todavía no hace

- **Gráfico de consumo**, con las alertas marcadas sobre él.
- **Valoración para la venta** ([4.6](04-matematica.md#46-valoración-para-la-venta)): llegó con la [fase 4](12-fase-4.md). El valor de hoy, para el costo total, lo sigue escribiendo el usuario.
- **Alertas de las demás motos**: se calculan y se guardan al elegir cada una.
- **Proyección del mes**: está en el motor, pero todavía no se muestra.
