package ar.knopoff.gramonia_focus

import android.content.Context
import android.graphics.BitmapFactory
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.Build
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView

/**
 * La tapa: una ventana que cubre la app que descansa mientras vuelve Gramonia
 * (permiso "Mostrar sobre otras apps"). Algunos celulares no dejan abrir una
 * pantalla desde atrás: ahí la tapa queda puesta, y la app igual no se puede
 * usar. El gesto de ir al inicio sigue funcionando.
 */
class Tapa(private val ctx: Context, private val alTocar: () -> Unit) {
    private var vista: View? = null

    fun mostrar(plan: Plan.Datos) {
        if (vista != null) return
        val v = armar(plan)
        val tipo = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
        }
        val p = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            tipo,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.OPAQUE,
        )
        if (Build.VERSION.SDK_INT >= 28) {
            p.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        try {
            ventanas().addView(v, p)
            vista = v
        } catch (_: Exception) {
            // Sin el permiso no hay tapa: igual se intenta volver a Gramonia.
        }
    }

    fun ocultar() {
        val v = vista ?: return
        vista = null
        try { ventanas().removeViewImmediate(v) } catch (_: Exception) {}
    }

    private fun ventanas() = ctx.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    private fun armar(plan: Plan.Datos): View {
        val dp = ctx.resources.displayMetrics.density
        fun px(n: Int) = (n * dp).toInt()
        val columna = LinearLayout(ctx).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(px(24), px(24), px(24), px(24))
        }
        dibujo()?.let { columna.addView(it, LinearLayout.LayoutParams(px(240), px(240))) }
        fun texto(t: String, tamano: Float, negrita: Boolean) = TextView(ctx).apply {
            text = t
            textSize = tamano
            gravity = Gravity.CENTER
            setTextColor(Color.WHITE)
            if (negrita) typeface = Typeface.DEFAULT_BOLD
            setPadding(0, px(16), 0, 0)
        }
        columna.addView(texto(plan.tapaTitulo, 26f, true))
        columna.addView(texto(plan.tapaTexto, 18f, false))
        columna.addView(
            Button(ctx).apply {
                text = plan.tapaBoton
                isAllCaps = false
                textSize = 18f
                setPadding(px(24), px(12), px(24), px(12))
                setOnClickListener { alTocar() }
            },
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { topMargin = px(28) },
        )
        // "Atrás" no llega a la app de abajo.
        return object : FrameLayout(ctx) {
            override fun dispatchKeyEvent(e: KeyEvent): Boolean =
                e.keyCode == KeyEvent.KEYCODE_BACK || super.dispatchKeyEvent(e)
        }.apply {
            setBackgroundColor(Color.rgb(0x12, 0x32, 0x4A))
            addView(
                columna,
                FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.MATCH_PARENT,
                ),
            )
        }
    }

    /** El mismo dibujo que usa Flutter, que va adentro del APK. */
    private fun dibujo(): ImageView? = try {
        ctx.assets.open("flutter_assets/canon/assets/personajes/magali_triste.webp").use { s ->
            ImageView(ctx).apply { setImageBitmap(BitmapFactory.decodeStream(s)) }
        }
    } catch (_: Exception) { null }
}
