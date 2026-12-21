#!/usr/bin/env bash
# Comprueba que un APK pide solo los permisos acordados y nunca Internet:
#   tool/verificar_permisos.sh build/app/outputs/flutter-apk/app-release.apk
#
# Para añadir uno hay que ponerlo aquí y explicar en docs/09-fase-1.md por qué.
set -euo pipefail

permitidos=(
  # Lo crea AndroidX para uso interno de la app. No da acceso a nada.
  app.rodaje.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  # Recordatorios. Android pregunta al usuario cuando los activa, no antes.
  android.permission.POST_NOTIFICATIONS
  # Volver a programarlos al reiniciar el teléfono.
  android.permission.RECEIVE_BOOT_COMPLETED
  # Lo añade la biblioteca de notificaciones para que puedan vibrar.
  android.permission.VIBRATE
)

apk=${1:?Uso: $0 <archivo.apk>}
[[ -f $apk ]] || { echo "No existe $apk" >&2; exit 2; }
sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/opt/android-sdk}}
aapt2=$(find "$sdk/build-tools" -name aapt2 | sort -V | tail -1)
[[ -n $aapt2 ]] || { echo "No se encontró aapt2 en $sdk" >&2; exit 2; }

salida=$("$aapt2" dump permissions "$apk")
grep -q '^package: app\.rodaje$' <<<"$salida" ||
  { echo "El APK no es app.rodaje" >&2; exit 1; }

pedidos=$(sed -n "s/^uses-permission[^:]*: name='\([^']*\)'.*/\1/p" <<<"$salida" | sort -u)
de_mas=$(comm -23 <(echo "$pedidos") <(printf '%s\n' "${permitidos[@]}" | sort -u))
if [[ -n $de_mas ]]; then
  echo "Permisos que no están acordados:" >&2
  echo "$de_mas" >&2
  exit 1
fi
echo "Permisos correctos:"
echo "$pedidos"
