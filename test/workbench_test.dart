import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:get_it/get_it.dart';
import 'package:tessera_flutter/tessera_flutter.dart';
import 'package:tessera_studio/app.dart';
import 'package:tessera_studio/export/export_format.dart';
import 'package:tessera_studio/export/export_target.dart';
import 'package:tessera_studio/files/clipboard_reader.dart';
import 'package:tessera_studio/files/document_loader.dart';
import 'package:tessera_studio/files/file_format.dart';
import 'package:tessera_studio/files/file_opener.dart';
import 'package:tessera_studio/files/opened_document.dart';
import 'package:tessera_studio/pages/workbench_page.dart';
import 'package:tessera_studio/platform/system_bars.dart';
import 'package:tessera_studio/state/app_state.dart';
import 'package:tessera_studio/state/cube_state.dart';
import 'package:tessera_studio/state/layout_store.dart';
import 'package:tessera_studio/state/schema_store.dart';
import 'package:tessera_studio/state/settings.dart';
import 'package:tessera_studio/style/style_gallery.dart';
import 'package:tessera_studio/widgets/editors_panel.dart';

import 'fakes.dart';

const csv = 'region,product,amount\nEU,p1,10\nUS,p2,20\nEU,p2,5\n';

/// Picks [name] with [text]; a test may change both to open another file.
final class _Opener implements FileOpener {
  String name = 'sales.csv';
  String text = csv;

  @override
  Future<OpenedDocument?> pick({String? dialogTitle}) async => OpenedDocument(
    name: name,
    format: FileFormat.csv,
    bytes: Uint8List.fromList(text.codeUnits),
  );
}

late MemoryLayoutStore layouts;
late _Opener _opener;
late MemorySettingsStore settingsStore;
late FakeSystemBars bars;
late FakeExportTarget exports;

void _register({bool canShare = false, bool? sharesFirst}) {
  _opener = _Opener();
  exports = FakeExportTarget(canShare: canShare, sharesFirst: sharesFirst);
  settingsStore = MemorySettingsStore();
  bars = FakeSystemBars();
  GetIt.I
    ..registerSingleton<SystemBars>(bars)
    ..registerSingleton<ExportTarget>(exports)
    ..registerSingleton<FileOpener>(_opener)
    ..registerSingleton<ClipboardReader>(FakeClipboard())
    ..registerSingleton<DocumentLoader>(FakeLoader())
    ..registerSingleton<SchemaStore>(MemorySchemaStore())
    ..registerSingleton<LayoutStore>(layouts = MemoryLayoutStore())
    ..registerSingleton<StyleGallery>(testGallery())
    ..registerSingleton<AppSettings>(AppSettings(settingsStore))
    ..registerSingleton<AppState>(AppState());
}

Future<void> _tapAndWait(WidgetTester tester, Finder finder) =>
    _doAndWait(tester, () => tester.tap(finder));

/// Runs [action] for real (inference and import do not advance on the
/// fake clock) and waits until the app is no longer busy.
Future<void> _doAndWait(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final state = GetIt.I<AppState>();
  await tester.runAsync(() async {
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    for (var i = 0; i < 500 && state.busy.value; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await tester.pump();
    }
  });
  await tester.pumpAndSettle();
}

/// Opens sales.csv and accepts the inferred schema.
Future<void> _toCube(WidgetTester tester) async {
  await tester.pumpWidget(const TesseraStudioApp());
  await _tapAndWait(tester, find.widgetWithText(FilledButton, 'Open file…'));
  // Wide bars have a labelled button, narrow ones an icon with a tooltip.
  final labelled = find.widgetWithText(FilledButton, 'Continue');
  await _tapAndWait(
    tester,
    labelled.evaluate().isEmpty ? find.byTooltip('Continue') : labelled,
  );
  expect(find.byType(WorkbenchPage), findsOneWidget);
  expect(find.byType(CubeView), findsOneWidget);
}

/// A spec as JSON: specs have no value equality.
Map<String, Object?> _spec(CubeSpec spec) => CubeJson.standard.encodeSpec(spec);

void _size(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() => GetIt.I.reset());

  testWidgets('a wide window imports and shows the editors inline', (
    tester,
  ) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    expect(find.byType(EditorsPanel), findsOneWidget);
    expect(find.byType(AxisEditor), findsNWidgets(2));
    expect(find.byType(CurrentCellLine), findsOneWidget);
    expect(find.textContaining('3 records, 3 columns'), findsOneWidget);
    expect(find.byTooltip('Filter…'), findsOneWidget);
    expect(find.byTooltip('Editors'), findsNothing);
    // rows on the lowest-cardinality text column: region (EU, US)
    expect(find.text('EU'), findsOneWidget);
    expect(find.text('US'), findsOneWidget);

    await tester.tap(find.textContaining('tap for the import report'));
    await tester.pumpAndSettle();
    expect(find.text('Import report'), findsOneWidget);
    expect(find.text('3 rows imported'), findsOneWidget);
  });

  testWidgets('the editors keep clear of a status column at the side', (
    tester,
  ) async {
    // an iPhone Duo's inner display in landscape
    _size(tester, 951, 669);
    tester.view.padding = const FakeViewPadding(right: 84, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(right: 84, bottom: 34);
    _register();
    await _toCube(tester);
    expect(tester.getRect(find.byType(EditorsPanel)).right, 951 - 84);
    expect(tester.getRect(find.byType(CubeView)).right, 951 - 84);
    expect(tester.getRect(find.byType(EditorsPanel)).left, 0);
  });

  testWidgets('a narrow window shows the cube alone; the sheet holds the '
      'editors; the menu switches layouts', (tester) async {
    _size(tester, 400, 800);
    _register();
    await _toCube(tester);
    expect(find.byType(EditorsPanel), findsNothing);
    expect(find.byType(AxisEditor), findsNothing);
    expect(find.byTooltip('Filter…'), findsNothing);

    await tester.tap(find.byTooltip('Editors'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AxisEditor), findsNWidgets(2));
    expect(find.byType(CurrentCellLine), findsOneWidget);
    await tester.tapAt(const Offset(200, 20)); // dismiss
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editors on top'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorsPanel), findsOneWidget);
    expect(settingsStore.cubeLayout, 'editors');
    expect(GetIt.I<AppSettings>().cubeLayout.value, CubePageLayout.editors);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editors on top'));
    await tester.pumpAndSettle();
    expect(find.byType(EditorsPanel), findsNothing);
    expect(settingsStore.cubeLayout, 'cubeOnly');
  });

  testWidgets('a tap on a value toggles full screen in the narrow layout', (
    tester,
  ) async {
    _size(tester, 400, 800);
    _register();
    await _toCube(tester);
    // counts by region: EU 2, US 1, total 3
    Finder value(String text) =>
        find.descendant(of: find.byType(CubeView), matching: find.text(text));
    expect(find.byType(AppBar), findsOneWidget);

    await tester.tap(value('2'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
    expect(bars.calls, ['hide']);

    await tester.tap(value('1'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(bars.calls, ['hide', 'show']);

    // back leaves full screen and keeps the file open
    await tester.tap(value('2'));
    await tester.pumpAndSettle();
    expect(bars.hidden, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(WorkbenchPage), findsOneWidget);
    expect(bars.hidden, isFalse);

    // a mouse click only selects
    await tester.tap(value('3'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(bars.calls, hasLength(4));

    // closing the file in full screen brings the bars back
    await tester.tap(value('2'));
    await tester.pumpAndSettle();
    expect(bars.hidden, isTrue);
    GetIt.I<AppState>().closeFile();
    await tester.pumpAndSettle();
    expect(find.byType(WorkbenchPage), findsNothing);
    expect(bars.hidden, isFalse);
  });

  testWidgets('back closes an open menu first, then the file', (tester) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    // a value chip's menu with its "Show values as" submenu open
    await tester.longPress(
      find
          .descendant(
            of: find.byType(AggregateEditor),
            matching: find.byType(InputChip),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show values as'));
    await tester.pumpAndSettle();
    expect(find.text('Plain value'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Plain value'), findsNothing);
    expect(find.text('Show values as'), findsNothing);
    expect(find.byType(WorkbenchPage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(WorkbenchPage), findsNothing);
  });

  testWidgets('a tap on a value only selects with the editors on top', (
    tester,
  ) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    await tester.tap(
      find.descendant(of: find.byType(CubeView), matching: find.text('2')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.textContaining('Current cell'), findsOneWidget);
    expect(bars.calls, isEmpty);
  });

  testWidgets('a file opened over another starts from its own default cube', (
    tester,
  ) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    expect(find.text('region'), findsWidgets);

    _opener
      ..name = 'cities.csv'
      ..text = 'city,amount\nA,1\nB,2\nC,3\n';
    await _doAndWait(tester, () async {
      unawaited(GetIt.I<AppState>().openFile());
    });
    await _tapAndWait(tester, find.widgetWithText(FilledButton, 'Continue'));
    expect(find.text('cities.csv'), findsOneWidget);
    Finder value(String text) =>
        find.descendant(of: find.byType(CubeView), matching: find.text(text));
    // rows on city, not the previous file's region pruned to nothing
    expect(value('A'), findsOneWidget);
    expect(value('C'), findsOneWidget);
  });

  testWidgets('a phone shares from the bar and saves from the menu', (
    tester,
  ) async {
    _size(tester, 400, 800);
    _register(canShare: true);
    await _toCube(tester);

    await tester.tap(find.byTooltip('Share…'));
    await tester.pumpAndSettle();
    expect(find.text('Share'), findsOneWidget); // the dialog's title
    expect(find.text('Pivot table'), findsOneWidget);
    await tester.tap(find.text('Excel workbook').first);
    await tester.pumpAndSettle();
    expect(exports.shared, hasLength(1));
    final shared = exports.shared.single;
    expect(shared.fileName, 'sales pivot.xlsx');
    expect(shared.mimeType, ExportFormat.xlsx.mimeType);
    expect(ascii.decode(shared.bytes.sublist(0, 2)), 'PK');

    exports.saveTo = Uri.file('/tmp/sales facts.csv');
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save as…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Facts as a table'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CSV file'));
    await tester.pumpAndSettle();
    expect(exports.saved.single.fileName, 'sales facts.csv');
    final lines = utf8.decode(exports.saved.single.bytes).trim().split('\n');
    expect(lines, hasLength(4)); // header + three facts
    expect(find.text('Saved /tmp/sales facts.csv'), findsOneWidget);
  });

  testWidgets('a Mac has Save as… and Share side by side', (tester) async {
    _size(tester, 1400, 900);
    _register(canShare: true, sharesFirst: false);
    await _toCube(tester);
    expect(find.byTooltip('Save as…'), findsOneWidget);
    expect(find.byTooltip('Share…'), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Save as…'), findsNothing); // not in the menu as well
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Share…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excel workbook'));
    await tester.pumpAndSettle();
    expect(exports.shared.single.fileName, 'sales pivot.xlsx');
    expect(exports.saved, isEmpty);

    await tester.tap(find.byTooltip('Save as…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excel workbook'));
    await tester.pumpAndSettle();
    expect(exports.saved.single.fileName, 'sales pivot.xlsx');
    expect(exports.shared, hasLength(1));
  });

  test('sharing is offered where it reaches another app', () {
    const target = PlatformExportTarget();
    final expected = {
      TargetPlatform.android: (canShare: true, first: true),
      TargetPlatform.iOS: (canShare: true, first: true),
      TargetPlatform.macOS: (canShare: true, first: false),
      TargetPlatform.windows: (canShare: false, first: false),
      TargetPlatform.linux: (canShare: false, first: false),
    };
    try {
      for (final MapEntry(key: platform, :value) in expected.entries) {
        debugDefaultTargetPlatformOverride = platform;
        expect(target.canShare, value.canShare, reason: '$platform');
        expect(target.sharesFirst, value.first, reason: '$platform');
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a desktop saves from the bar; failures are told', (
    tester,
  ) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    expect(find.byTooltip('Share…'), findsNothing);

    await tester.tap(find.byTooltip('Save as…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PDF document'));
    await tester.runAsync(() async {
      // the PDF export loads its fonts for real
      for (var i = 0; i < 200 && exports.saved.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    final saved = exports.saved.single;
    expect(saved.fileName, 'sales pivot.pdf');
    expect(ascii.decode(saved.bytes.sublist(0, 5)), '%PDF-');
    expect(find.byType(SnackBar), findsNothing); // cancelled: saveTo null

    exports.error = Exception('disk full');
    await tester.tap(find.byTooltip('Save as…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Web page'));
    await tester.pumpAndSettle();
    expect(find.text('Export failed: Exception: disk full'), findsOneWidget);
  });

  testWidgets('the pivot is remembered per structure and restored', (
    tester,
  ) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    final state = GetIt.I<AppState>();
    final key = state.source.value!.structureKey;
    expect(layouts.entries, isEmpty); // the default pivot is not stored

    const region = ColumnDimension('region');
    const product = ColumnDimension('product');
    final sum = Aggregate.sum(ColumnMeasure('amount'));
    final eu = DimensionPath([const DimensionValue(region, 'EU')]);
    var ctrl = state.cube.controller.value!;
    final defaults = ctrl.cube.spec;
    ctrl.updateSpec(
      defaults.copyWith(
        rows: CubeAxis.of([region, product]),
        aggregates: [Aggregate.count, sum],
      ),
    );
    ctrl.toggleRow(eu);
    state.cube.setShown([sum]);
    await tester.pumpAndSettle();
    var stored = layouts.entries[key]!;
    expect(stored.config.spec.rows.dimensions.map((d) => d.dimension), [
      region,
      product,
    ]);
    expect(stored.config.rowExpansion.isExpanded(eu), isTrue);
    expect(stored.shown, [1]);

    // back at the default: forgotten
    state.cube.setShown(null);
    ctrl.cube = Cube(facts: ctrl.cube.facts, spec: defaults);
    expect(layouts.entries, isEmpty);
    // a selection is no change of the pivot
    ctrl.updateSpec(defaults.copyWith(aggregates: [Aggregate.count, sum]));
    ctrl.toggleRow(eu);
    stored = layouts.entries[key]!;
    ctrl.selection = null;
    expect(layouts.entries[key], same(stored));
    ctrl.updateSpec(
      ctrl.cube.spec.copyWith(rows: CubeAxis.of([region, product])),
    );
    state.cube.setShown([sum]);
    await tester.pumpAndSettle();

    state.closeFile();
    await tester.pumpAndSettle();
    await _tapAndWait(tester, find.widgetWithText(FilledButton, 'Open file…'));
    // a known structure: no schema page, last time's pivot, a banner
    expect(find.byType(WorkbenchPage), findsOneWidget);
    ctrl = state.cube.controller.value!;
    expect(ctrl.cube.spec.rows.dimensions.map((d) => d.dimension), [
      region,
      product,
    ]);
    expect(ctrl.cube.rowExpansion.isExpanded(eu), isTrue);
    expect(state.cube.shown.value, [sum]);
    expect(
      find.descendant(of: find.byType(CubeView), matching: find.text('p1')),
      findsOneWidget, // EU is expanded
    );
    expect(
      find.textContaining('Pivot restored as you left it'),
      findsOneWidget,
    );
    expect(find.text('Reset to inferred'), findsNothing); // no schema stored

    await tester.tap(find.text('Default pivot'));
    await tester.pumpAndSettle();
    expect(_spec(state.cube.controller.value!.cube.spec), _spec(defaults));
    expect(state.cube.shown.value, isNull);
    expect(layouts.entries, isEmpty);
    expect(find.textContaining('Pivot restored'), findsNothing);
  });

  test('the layout store round-trips and survives damage', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final store = PreferencesLayoutStore(prefs);
    const key = '["a"]';
    expect(await store.read(key), isNull);
    const a = ColumnDimension('a');
    final layout = StoredLayout(
      CubeConfig(
        spec: CubeSpec(
          rows: CubeAxis.of([a]),
          aggregates: [Aggregate.count, Aggregate.sum(ColumnMeasure('b'))],
        ),
        rowExpansion: ExpansionState.initial().toggle(
          DimensionPath([const DimensionValue(a, 'x')]),
        ),
      ),
      shown: [1],
      savedAt: DateTime(2026, 10, 9),
    );
    await store.write(key, layout);
    final back = (await store.read(key))!;
    expect(_spec(back.config.spec), _spec(layout.config.spec));
    expect(
      back.config.rowExpansion.isExpanded(
        DimensionPath([const DimensionValue(a, 'x')]),
      ),
      isTrue,
    );
    expect(back.shownAggregates, [Aggregate.sum(ColumnMeasure('b'))]);
    expect(back.savedAt, DateTime(2026, 10, 9));
    await prefs.setString('layout:$key', '{not json');
    expect(await store.read(key), isNull);
    await store.delete(key);
    expect(await prefs.getString('layout:$key'), isNull);
  });

  testWidgets('the grid follows the grid style, light and dark', (
    tester,
  ) async {
    _size(tester, 400, 800);
    _register();
    await _toCube(tester);
    final settings = GetIt.I<AppSettings>();
    ResolvedCubeTheme theme() => tester
        .widget<CubeView>(find.byType(CubeView))
        .theme
        .resolve(tester.element(find.byType(CubeView)));
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await settings.setThemeMode(mode);
      for (final style in GetIt.I<StyleGallery>().styles) {
        await settings.setGridStyle(style.id);
        for (final coloring in DepthColoring.values) {
          await settings.setDepthColoring(coloring);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${style.id} $coloring $mode',
          );
        }
      }
    }
    // dark: high contrast draws white lines, compact stays compact
    await settings.setGridStyle('highContrast');
    await tester.pumpAndSettle();
    expect(theme().borderColor, Colors.white);
    await settings.setGridStyle('compact');
    await tester.pumpAndSettle();
    expect(theme().rowHeight, 20);

    // the export follows the style
    await tester.tap(find.byTooltip('Save as…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Web page'));
    await tester.pumpAndSettle();
    // compact's 11 px, in points
    expect(utf8.decode(exports.saved.single.bytes), contains('font-size: 9pt'));
  });

  testWidgets('an import failing down the file shows the failure view', (
    tester,
  ) async {
    _size(tester, 400, 800);
    _register();
    await _toCube(tester);
    final state = GetIt.I<AppState>();
    // as the isolate reports it for a file broken beyond the first rows
    state.cube.errorRows.value = 1500;
    state.cube.error.value = const FormatException(
      'FormatException: sales.csv, line 1502: unclosed quote',
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not open sales.csv'), findsOneWidget);
    expect(
      find.textContaining('The CSV file has an error in it'),
      findsOneWidget,
    );
    expect(find.text('The error came after 1,500 rows.'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Schema…'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkbenchPage), findsNothing);
    expect(state.document.value, isNull);
  });

  testWidgets('a snapshot is saved under the file\'s own name', (tester) async {
    _size(tester, 1400, 900);
    _register();
    await _toCube(tester);
    await tester.tap(find.byTooltip('Save as…'));
    await tester.pumpAndSettle();
    expect(find.text('To reopen in Tessera Studio'), findsOneWidget);
    await tester.tap(find.text('Tessera snapshot'));
    await tester.pumpAndSettle();
    final saved = exports.saved.single;
    expect(saved.fileName, 'sales.tsnp');
    expect(saved.mimeType, 'application/vnd.tessera.snapshot');
    expect(ascii.decode(saved.bytes.sublist(0, 4)), 'TSNP');
  });

  test('the layout resolves by window size only when automatic', () {
    const auto = CubePageLayout.auto;
    expect(auto.resolve(const Size(839, 900)), CubePageLayout.cubeOnly);
    expect(auto.resolve(const Size(840, 480)), CubePageLayout.editors);
    // a phone in landscape: wide enough, too low
    expect(auto.resolve(const Size(914, 411)), CubePageLayout.cubeOnly);
    expect(auto.resolve(const Size(1280, 479)), CubePageLayout.cubeOnly);
    expect(
      CubePageLayout.editors.resolve(const Size(300, 300)),
      CubePageLayout.editors,
    );
    expect(
      CubePageLayout.cubeOnly.resolve(const Size(2000, 1200)),
      CubePageLayout.cubeOnly,
    );
  });

  test('sameExceptLabels ignores labels only', () {
    const a = ColumnSpec(name: 'x', type: ColumnType.text);
    expect(
      CubeState.sameExceptLabels(Schema([a]), Schema([a.copyWith(label: 'X')])),
      isTrue,
    );
    expect(
      CubeState.sameExceptLabels(
        Schema([a]),
        Schema([a.copyWith(type: ColumnType.integer)]),
      ),
      isFalse,
    );
    expect(
      CubeState.sameExceptLabels(
        Schema([a]),
        Schema([a.copyWith(include: false)]),
      ),
      isFalse,
    );
  });
}
