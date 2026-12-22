package app.rodaje

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Guarda la clave de la base cifrada. Se envuelve con una llave AES del
 * Android Keystore, que no sale del hardware, y el resultado queda en una
 * carpeta que Android nunca respalda: sin la llave no serviría de nada.
 */
internal class Llavero(contexto: Context) {
    private val archivo = File(contexto.noBackupFilesDir, "clave_base")
    private val almacen = KeyStore.getInstance(PROVEEDOR).apply { load(null) }

    /** `null` si no hay clave guardada. Falla si la llave del sistema se perdió. */
    fun leer(): ByteArray? {
        if (!archivo.exists()) return null
        val llave = almacen.getKey(ALIAS, null) as SecretKey?
            ?: throw IOException("La llave del sistema ya no existe")
        val datos = archivo.readBytes()
        val cifrador = Cipher.getInstance(TRANSFORMACION)
        cifrador.init(Cipher.DECRYPT_MODE, llave, GCMParameterSpec(128, datos, 0, IV))
        return cifrador.doFinal(datos, IV, datos.size - IV)
    }

    fun guardar(clave: ByteArray) {
        val cifrador = Cipher.getInstance(TRANSFORMACION)
        cifrador.init(Cipher.ENCRYPT_MODE, llave())
        val temporal = File(archivo.path + ".tmp")
        FileOutputStream(temporal).use {
            it.write(cifrador.iv + cifrador.doFinal(clave))
            it.fd.sync()
        }
        if (!temporal.renameTo(archivo)) throw IOException("No se pudo guardar la clave")
    }

    fun borrar() {
        if (archivo.exists() && !archivo.delete()) {
            throw IOException("No se pudo borrar la clave")
        }
        if (almacen.containsAlias(ALIAS)) almacen.deleteEntry(ALIAS)
    }

    private fun llave(): SecretKey {
        (almacen.getKey(ALIAS, null) as SecretKey?)?.let { return it }
        val generador = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVEEDOR)
        generador.init(
            KeyGenParameterSpec.Builder(
                ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return generador.generateKey()
    }

    private companion object {
        const val PROVEEDOR = "AndroidKeyStore"
        const val ALIAS = "rodaje_base"
        const val TRANSFORMACION = "AES/GCM/NoPadding"
        const val IV = 12
    }
}
