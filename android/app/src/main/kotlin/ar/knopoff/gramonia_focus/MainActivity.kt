package ar.knopoff.gramonia_focus

import android.Manifest
import android.app.AlarmManager
import android.app.AppOpsManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

/**
 * Puente entre Gramonia (Dart) y Android: permisos, lista de apps, plan de
 * bloqueo y avisos. El canal se llama "gramonia/focus" (ver
 * lib/servicios/plataforma.dart).
 */
class MainActivity : FlutterActivity() {
    companion object {
        const val EXTRA_APP_BLOQUEADA = "appBloqueada"
        const val EXTRA_AVISO = "aviso"
        private const val CANAL = "gramonia/focus"

        /** Trae Gramonia adelante, sin abrirla dos veces. */
        fun abrir(ctx: Context): Intent = Intent(ctx, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)

        /** Si Gramonia es lo que se está viendo. */
        @Volatile var alFrente = false
            private set
        private const val PEDIDO_NOTIFICACIONES = 7
    }

    private var canal: MethodChannel? = null
    private var bloqueadaPendiente: String? = null
    private var porAviso = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Desde "recientes", Android repite el intent viejo: no cuenta.
        val repetido = ((intent?.flags ?: 0) and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
        if (!repetido) {
            bloqueadaPendiente = intent?.getStringExtra(EXTRA_APP_BLOQUEADA)
            porAviso = intent?.getBooleanExtra(EXTRA_AVISO, false) ?: false
        }
        val c = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
        canal = c
        c.setMethodCallHandler { call, result ->
            when (call.method) {
                "permisos" -> result.success(permisos())
                "abrirPermiso" -> {
                    abrirPermiso(call.argument<String>("cual") ?: "")
                    result.success(null)
                }
                "apps" -> listarApps(call.argument<Boolean>("iconos") ?: true) { result.success(it) }
                "aplicarPlan" -> {
                    val json = call.argument<String>("plan") ?: "{}"
                    Plan.guardar(this, json)
                    val plan = Plan.leer(this)
                    Avisos.programar(this, plan)
                    VigiaService.encender(this, plan)
                    result.success(null)
                }
                "appBloqueadaPendiente" -> {
                    result.success(bloqueadaPendiente?.let { info(it) })
                    bloqueadaPendiente = null
                }
                "abiertaPorAviso" -> {
                    result.success(porAviso)
                    porAviso = false
                }
                "hayOtraMusica" -> result.success(
                    (getSystemService(Context.AUDIO_SERVICE) as AudioManager).isMusicActive,
                )
                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        alFrente = true
        VigiaService.gramoniaVolvio()
    }

    override fun onPause() {
        alFrente = false
        super.onPause()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.getBooleanExtra(EXTRA_AVISO, false)) canal?.invokeMethod("avisoTocado", null)
        val paquete = intent.getStringExtra(EXTRA_APP_BLOQUEADA) ?: return
        canal?.invokeMethod("appBloqueada", info(paquete))
    }

    private fun info(paquete: String): Map<String, String> {
        val nombre = try {
            packageManager.getApplicationLabel(packageManager.getApplicationInfo(paquete, 0)).toString()
        } catch (_: Exception) { paquete }
        return mapOf("paquete" to paquete, "nombre" to nombre)
    }

    // ── Permisos ────────────────────────────────────────────────────────

    private fun usoPermitido(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val modo = if (Build.VERSION.SDK_INT >= 29) {
            ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        }
        return modo == AppOpsManager.MODE_ALLOWED
    }

    private fun permisos(): Map<String, Any> {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        return mapOf(
            "sdk" to Build.VERSION.SDK_INT,
            "uso" to usoPermitido(),
            "encima" to Settings.canDrawOverlays(this),
            "notificaciones" to nm.areNotificationsEnabled(),
            "alarmas" to (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()),
            "bateria" to pm.isIgnoringBatteryOptimizations(packageName),
        )
    }

    private fun abrirPermiso(cual: String) {
        val paquete = Uri.parse("package:$packageName")
        val intent = when (cual) {
            "uso" -> Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            "encima" -> Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, paquete)
            "infoApp" -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, paquete)
            "notificaciones" -> {
                val prefs = getSharedPreferences("gramonia_focus_permisos", Context.MODE_PRIVATE)
                val yaPedido = prefs.getBoolean("notificacionesPedidas", false)
                if (Build.VERSION.SDK_INT >= 33 && !yaPedido &&
                    checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                ) {
                    prefs.edit().putBoolean("notificacionesPedidas", true).apply()
                    requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PEDIDO_NOTIFICACIONES)
                    return
                }
                if (Build.VERSION.SDK_INT >= 26) {
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                } else {
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, paquete)
                }
            }
            "alarmas" -> if (Build.VERSION.SDK_INT >= 31) {
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, paquete)
            } else return
            "bateria" -> Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, paquete)
            else -> return
        }
        try {
            startActivity(intent)
        } catch (_: Exception) {
            // Algunos celulares no tienen esa pantalla: la info de la app sí.
            try { startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, paquete)) } catch (_: Exception) {}
        }
    }

    // ── Apps instaladas ─────────────────────────────────────────────────

    private fun listarApps(iconos: Boolean, listo: (List<Map<String, Any?>>) -> Unit) {
        val ctx = applicationContext
        thread {
            val pm = ctx.packageManager
            val libres = Bloqueo.siempreLibres(ctx)
            val navegadores = Bloqueo.navegadores(ctx)
            val apps = Bloqueo.lanzables(ctx)
                .filter { it != ctx.packageName }
                .mapNotNull { paquete ->
                    try {
                        val ai = pm.getApplicationInfo(paquete, 0)
                        mapOf(
                            "paquete" to paquete,
                            "nombre" to pm.getApplicationLabel(ai).toString(),
                            "icono" to if (iconos) icono(pm.getApplicationIcon(ai)) else null,
                            "categoria" to categoria(ai),
                            "navegador" to (paquete in navegadores),
                            "libre" to (paquete in libres),
                        )
                    } catch (_: Exception) { null }
                }
                .sortedBy { (it["nombre"] as String).lowercase() }
            Handler(Looper.getMainLooper()).post { listo(apps) }
        }
    }

    /** La categoría que trae la app (Android 8 o más), con los nombres de Dart. */
    private fun categoria(ai: ApplicationInfo): String? {
        if (Build.VERSION.SDK_INT >= 26) {
            when (ai.category) {
                ApplicationInfo.CATEGORY_GAME -> return "juego"
                ApplicationInfo.CATEGORY_AUDIO -> return "audio"
                ApplicationInfo.CATEGORY_VIDEO -> return "video"
                ApplicationInfo.CATEGORY_IMAGE -> return "imagen"
                ApplicationInfo.CATEGORY_SOCIAL -> return "social"
                ApplicationInfo.CATEGORY_NEWS -> return "noticias"
                ApplicationInfo.CATEGORY_MAPS -> return "mapas"
                ApplicationInfo.CATEGORY_PRODUCTIVITY -> return "productividad"
                ApplicationInfo.CATEGORY_ACCESSIBILITY -> return "accesibilidad"
            }
        }
        @Suppress("DEPRECATION") // Juegos viejos, sin categoría.
        return if ((ai.flags and ApplicationInfo.FLAG_IS_GAME) != 0) "juego" else null
    }

    private fun icono(d: android.graphics.drawable.Drawable): ByteArray {
        val lado = 96
        val bmp = Bitmap.createBitmap(lado, lado, Bitmap.Config.ARGB_8888)
        d.setBounds(0, 0, lado, lado)
        d.draw(Canvas(bmp))
        val out = ByteArrayOutputStream()
        bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
        return out.toByteArray()
    }
}
