package ar.knopoff.gramonia_focus

import android.content.Context
import org.json.JSONObject

/**
 * El plan que manda Gramonia (Dart) cada vez que cambia la sesión: cuándo
 * bloquear, qué apps y qué avisos dar. Se guarda en el celular para que el
 * bloqueo y los avisos sigan funcionando con Gramonia cerrada o después de
 * reiniciar el teléfono. Las reglas de qué apps se bloquean están en
 * Bloqueo.kt; el temporizador solo aporta los intervalos.
 */
object Plan {
    private const val PREFS = "gramonia_focus_plan"
    private const val KEY = "plan"

    data class Aviso(val id: Int, val cuando: Long, val titulo: String, val texto: String)

    data class Datos(
        val bloqueos: List<LongArray>,
        val soloElegidas: Boolean,
        val bloqueadas: Set<String>,
        val permitidas: Set<String>,
        val avisos: List<Aviso>,
        val canal: String,
        val vigiaCanal: String,
        val vigiaTitulo: String,
        val vigiaTexto: String,
        val tapaTitulo: String,
        val tapaTexto: String,
        val tapaBoton: String,
    ) {
        fun bloqueandoA(ahora: Long) = bloqueos.any { ahora >= it[0] && ahora < it[1] }

        /** Si queda algo por bloquear (ahora o después de una pausa). */
        fun faltaBloquear(ahora: Long) = bloqueos.any { it[1] > ahora }
    }

    @Volatile private var cacheTexto: String? = null
    @Volatile private var cache: Datos? = null

    fun guardar(ctx: Context, json: String) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).commit()
        cacheTexto = null
    }

    fun leer(ctx: Context): Datos? {
        val texto = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null) ?: return null
        if (texto == cacheTexto) return cache
        val datos = try { parse(texto) } catch (e: Exception) { null }
        cacheTexto = texto
        cache = datos
        return datos
    }

    private fun parse(texto: String): Datos {
        val j = JSONObject(texto)
        val b = j.getJSONArray("bloqueos")
        val bloqueos = (0 until b.length()).map {
            val par = b.getJSONArray(it)
            longArrayOf(par.getLong(0), par.getLong(1))
        }
        fun conjunto(nombre: String): Set<String> {
            val a = j.getJSONArray(nombre)
            return (0 until a.length()).map { a.getString(it) }.toSet()
        }
        val a = j.getJSONArray("avisos")
        val avisos = (0 until a.length()).map {
            val o = a.getJSONObject(it)
            Aviso(o.getInt("id"), o.getLong("cuando"), o.getString("titulo"), o.getString("texto"))
        }
        // Un plan de una versión anterior no los tiene.
        val v = j.optJSONObject("vigia") ?: JSONObject()
        val tapa = j.optJSONObject("tapa") ?: JSONObject()
        return Datos(
            bloqueos = bloqueos,
            soloElegidas = j.getString("modo") == "soloElegidas",
            bloqueadas = conjunto("bloqueadas"),
            permitidas = conjunto("permitidas"),
            avisos = avisos,
            canal = j.optString("canal", "Focus"),
            vigiaCanal = v.optString("canal", "Focus"),
            vigiaTitulo = v.optString("titulo", "Gramonia Focus"),
            vigiaTexto = v.optString("texto", ""),
            tapaTitulo = tapa.optString("titulo", "Gramonia Focus"),
            tapaTexto = tapa.optString("texto", ""),
            tapaBoton = tapa.optString("boton", "Gramonia"),
        )
    }
}
