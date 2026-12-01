import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_flutter.dart';

import 'app.dart';
import 'di.dart';
import 'files/open_requests.dart';
import 'files/web_start.dart';
import 'licenses.dart';
import 'platform/window_appearance.dart';
import 'state/app_state.dart';
import 'state/settings.dart';
import 'style/style_gallery.dart';

/// Desktop runners pass the command line through: the single optional
/// argument is a file path or an http(s) URL to open right away (extra
/// arguments are ignored). Android, iOS and macOS deliver "Open with…",
/// share-sheet, AirDrop and Finder files through [OpenRequests]; the web
/// version opens a file of its own site named by the address
/// ([webStartSource]).
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  registerServices();
  final settings = GetIt.I<AppSettings>();
  await settings.load(); // before the first frame: no flash
  // The Mac's title bar follows the Theme setting, now and on every change.
  effect(() => GetIt.I<WindowAppearance>().apply(settings.themeMode.value));
  GetIt.I.registerSingleton<StyleGallery>(await StyleGallery.load());
  final state = GetIt.I<AppState>();
  final source = kIsWeb
      ? webStartSource(Uri.base)
      : (args.isEmpty ? null : args.first);
  if (source != null) state.loadFrom(source);
  GetIt.I<OpenRequests>().requests.listen(state.handleOpenRequest);
  runApp(const TesseraStudioApp());
}
