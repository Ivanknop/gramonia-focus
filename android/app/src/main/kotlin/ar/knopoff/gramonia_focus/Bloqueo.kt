package ar.knopoff.gramonia_focus

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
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
        val inicio = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        pm.queryIntentActivities(inicio, 0).forEach { libres.add(it.activityInfo.packageName) }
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
    fun lanzables(ctx: Context): Set<String> {
        val pm = ctx.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val lista = if (Build.VERSION.SDK_INT >= 33) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION") pm.queryIntentActivities(intent, 0)
        }
        return lista.map { it.activityInfo.packageName }.toSet()
    }

    /** Apps que abren cualquier página web. */
    fun navegadores(ctx: Context): Set<String> {
        val intent = Intent(Intent.ACTION_VIEW, Uri.fromParts("https", "", null))
            .addCategory(Intent.CATEGORY_BROWSABLE)
        @Suppress("DEPRECATION")
        return ctx.packageManager.queryIntentActivities(intent, PackageManager.MATCH_ALL)
            .map { it.activityInfo.packageName }.toSet()
    }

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
