import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../data/version.dart';
import '../logica/estadisticas.dart';
import '../logica/genero.dart';
import 'controlador.dart';
import 'focus_pantalla.dart';
import 'tema.dart';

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
              Center(
                child: OutlinedText(
                  Textos.perfilTitulo,
                  style: tema.textTheme.headlineMedium!.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.2,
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
              Text(Textos.comoTeHablo, style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<Genero>(
                segments: const [
                  ButtonSegment(
                    value: Genero.chico,
                    label: Text(Textos.generoChico),
                  ),
                  ButtonSegment(
                    value: Genero.chica,
                    label: Text(Textos.generoChica),
                  ),
                  ButtonSegment(
                    value: Genero.neutro,
                    label: Text(Textos.generoNeutro),
                  ),
                ],
                selected: {?g.genero},
                emptySelectionAllowed: true,
                onSelectionChanged: (s) =>
                    s.isEmpty ? null : c.elegirGenero(s.first),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.security),
                title: const Text(Textos.permisosBoton),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrirPermisos(context, c),
              ),
              ListTile(
                leading: const Icon(Icons.apps),
                title: const Text(Textos.appsBoton),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrirApps(context, c),
              ),
              const SizedBox(height: 16),
              Text(Textos.historialTitulo, style: tema.textTheme.titleMedium),
              if (g.historial.isEmpty) const Text(Textos.historialVacio),
              for (final s in g.historial.reversed.take(50))
                ListTile(
                  dense: true,
                  leading: Icon(
                    s.config.modo.name == 'profundo'
                        ? Icons.do_not_disturb_on_outlined
                        : Icons.timer_outlined,
                  ),
                  title: Text(
                    '${Textos.duracion(s.focoHecho(t))} · ${Textos.estadoSesion(s.estado(t).name)}',
                  ),
                  subtitle: Text(
                    '${Textos.fechaHora(DateTime.fromMillisecondsSinceEpoch(s.inicio ?? s.creada))} · '
                    '${Textos.modo(s.config.modo.name)}',
                  ),
                ),
              const SizedBox(height: 16),
              const Text(Textos.creditos, textAlign: TextAlign.center),
              Text(
                Textos.versionLabel(appVersion),
                textAlign: TextAlign.center,
                style: tema.textTheme.bodySmall,
              ),
              TextButton(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: Textos.appTitulo,
                ),
                child: const Text(Textos.licencias),
              ),
            ],
          ),
        );
      },
    );
  }
}
