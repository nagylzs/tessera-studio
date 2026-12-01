import 'package:flutter_test/flutter_test.dart';
import 'package:tessera_studio/files/web_start.dart';

void main() {
  final page = Uri.parse('https://example.org/tessera-studio/app/');

  String? source(String query) =>
      webStartSource(page.replace(query: query.isEmpty ? null : query));

  test('no parameter is no request', () {
    expect(webStartSource(page), isNull);
    expect(source('open='), isNull);
    expect(source('other=1'), isNull);
  });

  test('a relative file is resolved against the page', () {
    expect(
      source('open=demo/sales.csv'),
      'https://example.org/tessera-studio/app/demo/sales.csv',
    );
    expect(
      source('open=demo/Sales%202025.tsnp'),
      'https://example.org/tessera-studio/app/demo/Sales%202025.tsnp',
    );
    expect(source('open=/files/a.xlsx'), 'https://example.org/files/a.xlsx');
  });

  test('the page without its trailing slash resolves beside it', () {
    expect(
      webStartSource(
        Uri.parse('https://example.org/app/index.html?open=demo/a.csv'),
      ),
      'https://example.org/app/demo/a.csv',
    );
  });

  test('an absolute URL of the same site is taken', () {
    expect(
      source('open=https://example.org/data/a.csv'),
      'https://example.org/data/a.csv',
    );
  });

  test('another site, scheme or port is refused', () {
    expect(source('open=https://elsewhere.example/a.csv'), isNull);
    expect(source('open=//elsewhere.example/a.csv'), isNull);
    expect(source('open=http://example.org/a.csv'), isNull);
    expect(source('open=https://example.org:8443/a.csv'), isNull);
    expect(source('open=javascript:alert(1)'), isNull);
    expect(source('open=data:text/csv,a'), isNull);
  });

  test('a page that is not on the web asks for nothing', () {
    expect(webStartSource(Uri.parse('file:///home/u/?open=a.csv')), isNull);
  });
}
