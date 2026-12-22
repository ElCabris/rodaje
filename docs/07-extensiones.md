# 7. Puntos de extensión

Cada punto tiene ya un lugar en el diseño. Ninguno se construye en la primera versión.

## Con interfaz definida desde el inicio

| Extensión | Por dónde entra | Qué evita rehacer |
|---|---|---|
| Destinos de sincronización | `DestinoSync`: `listar`, `leer`, `escribir` bytes ya cifrados | Cada servicio es un adaptador pequeño; el motor de fusión no cambia |
| Reglas de anomalía | `Regla`: `código`, `versión`, `evaluar(contexto) → alertas` | Añadir una regla no altera las demás; `rule_version` distingue alertas viejas |
| Paquetes de modelo | JSON versionado con ficha, intervalos y **fuente obligatoria** | La comunidad aporta motos sin tocar el código |
| Categorías y procedimientos | Tablas, no constantes | El usuario crea los suyos |
| Países | `PerfilRegional`: moneda y documentos periódicos con su categoría de gasto y duración típica. Existe `perfilColombia` ([14](14-documentos-y-multas.md)) | SOAT y técnico-mecánica son datos de Colombia, no lógica |
| Idiomas | Archivos ARB desde el primer día | — |
| Importadores CSV | `Importador`: `detectar` y `mapear`. La vista previa es una sola función para todos (`vistaPrevia`), que revisa cada fila con el motor. Hay dos: el de las exportaciones de Rodaje y uno genérico que reconoce columnas en español e inglés ([fase 5](13-fase-5.md#importar-desde-csv)) | Permite migrar desde otras apps sin tocar la validación |

### Ejemplo de paquete de modelo

```json
{
  "format": 1,
  "make": "MARCA", "model": "MODELO", "years": [2022, 2026],
  "specs": [{"key": "fuel.tank_capacity_ml", "value": 12000, "source": "Manual del propietario, p. 90"}],
  "plans": [{"procedure": "engine_oil", "action": "replace", "km": 3000, "months": 6,
             "source": "Manual del propietario, p. 34"}]
}
```

Los valores son ilustrativos. La CI rechaza cualquier dato sin `source`.

## Posibles más adelante

| Idea | Condición para abordarla |
|---|---|
| Leer facturas con OCR | Que funcione en el teléfono y sin servicios propietarios |
| Widget de inicio y atajo para tanquear | Tras medir cuánto tarda la captura real |
| Registro por GPS | Solo opcional: consume batería y crea un historial de ubicaciones |
| Lectura OBD o Bluetooth | Pocas motos de baja cilindrada la ofrecen; requiere hardware de prueba |
| Usar la entrada en reserva como punto de medición | Útil en motos sin medidor; hay que validar cuánto varía |
| Motos eléctricas | `fuel_system` ya admite `electric`; falta un detalle de carga en kWh |
| Informe verificable (firma o código QR) | Probaría que el PDF no se alteró, no que los datos sean ciertos |
| Estadísticas comunitarias | Donación explícita y anónima; daría rangos de referencia reales y mejores umbrales |

## Fuera de alcance

- Diagnóstico mecánico automático.
- Precios de mercado extraídos de portales sin permiso.
- Cuentas, publicidad o servidor obligatorio.
