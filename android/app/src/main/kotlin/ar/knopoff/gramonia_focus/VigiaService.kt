package ar.knopoff.gramonia_focus

import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager

/**
 * Cuida la concentración. Mientras quede algo por bloquear, mira dos veces por
 * segundo qué app está al frente (Acceso de uso; no ve lo que hay en
 * pantalla). Si es una app que descansa, la cubre en el momento (Tapa.kt) y
 * vuelve a poner Gramonia adelante, que pregunta si seguir, pausar o
 * suspender. Las dos cosas usan el permiso Mostrar sobre otras apps.
 *
 * No usa Accesibilidad: Play Protect bloquea las apps que la declaran y no
 * vienen de la tienda. Se apaga solo cuando el plan no tiene más bloqueos.
 */
class VigiaService : Service() {
    companion object {
        private const val CANAL_ID = "vigia"
        private const val NOTIFICACION = 1
        private const val CADA_BLOQUEANDO = 500L
        private const val CADA = 1000L
        private var activo: VigiaService? = null

        /** Gramonia ya está adelante: la tapa no hace falta. */
        fun gramoniaVolvio() {
            val v = activo ?: return
            // Un momento, para que Gramonia llegue a dibujar la pregunta.
            v.reloj.postDelayed({ if (MainActivity.alFrente) v.tapa.ocultar() }, 300)
        }
        private const val CADA_EN_REPOSO = 5000L

        /** Lo enciende si hay algo por bloquear. Nunca lo apaga: se apaga solo. */
        fun encender(ctx: Context, plan: Plan.Datos?) {
            if (plan == null || !plan.faltaBloquear(System.currentTimeMillis())) return
            val intent = Intent(ctx, VigiaService::class.java)
            try {
                if (Build.VERSION.SDK_INT >= 26) ctx.startForegroundService(intent) else ctx.startService(intent)
            } catch (_: Exception) {
                // Android no deja arrancarlo desde atrás: arranca al volver a Gramonia.
            }
        }
    }

    private val reloj = Handler(Looper.getMainLooper())
    private val revisar = Runnable { tic() }
    private var ultimoInicio = 0
    private var libres: Set<String> = emptySet()
    private var lanzables: Set<String> = emptySet()
    private var actualizadoEn = 0L
    private var alFrente: String? = null
    private var vistoHasta = 0L
    private var volvioEn = 0L
    private var cubierta: String? = null
    private val tapa by lazy { Tapa(this) { cubierta?.let { volver(it) } } }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        ultimoInicio = startId
        activo = this
        val n = notificacion(Plan.leer(this))
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICACION, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICACION, n)
        }
        reloj.removeCallbacks(revisar)
        reloj.post(revisar)
        return START_STICKY
    }

    override fun onDestroy() {
        reloj.removeCallbacksAndMessages(null)
        if (activo === this) activo = null
        tapa.ocultar()
        super.onDestroy()
    }

    private fun tic() {
        val ahora = System.currentTimeMillis()
        val plan = Plan.leer(this)
        if (plan == null || !plan.faltaBloquear(ahora)) {
            tapa.ocultar()
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf(ultimoInicio)
            return
        }
        val pantalla = (getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive
        val bloqueando = pantalla && plan.bloqueandoA(ahora)
        cubierta = if (!bloqueando || MainActivity.alFrente) null else try {
            appABloquear(plan, ahora)
        } catch (_: Exception) {
            null // Por ejemplo, si se quitó el permiso: se sigue sin bloquear.
        }
        val paquete = cubierta
        if (paquete == null) {
            tapa.ocultar()
        } else {
            tapa.mostrar(plan)
            // Darle tiempo a Gramonia a abrirse antes de insistir.
            if (ahora - volvioEn !in 0..2500) {
                volvioEn = ahora
                volver(paquete)
            }
        }
        reloj.postDelayed(
            revisar,
            if (bloqueando) CADA_BLOQUEANDO else if (pantalla) CADA else CADA_EN_REPOSO,
        )
    }

    /** La app que está al frente, si tiene que descansar. */
    private fun appABloquear(plan: Plan.Datos, ahora: Long): String? {
        // Las apps instaladas cambian poco: se revisan cada 5 minutos.
        if (ahora - actualizadoEn > 5 * 60 * 1000) {
            libres = Bloqueo.siempreLibres(this)
            lanzables = Bloqueo.lanzables(this)
            actualizadoEn = ahora
        }
        mirarAlFrente(ahora)
        val paquete = alFrente ?: return null
        return paquete.takeIf { Bloqueo.debeBloquear(plan, it, ahora, libres, lanzables) }
    }

    private fun volver(paquete: String) {
        try {
            startActivity(MainActivity.abrir(this).putExtra(MainActivity.EXTRA_APP_BLOQUEADA, paquete))
        } catch (_: Exception) {
            // La tapa sigue puesta.
        }
    }

    /** La última app que pasó al frente. Los eventos pueden llegar tarde: se repasan unos segundos. */
    private fun mirarAlFrente(ahora: Long) {
        val desde = if (vistoHasta == 0L || vistoHasta > ahora) ahora - 2 * 60 * 60 * 1000 else vistoHasta - 5000
        val uso = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val eventos = uso.queryEvents(desde, ahora) ?: return
        val e = UsageEvents.Event()
        while (eventos.getNextEvent(e)) {
            @Suppress("DEPRECATION") // Es el mismo valor que ACTIVITY_RESUMED (Android 10).
            if (e.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND) alFrente = e.packageName
        }
        vistoHasta = ahora
    }

    private fun notificacion(plan: Plan.Datos?): Notification = Avisos.notificacion(
        this,
        canalId = CANAL_ID,
        canal = plan?.vigiaCanal ?: "Focus",
        importancia = NotificationManager.IMPORTANCE_LOW,
        pedido = 1,
        titulo = plan?.vigiaTitulo ?: "Gramonia Focus",
        texto = plan?.vigiaTexto ?: "",
    ).setOngoing(true).build()
}
