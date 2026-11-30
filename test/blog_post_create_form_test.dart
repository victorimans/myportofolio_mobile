import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/blog_post_form.dart';
import 'package:myportofolio_mobile/screens/blog_post_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Widget app(ApiClient api, AuthState auth, {bool list = false}) => MultiProvider(
  providers: [
    Provider<ApiClient>.value(value: api),
    ChangeNotifierProvider<AuthState>.value(value: auth),
  ],
  child: MaterialApp(
    home: list ? const BlogPostListScreen() : const BlogPostFormPage(),
  ),
);

Future<void> fill(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Judul'),
    ' Draft ',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Konten'),
    ' Content ',
  );
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Simpan'));
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'valid submit requests login again when token is no longer available',
    (tester) async {
      var posts = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/auth/logout/')) {
            return http.Response('', 204);
          }
          posts++;
          return http.Response('{}', 500);
        }),
      );
      final auth = AuthState(api, initialToken: 'token');
      addTearDown(api.close);
      addTearDown(auth.dispose);
      await tester.pumpWidget(app(api, auth));
      await fill(tester);
      await auth.logout();
      await save(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(posts, 0);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(' Draft '), findsOneWidget);
    },
  );

  for (final field in ['Judul', 'Konten', 'URL Gambar (Opsional)']) {
    testWidgets('invalid $field prevents request', (tester) async {
      final api = ApiClient(
        client: MockClient((_) async => throw StateError('Unexpected request')),
      );
      final auth = AuthState(api, initialToken: 'token');
      addTearDown(api.close);
      addTearDown(auth.dispose);
      await tester.pumpWidget(app(api, auth));
      await fill(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, field),
        field.startsWith('URL') ? 'not a URL' : '   ',
      );
      await save(tester);
      expect(
        find.text(
          field.startsWith('URL')
              ? 'Masukkan URL gambar yang valid.'
              : 'Wajib diisi, tidak boleh hanya spasi atau tag HTML.',
        ),
        findsWidgets,
      );
      expect(find.byType(BlogPostFormPage), findsOneWidget);
    });
  }

  for (final offlineLogout in [false, true]) {
    testWidgets(
      '401 clears token and requests login even when logout fails (offline=$offlineLogout)',
      (tester) async {
        final api = ApiClient(
          client: MockClient((request) async {
            if (request.url.path.endsWith('/auth/logout/')) {
              if (offlineLogout) throw http.ClientException('Offline');
              return http.Response('Failed', 500);
            }
            return http.Response('Expired', 401);
          }),
        );
        final auth = AuthState(api, initialToken: 'expired');
        addTearDown(api.close);
        addTearDown(auth.dispose);
        await tester.pumpWidget(app(api, auth));
        await fill(tester);
        await save(tester);
        expect(auth.token, isNull);
        expect(find.byType(LoginScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text(' Draft '), findsOneWidget);
        expect(find.text(' Content '), findsOneWidget);
      },
    );
  }

  for (final status in [400, 403, 500, 0]) {
    testWidgets('failure $status preserves input and token without success', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((_) async {
          if (status == 0) throw http.ClientException('Offline');
          return http.Response('Rejected', status);
        }),
      );
      final auth = AuthState(api, initialToken: 'token');
      addTearDown(api.close);
      addTearDown(auth.dispose);
      await tester.pumpWidget(app(api, auth));
      await fill(tester);
      await save(tester);
      expect(
        find.text(
          status == 403
              ? 'Anda tidak memiliki izin membuat Blog Post.'
              : 'Gagal menyimpan Blog Post. Silakan coba lagi.',
        ),
        findsOneWidget,
      );
      expect(auth.token, 'token');
      expect(find.text(' Draft '), findsOneWidget);
      expect(find.text(' Content '), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNotNull,
      );
    });
  }

  testWidgets('pending POST disables Save and prevents duplicate requests', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    var requests = 0;
    final api = ApiClient(
      client: MockClient((_) {
        requests++;
        return response.future;
      }),
    );
    final auth = AuthState(api, initialToken: 'token');
    addTearDown(api.close);
    addTearDown(auth.dispose);
    await tester.pumpWidget(app(api, auth));
    await fill(tester);
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    expect(requests, 1);
    await tester.pumpWidget(const SizedBox());
    response.complete(
      http.Response('{"title":"Created","content":"Text"}', 201),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('submit uses latest token and server result refreshes list', (
    tester,
  ) async {
    var created = false;
    final api = ApiClient(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/auth/token/')) {
          return http.Response('{"token":"fresh"}', 200);
        }
        if (request.method == 'GET') {
          return http.Response(
            created
                ? '[{"id":42,"title":"Server title","content":"Content"}]'
                : '[]',
            200,
          );
        }
        expect(request.headers['Authorization'], 'Token fresh');
        expect(jsonDecode(request.body), {
          'title': 'Draft',
          'content': 'Content',
          'category': 'ai',
          'picture_link': null,
        });
        created = true;
        return http.Response(
          '{"id":42,"title":"Server title","content":"Content"}',
          201,
        );
      }),
    );
    final auth = AuthState(api, initialToken: 'old');
    addTearDown(api.close);
    addTearDown(auth.dispose);
    await tester.pumpWidget(app(api, auth, list: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah Blog Post'));
    await tester.pumpAndSettle();
    await fill(tester);
    await auth.login('user', 'password');
    await save(tester);
    expect(find.byType(BlogPostFormPage), findsNothing);
    expect(find.text('Server title'), findsOneWidget);
    expect(
      find.text('Blog Post "Server title" berhasil disimpan.'),
      findsOneWidget,
    );
  });

  testWidgets('invalid title prevents login and POST', (tester) async {
    final api = ApiClient(
      client: MockClient((_) async => throw StateError('No request expected')),
    );
    final auth = AuthState(api);
    addTearDown(api.close);
    addTearDown(auth.dispose);
    await tester.pumpWidget(app(api, auth));
    await fill(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul'),
      'x' * 256,
    );
    await save(tester);
    expect(find.text('Judul maksimal 255 karakter.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets(
    'create entry requests login and cancellation does not open form',
    (tester) async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      final auth = AuthState(api);
      addTearDown(api.close);
      addTearDown(auth.dispose);
      await tester.pumpWidget(app(api, auth, list: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambah Blog Post'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(BlogPostFormPage), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(BlogPostListScreen), findsOneWidget);
      expect(find.byType(BlogPostFormPage), findsNothing);
    },
  );
}
