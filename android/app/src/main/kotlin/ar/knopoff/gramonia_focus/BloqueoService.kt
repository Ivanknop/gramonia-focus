package ar.knopoff.gramonia_focus

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent

/**
 * Servicio de Accesibilidad del modo profundo. Solo mira qué app pasa al
 * frente (no lee lo que hay en pantalla). Si es una app que descansa y hay
 * concentración profunda, vuelve al inicio y abre Gramonia con un aviso.
 * Es lo mismo que hacen Focus Friend y otras apps de concentración: Android
 * no deja que una app común apague a otra.
 */
class BloqueoService : AccessibilityService() {
    private var libres: Set<String> = emptySet()
    private var lanzables: Set<String> = emptySet()
    private var actualizadoEn = 0L
    private var ultimo = ""
    private var ultimoEn = 0L

    override fun onServiceConnected() {
        refrescar(System.currentTimeMillis())
    }

    private fun refrescar(ahora: Long) {
        libres = Bloqueo.siempreLibres(this)
        lanzables = Bloqueo.lanzables(this)
        actualizadoEn = ahora
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val paquete = event.packageName?.toString() ?: return
        val ahora = System.currentTimeMillis()
        val plan = Plan.leer(this) ?: return
        if (!plan.bloqueandoA(ahora)) return
        // Las apps instaladas cambian poco: se revisan cada 5 minutos.
        if (ahora - actualizadoEn > 5 * 60 * 1000) refrescar(ahora)
        if (!Bloqueo.debeBloquear(plan, paquete, ahora, libres, lanzables)) return
        // Una app puede mandar varios eventos seguidos al abrirse.
        if (paquete == ultimo && ahora - ultimoEn < 1500) return
        ultimo = paquete
        ultimoEn = ahora

        performGlobalAction(GLOBAL_ACTION_HOME)
        val abrir = Intent(this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            .putExtra(MainActivity.EXTRA_APP_BLOQUEADA, paquete)
        try { startActivity(abrir) } catch (_: Exception) {}
    }

    override fun onInterrupt() {}
}
