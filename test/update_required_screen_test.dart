import 'package:beepgo_driver/gui/screens/update_required_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final isArabic in [true, false]) {
    testWidgets('update screen fits a small phone (${isArabic ? 'Arabic' : 'English'})', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: UpdateRequiredScreen(downloadUrl: 'https://beepgo.test/app', isArabic: isArabic),
      ));
      expect(find.text(isArabic ? 'تحديث الآن' : 'Update now'), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(ElevatedButton))), isArabic ? TextDirection.rtl : TextDirection.ltr);
      // no app can open the link here: the screen says so and stays
      await tester.runAsync(() async {
        await tester.tap(find.byType(ElevatedButton));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      expect(find.textContaining(isArabic ? 'تعذر فتح' : "Couldn't open"), findsOneWidget);
    });
  }
}
