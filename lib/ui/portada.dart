import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../data/version.dart';
import 'controlador.dart';
import 'tema.dart';
import 'widgets.dart';

/// La portada: la app abre siempre acá. Si hay una sesión en curso, lo
/// muestra y el botón dice "Seguir".
class Portada extends StatelessWidget {
  const Portada({super.key, required this.c});

  static const fondo = 'assets/fondos/mercado_nocturno.webp';

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final s = c.sesion;
    final enCurso = s != null && s.estado(c.ahora).enCurso;
    return Scaffold(
      backgroundColor: const Color(0xFF12324A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            fondo,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedText(
                          Textos.appTitulo,
                          style: tema.textTheme.displayMedium!.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 32),
                        if (enCurso) ...[
                          Panel(
                            child: Text(
                              Textos.portadaEnCurso(
                                Textos.reloj(s.focoRestante(c.ahora)),
                              ),
                              key: const ValueKey('portada-en-curso'),
                              textAlign: TextAlign.center,
                              style: tema.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        FilledButton(
                          key: const ValueKey('jugar'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(220, 64),
                          ),
                          onPressed: c.entrar,
                          child: Text(
                            enCurso ? Textos.seguir : Textos.jugar,
                            style: tema.textTheme.headlineSmall!.copyWith(
                              color: tema.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Panel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Textos.basadoEn,
                            textAlign: TextAlign.center,
                            style: tema.textTheme.bodySmall,
                          ),
                          Text(
                            Textos.versionLabel(appVersion),
                            key: const ValueKey('version'),
                            textAlign: TextAlign.center,
                            style: tema.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton.filledTonal(
                      key: const ValueKey('portada-musica'),
                      tooltip: c.partida.musica
                          ? Textos.musicaApagar
                          : Textos.musicaPrender,
                      icon: Icon(
                        c.partida.musica ? Icons.music_note : Icons.music_off,
                      ),
                      onPressed: () => c.cambiarMusica(!c.partida.musica),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
