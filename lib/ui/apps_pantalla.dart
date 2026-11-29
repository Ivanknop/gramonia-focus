import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../logica/bloqueo.dart';
import '../servicios/plataforma.dart';
import 'controlador.dart';

/// Elegir, app por app, cuáles descansan en el modo profundo (o cuáles
/// quedan permitidas).
class AppsPantalla extends StatefulWidget {
  const AppsPantalla({super.key, required this.c});

  final Controlador c;

  @override
  State<AppsPantalla> createState() => _AppsPantallaState();
}

class _AppsPantallaState extends State<AppsPantalla> {
  List<AppInstalada>? _apps;
  var _buscar = '';

  @override
  void initState() {
    super.initState();
    widget.c.plataforma.apps().then(
      (a) => mounted ? setState(() => _apps = a) : null,
      onError: (_) => mounted ? setState(() => _apps = const []) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Scaffold(
      appBar: AppBar(title: const Text(Textos.appsTitulo)),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final b = c.partida.bloqueo;
          final todas = b.modo == ModoLista.todasMenosPermitidas;
          final apps = _apps;
          final filtro = _buscar.toLowerCase();
          final visibles = apps
              ?.where((a) => a.nombre.toLowerCase().contains(filtro))
              .toList();
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<ModoLista>(
                  segments: const [
                    ButtonSegment(
                      value: ModoLista.soloElegidas,
                      label: Text(Textos.appsModoElegidas),
                    ),
                    ButtonSegment(
                      value: ModoLista.todasMenosPermitidas,
                      label: Text(Textos.appsModoTodas),
                    ),
                  ],
                  selected: {b.modo},
                  onSelectionChanged: (s) =>
                      c.cambiarBloqueo(b.conModo(s.first)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  todas ? Textos.appsAyudaTodas : Textos.appsAyudaElegidas,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: Textos.appsBuscar,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (t) => setState(() => _buscar = t),
                ),
              ),
              if (visibles == null)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text(Textos.appsCargando)),
                )
              else if (apps!.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    c.permisos.sdk == 0
                        ? Textos.appsSoloAndroid
                        : Textos.appsNinguna,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final app in visibles ?? const <AppInstalada>[])
                _FilaApp(
                  app: app,
                  marcada: todas
                      ? b.permitidas.contains(app.paquete)
                      : b.bloqueadas.contains(app.paquete),
                  onCambiar: () => c.cambiarBloqueo(b.alternar(app.paquete)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FilaApp extends StatelessWidget {
  const _FilaApp({
    required this.app,
    required this.marcada,
    required this.onCambiar,
  });

  final AppInstalada app;
  final bool marcada;
  final VoidCallback onCambiar;

  @override
  Widget build(BuildContext context) {
    final icono = app.icono;
    final dibujo = icono == null
        ? const Icon(Icons.android, size: 40)
        : Image.memory(icono, width: 40, height: 40, gaplessPlayback: true);
    if (app.libre) {
      return ListTile(
        leading: dibujo,
        title: Text(app.nombre),
        subtitle: const Text(Textos.appsSiempreLibre),
        trailing: const Icon(Icons.lock_open),
      );
    }
    return SwitchListTile(
      secondary: dibujo,
      title: Text(app.nombre),
      value: marcada,
      onChanged: (_) => onCambiar(),
    );
  }
}
