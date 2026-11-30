/// Apps conocidas y en qué grupo arrancan, para las que no traen categoría o
/// la traen mal (WhatsApp dice "social"). La regla está en
/// `lib/logica/clasificacion.dart`.
library;

import '../logica/clasificacion.dart';

const clasificador = Clasificador(
  conocidas: _conocidas,
  palabrasPermitidas: _palabras,
);

const _p = GrupoApp.permitida;
const _n = GrupoApp.siNecesitas;
const _d = GrupoApp.descansa;

const _conocidas = {
  // ── Redes ──
  'com.instagram.android': _d,
  'com.instagram.barcelona': _d, // Threads
  'com.zhiliaoapp.musically': _d, // TikTok
  'com.ss.android.ugc.trill': _d,
  'com.facebook.katana': _d,
  'com.facebook.lite': _d,
  'com.twitter.android': _d, // X
  'com.snapchat.android': _d,
  'com.pinterest': _d,
  'com.reddit.frontpage': _d,
  'com.bereal.ft': _d,
  'com.tumblr': _d,
  // ── Video y entretenimiento ──
  'com.google.android.youtube': _d,
  'com.google.android.apps.youtube.kids': _d,
  'com.netflix.mediaclient': _d,
  'com.disney.disneyplus': _d,
  'com.amazon.avod.thirdpartyclient': _d,
  'com.wbd.stream': _d, // Max
  'tv.twitch.android.app': _d,
  'tv.pluto.android': _d,
  'com.crunchyroll.crunchyroid': _d,
  // ── Juegos ──
  'com.roblox.client': _d,
  'com.mojang.minecraftpe': _d,
  'com.supercell.brawlstars': _d,
  'com.supercell.clashroyale': _d,
  'com.dts.freefireth': _d,
  'com.kiloo.subwaysurf': _d,
  // ── Navegadores ──
  'com.android.chrome': _d,
  'org.mozilla.firefox': _d,
  'com.sec.android.app.sbrowser': _d,
  'com.microsoft.emmx': _d,
  'com.opera.browser': _d,
  'com.opera.mini.native': _d,
  'com.brave.browser': _d,
  'com.duckduckgo.mobile.android': _d,
  // ── Mensajería ──
  'com.whatsapp': _n,
  'com.whatsapp.w4b': _n,
  'org.telegram.messenger': _n,
  'org.thoughtcrime.securesms': _n, // Signal
  'com.facebook.orca': _n, // Messenger
  'com.google.android.apps.messaging': _n,
  'com.samsung.android.messaging': _n,
  'com.android.mms': _n,
  'com.discord': _n,
  // ── Música ──
  'com.spotify.music': _n,
  'com.google.android.apps.youtube.music': _n,
  'com.apple.android.music': _n,
  'deezer.android.app': _n,
  'com.soundcloud.android': _n,
  'com.amazon.mp3': _n,
  // ── Correo, calendario, notas y trabajo ──
  'com.google.android.gm': _p,
  'com.microsoft.office.outlook': _p,
  'com.google.android.calendar': _p,
  'com.samsung.android.calendar': _p,
  'com.google.android.keep': _p,
  'com.samsung.android.app.notes': _p,
  'com.google.android.apps.tasks': _p,
  'com.todoist': _p,
  'com.microsoft.todos': _p,
  'notion.id': _p,
  'com.google.android.apps.docs': _p, // Drive
  'com.google.android.apps.docs.editors.docs': _p,
  'com.google.android.apps.docs.editors.sheets': _p,
  'com.google.android.apps.docs.editors.slides': _p,
  'com.microsoft.office.officehubrow': _p,
  'com.microsoft.office.word': _p,
  'com.microsoft.office.excel': _p,
  'com.microsoft.teams': _p,
  'com.Slack': _p,
  'us.zoom.videomeetings': _p,
  'com.google.android.apps.tachyon': _p, // Meet
  'com.google.android.apps.classroom': _p,
  'com.duolingo': _p,
  'com.google.android.apps.translate': _p,
  // ── Mapas y viajes ──
  'com.google.android.apps.maps': _p,
  'com.waze': _p,
  'com.ubercab': _p,
  // ── Utilidades ──
  'com.google.android.calculator': _p,
  'com.sec.android.app.popupcalculator': _p,
  'com.google.android.deskclock': _p,
  'com.android.deskclock': _p,
  'com.sec.android.app.clockpackage': _p,
  'com.android.camera': _p,
  'com.android.camera2': _p,
  'com.google.android.GoogleCamera': _p,
  'com.sec.android.app.camera': _p,
  'com.google.android.apps.nbu.files': _p,
  'com.sec.android.app.myfiles': _p,
  'com.google.android.documentsui': _p,
  'com.google.android.contacts': _p,
  'com.samsung.android.app.contacts': _p,
  // ── Salud ──
  'com.google.android.apps.fitness': _p,
  'com.sec.android.app.shealth': _p,
  // ── Bancos y billeteras de Argentina ──
  'com.mercadopago.wallet': _p,
  'ar.com.bancar.uala': _p,
  'com.brubank': _p,
  'com.mosync.app_Banco_Galicia': _p,
  'ar.com.santander.rio.mbanking': _p,
  'com.bbva.nxt_argentina': _p,
  'com.playdigital.modo': _p,
  'com.tarjetanaranja.ncuenta': _p,
};

/// Palabras del nombre, por si el paquete no está en la lista (cambia según
/// la marca del celular y el banco).
const _palabras = {
  'banco',
  'bank',
  'banca',
  'bna',
  'bbva',
  'dni', // Cuenta DNI
  'calculadora',
  'calculator',
  'calendario',
  'calendar',
  'reloj',
  'clock',
  'camara',
  'camera',
  'archivos',
  'files',
  'notas',
  'notes',
  'tareas',
  'tasks',
  'correo',
  'mail',
  'email',
  'mapas',
  'maps',
  'contactos',
  'contacts',
  'salud',
  'health',
  'linterna',
  'clima',
};
