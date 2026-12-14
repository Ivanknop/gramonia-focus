import 'package:gramonia_core/gramonia_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'servicios/almacen.dart';
import 'servicios/musica.dart';
import 'servicios/plataforma.dart';
import 'ui/controlador.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses(
    nunitoLicense: 'canon/assets/fuentes/Nunito/OFL.txt',
    luckiestGuyLicense: 'canon/assets/fuentes/LuckiestGuy/LICENSE.txt',
  );
  final c = Controlador(
    almacen: AlmacenArchivo(),
    plataforma: PlataformaAndroid(),
    musica: MusicaApp(),
  );
  runApp(GramoniaFocusApp(c: c));
  c.cargar();
}
