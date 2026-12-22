package app.rodaje

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    // El almacén de llaves puede tardar: no se usa desde el hilo de la pantalla.
    private val trabajo = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.rodaje/llavero")
            .setMethodCallHandler { llamada, resultado ->
                trabajo.execute {
                    try {
                        val llavero = Llavero(applicationContext)
                        val respuesta: Any? = when (llamada.method) {
                            "leer" -> llavero.leer()
                            "guardar" -> llavero.guardar(llamada.arguments as ByteArray)
                            "borrar" -> llavero.borrar()
                            else -> {
                                runOnUiThread { resultado.notImplemented() }
                                return@execute
                            }
                        }
                        runOnUiThread {
                            resultado.success(if (respuesta is Unit) null else respuesta)
                        }
                    } catch (e: Exception) {
                        // Nunca con la clave: solo el tipo de error.
                        runOnUiThread { resultado.error("llavero", e.javaClass.simpleName, null) }
                    }
                }
            }
    }
}
