#!/usr/bin/env python3
"""Descifra un respaldo .bmoto sin usar la app. El resultado es un ZIP común.

    pip install pynacl
    python3 tool/abrir_respaldo.py respaldo-2026-12-21.bmoto salida.zip

Escrito aparte de la app, con libsodium: si los dos coinciden, el formato es el
que describe docs/03-modelo-datos.md.
"""
import base64
import getpass
import json
import os
import struct
import sys

from nacl import bindings, exceptions
from nacl.pwhash import argon2id


def descifrar(archivo: bytes, contrasena: str) -> bytes:
    if archivo[:6] != b"BMOTO\x01":
        raise ValueError("no es un respaldo cifrado de formato 1")
    largo = struct.unpack(">I", archivo[6:10])[0]
    cabecera, cuerpo = archivo[10 : 10 + largo], archivo[10 + largo :]
    c = json.loads(cabecera)
    clave = argon2id.kdf(
        32,
        contrasena.encode(),
        base64.b64decode(c["sal"]),
        opslimit=c["iteraciones"],
        memlimit=c["memoria_kib"] * 1024,
    )
    prefijo, paso = base64.b64decode(c["nonce"]), c["trozo"] + 16
    trozos = [cuerpo[i : i + paso] for i in range(0, len(cuerpo), paso)]
    return b"".join(
        bindings.crypto_aead_xchacha20poly1305_ietf_decrypt(
            t,
            cabecera,
            prefijo + struct.pack(">I", i) + bytes([i == len(trozos) - 1]),
            clave,
        )
        for i, t in enumerate(trozos)
    )


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], "rb") as f:
        datos = f.read()
    clave = os.environ.get("RODAJE_CONTRASENA") or getpass.getpass("Contraseña: ")
    try:
        claro = descifrar(datos, clave)
    except (ValueError, exceptions.CryptoError) as e:
        sys.exit(f"No se pudo abrir: {e}")
    with open(sys.argv[2], "xb") as f:
        f.write(claro)
