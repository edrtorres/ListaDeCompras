package hn.quasar504.listadecompras

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Recibe listas compartidas como archivo JSON (RN-61, RN-65).
 *
 * - Al tocar el archivo en WhatsApp (VIEW) o al compartirlo con la app (SEND),
 *   el archivo queda pendiente y se avisa a Flutter con "archivoDisponible".
 * - Flutter lo lee con "leerPendiente" y abre el selector de archivos de
 *   Android con "elegirArchivo".
 *
 * Solo se leen hasta `limite + 1` bytes (el límite lo manda Flutter, que es
 * quien valida RN-64): un archivo enorme nunca se carga completo.
 */
class MainActivity : FlutterActivity() {
    private var canal: MethodChannel? = null
    private var pendiente: Uri? = null
    private var resultadoElegir: MethodChannel.Result? = null
    private var limiteElegir = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendiente = uriDe(intent)
        canal = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL).also {
            it.setMethodCallHandler { llamada, resultado ->
                when (llamada.method) {
                    "leerPendiente" -> {
                        val uri = pendiente
                        pendiente = null
                        val limite = llamada.argument<Int>("limite") ?: 0
                        resultado.success(uri?.let { u -> leer(u, limite) })
                    }
                    "elegirArchivo" -> elegir(llamada.argument<Int>("limite") ?: 0, resultado)
                    else -> resultado.notImplemented()
                }
            }
        }
        // RN-58: abre la política de privacidad (https) y el correo (mailto).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL_ENLACES)
            .setMethodCallHandler { llamada, resultado ->
                if (llamada.method != "abrir") return@setMethodCallHandler resultado.notImplemented()
                val direccion = llamada.argument<String>("direccion")
                val uri = direccion?.let(Uri::parse)
                if (uri == null || (uri.scheme != "https" && uri.scheme != "mailto")) {
                    return@setMethodCallHandler resultado.success(false)
                }
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, uri))
                    resultado.success(true)
                } catch (e: ActivityNotFoundException) {
                    resultado.success(false)
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val uri = uriDe(intent) ?: return
        pendiente = uri
        canal?.invokeMethod("archivoDisponible", null)
    }

    private fun elegir(limite: Int, resultado: MethodChannel.Result) {
        resultadoElegir?.success(null)
        resultadoElegir = resultado
        limiteElegir = limite
        val abrir = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            // WhatsApp y otras apps pueden guardar el JSON con otro tipo:
            // se acepta cualquiera y RN-64 decide si es una lista válida.
            type = "*/*"
        }
        try {
            startActivityForResult(abrir, PEDIDO_ELEGIR)
        } catch (e: Exception) {
            resultadoElegir = null
            resultado.error("sin_selector", e.message, null)
        }
    }

    @Deprecated("Se usa porque FlutterActivity no expone Activity Result API")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PEDIDO_ELEGIR) return
        val resultado = resultadoElegir ?: return
        resultadoElegir = null
        val uri = data?.data
        resultado.success(
            if (resultCode == Activity.RESULT_OK && uri != null) leer(uri, limiteElegir) else null,
        )
    }

    /** Lee hasta `limite + 1` bytes; null si no se puede leer. */
    private fun leer(uri: Uri, limite: Int): ByteArray? = try {
        contentResolver.openInputStream(uri)?.use { entrada ->
            val maximo = limite + 1
            val bytes = ByteArray(maximo)
            var leidos = 0
            while (leidos < maximo) {
                val n = entrada.read(bytes, leidos, maximo - leidos)
                if (n < 0) break
                leidos += n
            }
            bytes.copyOf(leidos)
        }
    } catch (e: Exception) {
        null
    }

    private fun uriDe(intent: Intent?): Uri? = when (intent?.action) {
        Intent.ACTION_VIEW -> intent.data
        Intent.ACTION_SEND ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra(Intent.EXTRA_STREAM)
            }
        else -> null
    }

    private companion object {
        const val CANAL = "hn.quasar504.listadecompras/archivos"
        const val CANAL_ENLACES = "hn.quasar504.listadecompras/enlaces"
        const val PEDIDO_ELEGIR = 504
    }
}
