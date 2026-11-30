package ar.knopoff.gramonia_focus

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import android.telecom.TelecomManager
import android.view.inputmethod.InputMethodManager

/** Reglas de qué apps se pueden bloquear. */
object Bloqueo {
    /**
     * Apps que nunca se bloquean: Gramonia, la pantalla de inicio, el
     * teléfono, los Ajustes (para poder quitar permisos siempre), el
     * teclado y el sistema.
     */
    fun siempreLibres(ctx: Context): Set<String> {
        val pm = ctx.packageManager
        val libres = mutableSetOf(
            ctx.packageName,
            "android",
            "com.android.systemui",
            "com.android.settings",
            "com.android.emergency",
            "com.android.phone",
            "com.android.server.telecom",
        )
        libres += queAbren(ctx, Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME))
        pm.resolveActivity(Intent(Settings.ACTION_SETTINGS), 0)?.let { libres.add(it.activityInfo.packageName) }
        try {
            val telecom = ctx.getSystemService(Context.TELECOM_SERVICE) as TelecomManager
            telecom.defaultDialerPackage?.let { libres.add(it) }
        } catch (_: Exception) {}
        try {
            val imm = ctx.getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
            imm.enabledInputMethodList.forEach { libres.add(it.packageName) }
        } catch (_: Exception) {}
        return libres
    }

    /** Apps que aparecen en el menú del celular (las que se pueden abrir). */
    fun lanzables(ctx: Context): Set<String> =
        queAbren(ctx, Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER))

    /** Apps que abren cualquier página web. */
    fun navegadores(ctx: Context): Set<String> = queAbren(
        ctx,
        Intent(Intent.ACTION_VIEW, Uri.fromParts("https", "", null)).addCategory(Intent.CATEGORY_BROWSABLE),
        PackageManager.MATCH_ALL,
    )

    private fun queAbren(ctx: Context, intent: Intent, opciones: Int = 0): Set<String> =
        @Suppress("DEPRECATION")
        ctx.packageManager.queryIntentActivities(intent, opciones).map { it.activityInfo.packageName }.toSet()

    /** Si hay que bloquear [paquete] según el plan, a la hora [ahora]. */
    fun debeBloquear(
        plan: Plan.Datos,
        paquete: String,
        ahora: Long,
        libres: Set<String>,
        lanzables: Set<String>,
    ): Boolean {
        if (!plan.bloqueandoA(ahora) || paquete in libres) return false
        return if (plan.soloElegidas) {
            paquete in plan.bloqueadas
        } else {
            // Solo apps que se abren desde el menú: así no se bloquean
            // ventanas del sistema.
            paquete in lanzables && paquete !in plan.permitidas
        }
    }
}
