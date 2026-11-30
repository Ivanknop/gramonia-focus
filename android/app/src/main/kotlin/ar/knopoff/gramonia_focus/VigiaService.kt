package ar.knopoff.gramonia_focus

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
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
 * Cuida la concentración. Mientras quede algo por bloquear, mira una vez por
 * segundo qué app está al frente (Acceso de uso; no ve lo que hay en
 * pantalla). Si es una app que descansa, vuelve a poner Gramonia adelante
 * (Mostrar sobre otras apps), que pregunta si seguir, pausar o suspender.
 *
 * No usa Accesibilidad: Play Protect bloquea las apps que la declaran y no
 * vienen de la tienda. Se apaga solo cuando el plan no tiene más bloqueos.
 */
class VigiaService : Service() {
    companion object {
        private const val CANAL_ID = "vigia"
        private const val NOTIFICACION = 1
        private const val CADA = 1000L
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

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        ultimoInicio = startId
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
        reloj.removeCallbacks(revisar)
        super.onDestroy()
    }

    private fun tic() {
        val ahora = System.currentTimeMillis()
        val plan = Plan.leer(this)
        if (plan == null || !plan.faltaBloquear(ahora)) {
            if (Build.VERSION.SDK_INT >= 24) stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf(ultimoInicio)
            return
        }
        val pantalla = (getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive
        val bloqueando = pantalla && plan.bloqueandoA(ahora)
        if (bloqueando) {
            try { vigilar(plan, ahora) } catch (_: Exception) {
                // Por ejemplo, si se quitó el permiso: se sigue sin bloquear.
            }
        }
        reloj.postDelayed(revisar, if (pantalla) CADA else CADA_EN_REPOSO)
    }

    private fun vigilar(plan: Plan.Datos, ahora: Long) {
        // Las apps instaladas cambian poco: se revisan cada 5 minutos.
        if (ahora - actualizadoEn > 5 * 60 * 1000) {
            libres = Bloqueo.siempreLibres(this)
            lanzables = Bloqueo.lanzables(this)
            actualizadoEn = ahora
        }
        mirarAlFrente(ahora)
        val paquete = alFrente ?: return
        if (!Bloqueo.debeBloquear(plan, paquete, ahora, libres, lanzables)) return
        // Darle tiempo a Gramonia a abrirse antes de insistir.
        if (ahora - volvioEn in 0..2500) return
        volvioEn = ahora
        startActivity(
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                .putExtra(MainActivity.EXTRA_APP_BLOQUEADA, paquete),
        )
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

    private fun notificacion(plan: Plan.Datos?): Notification {
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(
                NotificationChannel(CANAL_ID, plan?.vigiaCanal ?: "Focus", NotificationManager.IMPORTANCE_LOW),
            )
            Notification.Builder(this, CANAL_ID)
        } else @Suppress("DEPRECATION") Notification.Builder(this)
        val abrir = PendingIntent.getActivity(
            this, 1,
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                .putExtra(MainActivity.EXTRA_AVISO, true),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return builder
            .setSmallIcon(R.drawable.ic_notificacion)
            .setContentTitle(plan?.vigiaTitulo ?: "Gramonia Focus")
            .setContentText(plan?.vigiaTexto ?: "")
            .setContentIntent(abrir)
            .setOngoing(true)
            .build()
    }
}
