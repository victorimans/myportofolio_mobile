import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/screens/blog_post_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

Future<void> choose(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ListTile, label));
  await tester.pumpAndSettle();
}

void main() {
  for (final home in <Widget>[
    const ProjectFormPage(),
    const ProjectListScreen(),
  ]) {
    testWidgets('project screen ${home.runtimeType} drawer opens blog list', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        Provider<ApiClient>.value(
          value: api,
          child: MaterialApp(home: home),
        ),
      );
      await tester.pumpAndSettle();
      await choose(tester, 'Blog Post');
      expect(find.byType(BlogPostListScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byWidget(home), findsOneWidget);
    });
  }

  testWidgets('Home drawer opens public blog list and Home returns home', (
    tester,
  ) async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      Provider<ApiClient>.value(
        value: api,
        child: MaterialApp(home: MyHomePage()),
      ),
    );
    await choose(tester, 'Blog Post');
    expect(find.byType(BlogPostListScreen), findsOneWidget);
    await choose(tester, 'Home');
    expect(find.text('MyPortfolio'), findsOneWidget);
  });

  testWidgets('Home card opens public list and Blog drawer does not stack it', (
    tester,
  ) async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('[]', 200)),
    );
    addTearDown(api.close);
    await tester.pumpWidget(
      Provider<ApiClient>.value(
        value: api,
        child: MaterialApp(home: MyHomePage()),
      ),
    );
    await tester.ensureVisible(find.text('Blog Post'));
    await tester.tap(find.text('Blog Post'));
    await tester.pumpAndSettle();
    expect(find.byType(BlogPostListScreen), findsOneWidget);
    expect(find.text('Belum ada tulisan.'), findsOneWidget);
    await choose(tester, 'Blog Post');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('MyPortfolio'), findsOneWidget);
  });
}
