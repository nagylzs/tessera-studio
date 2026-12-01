/// The file a link asks the web version to open at start: the `open`
/// query parameter of the page's address, [base], as in
/// `…/app/?open=demo/Sales%202025.tsnp`. It is resolved against the page
/// and returned as an absolute URL for `AppState.loadFrom`.
///
/// Only a file of the page's own site: a link must not be able to make
/// the app fetch from somewhere else, as the only network traffic is
/// what the user starts. Anything else is no request, `null`.
String? webStartSource(Uri base) {
  final open = base.queryParameters['open'];
  if (open == null || open.trim().isEmpty) return null;
  if (base.scheme != 'http' && base.scheme != 'https') return null;
  final Uri target;
  try {
    target = base.resolve(open.trim());
  } on FormatException {
    return null;
  }
  if (target.scheme != base.scheme ||
      target.host != base.host ||
      target.port != base.port) {
    return null;
  }
  return target.removeFragment().toString();
}
