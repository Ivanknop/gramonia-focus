package ar.knopoff.gramonia_focus

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Avisos del celular (fin de la sesión, del descanso, de la pausa). Se
 * programan con alarmas de Android: llegan aunque Gramonia esté cerrada.
 */
object Avisos {
    private const val PREFS = "gramonia_focus_avisos"
    private const val CANAL_ID = "focus"
    private const val EXTRA_ID = "id"
    private const val EXTRA_TITULO = "titulo"
    private const val EXTRA_TEXTO = "texto"
    private const val EXTRA_CANAL = "canal"

    /** Cancela los avisos anteriores y programa los del plan. */
    fun programar(ctx: Context, plan: Plan.Datos?) {
        val alarmas = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.getStringSet("ids", emptySet())!!.forEach { id ->
            alarmas.cancel(pendiente(ctx, id.toInt(), null, null, null))
        }
        val ahora = System.currentTimeMillis()
        val futuros = plan?.avisos?.filter { it.cuando > ahora } ?: emptyList()
        for (a in futuros) {
            val pi = pendiente(ctx, a.id, a.titulo, a.texto, plan!!.canal)
            val exacta = Build.VERSION.SDK_INT < 31 || alarmas.canScheduleExactAlarms()
            if (exacta) {
                alarmas.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, a.cuando, pi)
            } else {
                alarmas.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, a.cuando, pi)
            }
        }
        prefs.edit().putStringSet("ids", futuros.map { it.id.toString() }.toSet()).apply()
    }

    private fun pendiente(ctx: Context, id: Int, titulo: String?, texto: String?, canal: String?): PendingIntent {
        val intent = Intent(ctx, AvisoReceiver::class.java)
            .putExtra(EXTRA_ID, id)
            .putExtra(EXTRA_TITULO, titulo)
            .putExtra(EXTRA_TEXTO, texto)
            .putExtra(EXTRA_CANAL, canal)
        return PendingIntent.getBroadcast(
            ctx, id, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    fun mostrar(ctx: Context, intent: Intent) {
        val titulo = intent.getStringExtra(EXTRA_TITULO) ?: return
        val texto = intent.getStringExtra(EXTRA_TEXTO) ?: ""
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            val nombre = intent.getStringExtra(EXTRA_CANAL) ?: "Focus"
            nm.createNotificationChannel(NotificationChannel(CANAL_ID, nombre, NotificationManager.IMPORTANCE_HIGH))
        }
        val abrir = PendingIntent.getActivity(
            ctx, 0,
            Intent(ctx, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                .putExtra(MainActivity.EXTRA_AVISO, true),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(ctx, CANAL_ID)
        else @Suppress("DEPRECATION") Notification.Builder(ctx)
        val n = builder
            .setSmallIcon(R.drawable.ic_notificacion)
            .setContentTitle(titulo)
            .setContentText(texto)
            .setContentIntent(abrir)
            .setAutoCancel(true)
            .build()
        nm.notify(intent.getIntExtra(EXTRA_ID, 0), n)
    }
}

class AvisoReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent) = Avisos.mostrar(ctx, intent)
}

/** Al reiniciar el celular o actualizar la app, las alarmas se borran: se vuelven a programar. */
class ArranqueReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent) {
        val plan = Plan.leer(ctx)
        Avisos.programar(ctx, plan)
        VigiaService.encender(ctx, plan)
    }
}
