import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import '../servicios/plataforma.dart';
import 'controlador.dart';

/// Guía paso a paso para dar los permisos de Focus. Cada paso dice
/// para qué sirve el permiso, si ya está y cómo darlo. Al volver de los
/// Ajustes, se revisa solo.
class PermisosPantalla extends StatelessWidget {
  const PermisosPantalla({super.key, required this.c});

  final Controlador c;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Textos.permisosTitulo)),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final p = c.permisos;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(Textos.permisosIntro, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              _Paso(
                c: c,
                permiso: Permiso.uso,
                titulo: Textos.permisoUsoTitulo,
                para: Textos.permisoUsoPara,
                pasos: Textos.permisoUsoPasos,
                listo: p.uso,
                restringido: p.puedeEstarRestringido,
              ),
              _Paso(
                c: c,
                permiso: Permiso.encima,
                titulo: Textos.permisoEncimaTitulo,
                para: Textos.permisoEncimaPara,
                pasos: Textos.permisoEncimaPasos,
                listo: p.encima,
                restringido: p.puedeEstarRestringido,
              ),
              _Paso(
                c: c,
                permiso: Permiso.notificaciones,
                titulo: Textos.permisoNotifTitulo,
                para: Textos.permisoNotifPara,
                pasos: Textos.permisoNotifPasos,
                listo: p.notificaciones,
              ),
              _Paso(
                c: c,
                permiso: Permiso.alarmas,
                titulo: Textos.permisoAlarmasTitulo,
                para: Textos.permisoAlarmasPara,
                pasos: Textos.permisoAlarmasPasos,
                listo: p.alarmas,
              ),
              _Paso(
                c: c,
                permiso: Permiso.bateria,
                titulo: Textos.permisoBateriaTitulo,
                para: Textos.permisoBateriaPara,
                pasos: Textos.permisoBateriaPasos,
                listo: p.bateria,
              ),
              const SizedBox(height: 8),
              const Text(Textos.permisosQuitar, textAlign: TextAlign.center),
            ],
          );
        },
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso({
    required this.c,
    required this.permiso,
    required this.titulo,
    required this.para,
    required this.pasos,
    required this.listo,
    this.restringido = false,
  });

  final Controlador c;
  final Permiso permiso;
  final String titulo;
  final String para;
  final List<String> pasos;
  final bool listo;

  /// Si Android puede tenerlo restringido: se explica cómo destrabarlo.
  final bool restringido;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleMedium,
            ),
            Center(
              child: Chip(
                avatar: Icon(
                  listo ? Icons.check_circle : Icons.radio_button_unchecked,
                ),
                label: Text(listo ? Textos.permisoListo : Textos.permisoFalta),
              ),
            ),
            Text(para, textAlign: TextAlign.center),
            if (!listo) ...[
              const SizedBox(height: 8),
              for (final (i, paso) in pasos.indexed)
                Text('${i + 1}. $paso', textAlign: TextAlign.center),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => c.plataforma.abrirPermiso(permiso),
                child: const Text(Textos.permisoAbrir),
              ),
              if (restringido)
                _Restringido(
                  onAbrir: () => c.plataforma.abrirPermiso(Permiso.infoApp),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cómo destrabar la "configuración restringida" de Android 13 en adelante.
class _Restringido extends StatelessWidget {
  const _Restringido({required this.onAbrir});

  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: const Text(
        Textos.permisoRestringidoTitulo,
        textAlign: TextAlign.center,
      ),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final (i, paso) in Textos.permisoRestringidoPasos.indexed)
          Text(i == 0 ? paso : '$i. $paso', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: onAbrir,
          child: const Text(Textos.permisoAbrirInfo),
        ),
      ],
    );
  }
}
