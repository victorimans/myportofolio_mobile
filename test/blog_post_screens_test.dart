import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/blog_post_list_screen.dart';
import 'package:myportofolio_mobile/screens/blog_post_detail_screen.dart';
import 'package:myportofolio_mobile/models/blog_post.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

Widget app(ApiClient api, {Widget? home}) => Provider<ApiClient>.value(
  value: api,
  child: MaterialApp(home: home ?? const BlogPostListScreen()),
);

void main() {
  testWidgets('detail shows image URL and fallback when image cannot load', (
    tester,
  ) async {
    final api = ApiClient();
    addTearDown(api.close);
    await tester.pumpWidget(
      app(
        api,
        home: const BlogPostDetailScreen(
          post: BlogPost(
            title: 'Photo',
            content: 'Text',
            pictureLink: 'https://example.com/broken.png',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/broken.png'), findsOneWidget);
    expect(find.text('Gambar tidak dapat dimuat.'), findsOneWidget);
    expect(find.text('0 star • Belum diberi star'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selected post opens complete read-only detail and returns to list',
    (tester) async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response(
            '[{"id":42,"title":"Alpha","content":"Full <b>plain</b> text",'
            '"category":"career","created_at":"2026-11-27T12:00:00Z",'
            '"star_count":7,"is_starred":true}]',
            200,
          ),
        ),
      );
      addTearDown(api.close);
      await tester.pumpWidget(app(api));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alpha'));
      await tester.pumpAndSettle();
      expect(find.text('Full <b>plain</b> text'), findsOneWidget);
      expect(find.text('career'), findsOneWidget);
      expect(find.text('2026-11-27T12:00:00.000Z'), findsOneWidget);
      expect(find.text('7 star • Sudah diberi star'), findsOneWidget);
      expect(find.text('Tidak ada gambar.'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.byType(BlogPostDetailScreen), findsNothing);
      expect(find.byType(BlogPostListScreen), findsOneWidget);
    },
  );

  testWidgets('pull refresh replaces data and reports a later failure', (
    tester,
  ) async {
    var requests = 0;
    final api = ApiClient(
      client: MockClient((_) async {
        requests++;
        return switch (requests) {
          1 => http.Response('[]', 200),
          2 => http.Response('[{"title":"Updated","content":"Text"}]', 200),
          _ => http.Response('Unavailable', 503),
        };
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(app(api));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Updated'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(
      find.text('Gagal memuat tulisan. Silakan coba lagi.'),
      findsOneWidget,
    );
    expect(find.text('Updated'), findsNothing);
  });

  testWidgets('failed list can retry and display titles and categories', (
    tester,
  ) async {
    var requests = 0;
    final api = ApiClient(
      client: MockClient((_) async {
        requests++;
        return requests == 1
            ? http.Response('Unavailable', 503)
            : http.Response(
                '[{"id":1,"title":"Alpha","content":"Full text","category":"career"}]',
                200,
              );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(app(api));
    await tester.pumpAndSettle();
    expect(
      find.text('Gagal memuat tulisan. Silakan coba lagi.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('career'), findsOneWidget);
  });

  testWidgets('list shows loading then public empty state', (tester) async {
    final response = Completer<http.Response>();
    final api = ApiClient(client: MockClient((_) => response.future));
    addTearDown(api.close);
    await tester.pumpWidget(app(api));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    response.complete(http.Response('[]', 200));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tulisan.'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}
