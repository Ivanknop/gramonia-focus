import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'servicios/almacen.dart';
import 'servicios/musica.dart';
import 'servicios/plataforma.dart';
import 'ui/controlador.dart';
import 'ui/tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final c = Controlador(
    almacen: AlmacenArchivo(),
    plataforma: PlataformaAndroid(),
    musica: MusicaApp(),
  );
  runApp(GramoniaFocusApp(c: c));
  c.cargar();
}
