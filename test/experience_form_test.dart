import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> save(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Simpan'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

Future<void> pickDate(WidgetTester tester, String label, String date) async {
  await tester.ensureVisible(field(label));
  await tester.tap(field(label));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Switch to input'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextFormField),
    ),
    date,
  );
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'ringkasan pengalaman berlangsung menampilkan lokasi kosong dan status',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
      await tester.enterText(field('Posisi/Jabatan'), 'Relawan');
      await tester.enterText(field('Perusahaan/Organisasi'), 'Komunitas B');
      await tester.enterText(field('Lokasi'), '   ');
      await tester.enterText(field('Deskripsi'), 'Mengajar.');
      await pickDate(tester, 'Tanggal mulai', '01/10/2020');
      await tester.ensureVisible(find.text('Masih berlangsung'));
      await tester.tap(find.text('Masih berlangsung'));
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Lokasi: Tidak dicantumkan'), findsOneWidget);
      expect(find.text('Tanggal selesai: Masih berlangsung'), findsOneWidget);
    },
  );

  testWidgets('input tidak valid tidak membuka dialog ringkasan', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    await save(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Posisi/Jabatan tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Tanggal mulai wajib dipilih!'), findsOneWidget);
    await tester.enterText(field('Posisi/Jabatan'), 'Pengembang');
    await tester.enterText(field('Perusahaan/Organisasi'), 'Organisasi A');
    await tester.enterText(field('Deskripsi'), 'x' * 1001);
    await pickDate(tester, 'Tanggal mulai', '02/20/2020');
    await pickDate(tester, 'Tanggal selesai', '01/10/2020');
    await save(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Deskripsi maksimal 1000 karakter!'), findsOneWidget);
    expect(
      find.text('Tanggal selesai tidak boleh sebelum tanggal mulai!'),
      findsOneWidget,
    );
  });
  testWidgets(
    'Simpan menampilkan seluruh isian valid dan Tutup mempertahankan formulir',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
      await tester.enterText(field('Posisi/Jabatan'), '  Pengembang  ');
      await tester.enterText(
        field('Perusahaan/Organisasi'),
        '  Organisasi A  ',
      );
      await tester.enterText(field('Lokasi'), '  Jakarta  ');
      await tester.enterText(
        field('Deskripsi'),
        '  Membangun aplikasi portofolio.  ',
      );
      await pickDate(tester, 'Tanggal mulai', '01/10/2020');
      await pickDate(tester, 'Tanggal selesai', '02/20/2020');
      await save(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      for (final text in [
        'Posisi/Jabatan: Pengembang',
        'Perusahaan/Organisasi: Organisasi A',
        'Lokasi: Jakarta',
        'Tanggal mulai: Friday, January 10, 2020',
        'Tanggal selesai: Thursday, February 20, 2020',
        'Deskripsi: Membangun aplikasi portofolio.',
      ]) {
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(text),
          ),
          findsOneWidget,
        );
      }
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Form Pengalaman'), findsOneWidget);
      expect(find.text('  Pengembang  '), findsOneWidget);
    },
  );
  testWidgets(
    'seluruh isian dan Simpan terjangkau pada layar sempit dengan keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
      for (final label in [
        'Posisi/Jabatan',
        'Perusahaan/Organisasi',
        'Lokasi',
        'Deskripsi',
      ]) {
        await tester.ensureVisible(field(label));
        await tester.enterText(field(label), 'Contoh');
      }
      await save(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Tanggal mulai wajib dipilih!'), findsOneWidget);
    },
  );

  testWidgets('pemilih tanggal menolak tanggal di masa depan', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    final futureYear = DateTime.now().year + 1;
    for (final label in ['Tanggal mulai', 'Tanggal selesai']) {
      await tester.ensureVisible(field(label));
      await tester.tap(field(label));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Switch to input'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byType(TextFormField),
        ),
        '01/01/$futureYear',
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Out of range.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });
  testWidgets(
    'masih berlangsung mengosongkan dan menonaktifkan tanggal selesai',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
      await pickDate(tester, 'Tanggal selesai', '01/10/2020');
      await tester.ensureVisible(find.text('Masih berlangsung'));
      await tester.tap(find.text('Masih berlangsung'));
      await tester.pumpAndSettle();
      expect(find.text('Jan 10, 2020'), findsNothing);
      await tester.ensureVisible(field('Tanggal selesai'));
      await tester.tap(field('Tanggal selesai'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
      await save(tester);
      expect(find.text('Tanggal selesai wajib dipilih!'), findsNothing);
      await tester.ensureVisible(find.text('Masih berlangsung'));
      await tester.tap(find.text('Masih berlangsung'));
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text('Tanggal selesai wajib dipilih!'), findsOneWidget);
    },
  );
  testWidgets('tanggal wajib dan tanggal selesai tidak boleh sebelum mulai', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    await save(tester);
    expect(find.text('Tanggal mulai wajib dipilih!'), findsOneWidget);
    expect(find.text('Tanggal selesai wajib dipilih!'), findsOneWidget);
    await pickDate(tester, 'Tanggal mulai', '01/10/2020');
    await pickDate(tester, 'Tanggal selesai', '01/09/2020');
    await save(tester);
    expect(
      find.text('Tanggal selesai tidak boleh sebelum tanggal mulai!'),
      findsOneWidget,
    );
    await pickDate(tester, 'Tanggal selesai', '01/10/2020');
    await save(tester);
    expect(find.textContaining('wajib dipilih'), findsNothing);
    expect(
      find.text('Tanggal selesai tidak boleh sebelum tanggal mulai!'),
      findsNothing,
    );
  });
  testWidgets('batas panjang berlaku setelah trim dan lokasi boleh kosong', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    final limits = {
      'Posisi/Jabatan': 100,
      'Perusahaan/Organisasi': 150,
      'Lokasi': 100,
      'Deskripsi': 1000,
    };
    for (final entry in limits.entries) {
      await tester.enterText(field(entry.key), 'x' * (entry.value + 1));
    }
    await save(tester);
    for (final entry in limits.entries) {
      expect(
        find.text('${entry.key} maksimal ${entry.value} karakter!'),
        findsOneWidget,
      );
      await tester.enterText(field(entry.key), '  ${'x' * entry.value}  ');
    }
    await save(tester);
    expect(find.textContaining('maksimal'), findsNothing);
    await tester.enterText(field('Lokasi'), '   ');
    await save(tester);
    expect(find.text('Lokasi tidak boleh kosong!'), findsNothing);
  });
  testWidgets('isian wajib yang hanya berisi spasi ditolak', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceFormPage()));
    for (final label in [
      'Posisi/Jabatan',
      'Perusahaan/Organisasi',
      'Deskripsi',
    ]) {
      await tester.enterText(field(label), '   ');
    }
    await save(tester);
    expect(find.text('Posisi/Jabatan tidak boleh kosong!'), findsOneWidget);
    expect(
      find.text('Perusahaan/Organisasi tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(find.text('Deskripsi tidak boleh kosong!'), findsOneWidget);
  });
}
