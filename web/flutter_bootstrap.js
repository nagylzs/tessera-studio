{{flutter_js}}
{{flutter_build_config}}

// Everything comes from the site that serves the app: Flutter's defaults
// fetch CanvasKit from www.gstatic.com and the fonts for glyphs the bundled
// ones lack from fonts.gstatic.com, requests the user did not start
// (store/privacy). The fonts folder is filled by tool/web_site.sh.
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: 'canvaskit/',
    fontFallbackBaseUrl: 'fonts/',
  },
});
