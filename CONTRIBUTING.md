# Cómo contribuir

## Reglas del dominio

1. **Sin datos inventados.** Un intervalo, rango o especificación entra solo con su fuente. Los datos de prueba se rotulan como ficticios.
2. **Las fórmulas se cambian primero en la especificación.** Actualiza [`docs/04-matematica.md`](docs/04-matematica.md) y [`verificar_spec.py`](docs/verificacion/verificar_spec.py), regenera `vectores.json` y después cambia el motor.
3. **Las capas no se cruzan.** `packages/motor` es Dart puro, y ningún `domain` importa `data` ni `presentation`. La CI lo comprueba.
4. **Una migración publicada no se edita.** Se añade otra.
5. **Sin datos personales** en pruebas, capturas ni reportes: placas, VIN, facturas o ubicaciones.

## Commits

Se usa [Conventional Commits](https://www.conventionalcommits.org/es/v1.0.0/):

```
<tipo>(<ámbito opcional>): <resumen en infinitivo, minúscula y sin punto final>

<cuerpo opcional: por qué se hace el cambio>
```

| Tipo | Uso |
|---|---|
| `feat` | Funcionalidad nueva |
| `fix` | Corrección de un error |
| `refactor` | Cambio interno sin efecto visible |
| `test` | Solo pruebas |
| `docs` | Solo documentación |
| `ci` | Integración continua |
| `chore` | Mantenimiento, dependencias, configuración |

- **Un commit, un cambio lógico.** Si el resumen necesita una «y», probablemente son dos.
- **Cada commit compila y pasa las pruebas.** El código generado se incluye en el mismo commit que lo origina.
- **Un cambio incompatible** lleva `!` tras el tipo y un pie `BREAKING CHANGE:`.
- **Sin atribución a herramientas.** No se agregan coautorías ni notas de generación automática. Quien firma el commit responde por él.

## Licencia de las contribuciones

Al contribuir aceptas publicar tu aporte bajo `GPL-3.0-or-later`. Las dependencias nuevas deben tener una licencia compatible con la GPLv3 y funcionar sin servicios propietarios.
