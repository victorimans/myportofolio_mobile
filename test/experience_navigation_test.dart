import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Widget testApp({bool loggedIn = true}) {
  return MultiProvider(
    providers: [
      Provider<ApiClient>(
        create: (_) => ApiClient(),
        dispose: (_, client) => client.close(),
      ),
      ChangeNotifierProvider<AuthState>(
        create: (context) => AuthState(
          context.read<ApiClient>(),
          initialToken: loggedIn ? 'test-token' : null,
        ),
      ),
    ],
    child: MaterialApp(home: MyHomePage()),
  );
}

Future<void> openDrawer(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String label) async {
  await openDrawer(tester);
  await tester.tap(find.widgetWithText(ListTile, label));
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'memilih Pengalaman aktif mempertahankan isian tanpa menumpuk halaman',
    (tester) async {
      await tester.pumpWidget(testApp());
      await choose(tester, 'Pengalaman');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Posisi/Jabatan'),
        'Pengembang',
      );
      await choose(tester, 'Pengalaman');
      expect(find.text('Pengembang'), findsOneWidget);
      await back(tester);
      expect(find.text('MyPortfolio'), findsOneWidget);
    },
  );

  testWidgets('Add Project meminta login saat belum terautentikasi', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(loggedIn: false));
    await openDrawer(tester);
    expect(find.widgetWithText(ListTile, 'Login'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Add Project'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets(
    'drawer menghubungkan kedua formulir dan back kembali ke formulir sebelumnya',
    (tester) async {
      await tester.pumpWidget(testApp());
      await choose(tester, 'Add Project');
      expect(find.text('Add Project Form'), findsOneWidget);
      await choose(tester, 'Add Project');
      await choose(tester, 'Pengalaman');
      expect(find.text('Form Pengalaman'), findsOneWidget);
      await back(tester);
      expect(find.text('Add Project Form'), findsOneWidget);
      await back(tester);
      expect(find.text('MyPortfolio'), findsOneWidget);

      await choose(tester, 'Pengalaman');
      await choose(tester, 'Add Project');
      expect(find.text('Add Project Form'), findsOneWidget);
      await back(tester);
      expect(find.text('Form Pengalaman'), findsOneWidget);
      await choose(tester, 'Home');
      expect(find.text('MyPortfolio'), findsOneWidget);
    },
  );

  testWidgets('kartu Tambah Proyek tetap membuka formulir proyek', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.tap(find.text('Tambah Proyek'));
    await tester.pumpAndSettle();
    expect(find.text('Add Project Form'), findsOneWidget);
    await choose(tester, 'Home');
    expect(find.text('MyPortfolio'), findsOneWidget);
  });
  testWidgets(
    'drawer Home tetap di Home dan Pengalaman dapat dibuka dari drawer',
    (tester) async {
      await tester.pumpWidget(testApp());
      await choose(tester, 'Home');
      expect(find.text('MyPortfolio'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Home'), findsNothing);
      await choose(tester, 'Pengalaman');
      expect(find.text('Form Pengalaman'), findsOneWidget);
      await choose(tester, 'Home');
      expect(find.text('MyPortfolio'), findsOneWidget);
    },
  );
  testWidgets('kartu Pengalaman membuka formulir dan back kembali ke Home', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    expect(find.text('Tambah Proyek'), findsOneWidget);
    expect(find.text('Lihat Proyek'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    await tester.ensureVisible(find.text('Pengalaman'));
    await tester.tap(find.text('Pengalaman'));
    await tester.pumpAndSettle();
    expect(find.text('Form Pengalaman'), findsOneWidget);
    await back(tester);
    expect(find.text('MyPortfolio'), findsOneWidget);
  });
}
