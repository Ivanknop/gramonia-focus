import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/focus_datos.dart';
import '../data/textos.dart';
import '../data/version.dart';
import '../logica/estadisticas.dart';
import '../logica/sesion.dart';
import 'controlador.dart';
import 'creditos_pantalla.dart';
import 'focus_pantalla.dart';
import 'widgets.dart';

/// Pestaña Perfil: estadísticas, historial y ajustes.
class PerfilPantalla extends StatelessWidget {
  const PerfilPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final g = c.partida;
        final t = c.ahora;
        final e = Estadisticas.de(g.historial, g.inventario, c.motor, t);
        final datos = [
          (Textos.statFocoTotal, Textos.minutos(e.focoTotalMs ~/ 60000)),
          (Textos.statCompletadas, '${e.completadas}'),
          (Textos.statInterrumpidas, '${e.interrumpidas}'),
          (Textos.statObjetos, '${e.objetosDistintos}'),
          (Textos.statUnidades, '${e.unidades}'),
          (Textos.statAventurasIniciadas, '${e.aventurasIniciadas}'),
          (Textos.statAventurasCompletadas, '${e.aventurasCompletadas}'),
          (Textos.statProgreso, '${(e.progresoGeneral * 100).floor()} %'),
        ];
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const TituloPestana(Textos.perfilTitulo),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final (titulo, valor) in datos)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(valor, style: tema.textTheme.titleLarge),
                            Text(
                              titulo,
                              textAlign: TextAlign.center,
                              style: tema.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _Nombre(c: c),
              const SizedBox(height: 16),
              Text(
                Textos.comoTeHablo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SegmentedButton<Genero>(
                segments: [
                  for (final g in Genero.values)
                    ButtonSegment(value: g, label: Text(Textos.genero(g))),
                ],
                selected: {?g.genero},
                emptySelectionAllowed: true,
                onSelectionChanged: (s) =>
                    s.isEmpty ? null : c.elegirGenero(s.first),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(g.musica ? Icons.music_note : Icons.music_off),
                  const SizedBox(width: 8),
                  Text(Textos.musica, style: tema.textTheme.titleMedium),
                  const SizedBox(width: 8),
                  Switch(
                    key: const ValueKey('musica'),
                    value: g.musica,
                    onChanged: c.cambiarMusica,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _AjustesFocus(c: c),
              const SizedBox(height: 16),
              Text(
                Textos.historialTitulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium,
              ),
              if (g.historial.isEmpty)
                const Text(Textos.historialVacio, textAlign: TextAlign.center),
              for (final s in g.historial.reversed.take(50))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        '${Textos.duracion(s.focoHecho(t))} · ${Textos.estadoSesion(s.estado(t).name)}',
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        [
                          Textos.fechaHora(
                            DateTime.fromMillisecondsSinceEpoch(
                              s.inicio ?? s.creada,
                            ),
                          ),
                          // De antes de la 0.2.0.
                          if (s.config.modo == ModoFocus.normal)
                            Textos.modoNormal,
                        ].join(' · '),
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              TextButton(
                key: const ValueKey('perfil-creditos'),
                onPressed: () => abrirCreditos(context),
                child: const Text(Textos.creditosBoton),
              ),
              Text(
                Textos.versionLabel(appVersion),
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// El nombre de quien juega. Se guarda mientras se escribe.
class _Nombre extends StatefulWidget {
  const _Nombre({required this.c});

  final Controlador c;

  @override
  State<_Nombre> createState() => _NombreState();
}

class _NombreState extends State<_Nombre> {
  late final _texto = TextEditingController(text: widget.c.partida.nombre);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CampoNombre(
    key: const ValueKey('perfil-nombre'),
    controller: _texto,
    etiqueta: Textos.nombrePerfil,
    onChanged: widget.c.cambiarNombre,
  );
}

/// Lo que se configura una vez y no hace falta ver antes de cada focus:
/// qué apps descansan, los descansos y los permisos.
class _AjustesFocus extends StatelessWidget {
  const _AjustesFocus({required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final f = c.partida.focus;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            Textos.ajustesFocusTitulo,
            textAlign: TextAlign.center,
            style: tema.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('perfil-apps'),
            onPressed: () => abrirApps(context, c),
            icon: const Icon(Icons.apps),
            label: const Text(Textos.appsBoton),
          ),
          OutlinedButton.icon(
            key: const ValueKey('perfil-permisos'),
            onPressed: () => abrirPermisos(context, c),
            icon: const Icon(Icons.security),
            label: const Text(Textos.permisosBoton),
          ),
          const SizedBox(height: 12),
          Text(
            Textos.descansosTitulo,
            textAlign: TextAlign.center,
            style: tema.textTheme.titleSmall,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final o in opcionesDescanso)
                ChoiceChip(
                  key: ValueKey('descanso-${o.id}'),
                  label: Text(Textos.descanso(o.id)),
                  selected: f.descansoId == o.id,
                  onSelected: (_) => c.elegirDescanso(o.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
