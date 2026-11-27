import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_queue_system/pages/widgets/patient_queue_ticket.dart';

void main() {
  const render = bool.fromEnvironment('RENDER_SQS');
  setUpAll(() async {
    if (render) {
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      final font = File('.tmp/Roboto-Regular.ttf');
      if (await font.exists()) {
        await (FontLoader('Roboto')..addFont(
              Future.value(ByteData.sublistView(await font.readAsBytes())),
            ))
            .load();
      }
    }
  });
  for (final width in [320.0, 800.0]) {
    testWidgets('Ticket actions and queue states at $width', (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var scanned = false;
      var details = false;
      final boundary = GlobalKey();
      Future<void> show(Map<String, dynamic>? queue) => tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          ),
          home: Scaffold(
            backgroundColor: const Color(0xFFF3F8F5),
            body: RepaintBoundary(
              key: boundary,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: PatientQueueTicket(
                  queue: queue,
                  dateLabel: '28 Nov 2026',
                  onScan: () => scanned = true,
                  onDetails: () => details = true,
                ),
              ),
            ),
          ),
        ),
      );
      await show(null);
      await tester.tap(find.text('Scan clinic QR'));
      expect(scanned, isTrue);
      expect(find.text('No active queue'), findsOneWidget);
      final queue = <String, dynamic>{
        'queue_number': 'A024',
        'queue_status': 'waiting',
        'people_ahead': 5,
        'estimated_waiting_time': 18,
        'department_name': 'General Consultation',
        'room_name': 'Room 2',
      };
      await show(queue);
      expect(find.text('A024'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      await tester.ensureVisible(find.text('View queue details'));
      await tester.tap(find.text('View queue details'));
      expect(details, isTrue);
      expect(tester.takeException(), isNull);
      if (render) {
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await Directory('.tmp/screenshots').create(recursive: true);
          await File(
            '.tmp/screenshots/queue-ticket-$width.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await show({...queue, 'queue_status': 'called'});
      expect(find.textContaining('It is your turn'), findsOneWidget);
      expect(find.text('18'), findsNothing);
      await show({
        ...queue,
        'queue_status': 'in_consultation',
        'room_name': null,
        'people_ahead': null,
      });
      expect(find.text('Your consultation is in progress.'), findsOneWidget);
      expect(find.text('not assigned'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
