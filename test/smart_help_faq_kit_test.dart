import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_help_faq_kit/smart_help_faq_kit.dart';

void main() {
  group('SupportUriBuilder & HelpFaqController', () {
    test('builds mailto and WhatsApp URIs normalizing Bangla digits', () {
      const config = SupportContactConfig(
        appName: 'Khoroch Diary',
        appVersion: '2.1.0',
        supportEmail: 'help@example.com',
        whatsAppNumber: '+91 ৯৮৭৬৫ ৪৩২১০',
      );
      final mailUri = SupportUriBuilder.buildMailtoUri(config, isBangla: true);
      expect(mailUri.scheme, 'mailto');
      expect(mailUri.path, 'help@example.com');

      final waUri = SupportUriBuilder.buildWhatsAppUri(config, isBangla: true);
      expect(waUri.toString(), startsWith('https://wa.me/919876543210?text='));
    });

    test('filters FAQs, records helpful vote, and persists dismissed tips',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final controller = HelpFaqController();
      await controller.init();

      expect(controller.shouldShowTip('backup_tip'), isTrue);
      await controller.dismissTip('backup_tip');
      expect(controller.shouldShowTip('backup_tip'), isFalse);

      controller.setQuery('ব্যাকআপ');
      final results = controller.filteredItems();
      expect(results.length, 1);
      expect(results.first.id, 'backup_restore');

      await controller.markHelpful('backup_restore', helpful: true);
      expect(controller.helpfulVoteOf('backup_restore'), isTrue);
    });
  });

  group('QuickTipBanner & HelpCenterScreen widgets', () {
    testWidgets('dismisses QuickTipBanner and opens Bangla HelpCenterScreen',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final controller = HelpFaqController();
      await controller.init();
      Uri? launchedUri;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                QuickTipBanner(
                  controller: controller,
                  tipId: 'home_tip',
                  isBangla: true,
                  message: 'উপরের বোতাম চাপলে নতুন হিসাব যোগ হবে।',
                ),
                HelpSettingsTile(
                  controller: controller,
                  isBangla: true,
                  supportConfig: SupportContactConfig(
                    appName: 'TestApp',
                    supportEmail: 'support@example.com',
                    whatsAppNumber: '+919876543210',
                    onLaunchUri: (uri) async {
                      launchedUri = uri;
                      return true;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.text('উপরের বোতাম চাপলে নতুন হিসাব যোগ হবে।'),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text('উপরের বোতাম চাপলে নতুন হিসাব যোগ হবে।'),
        findsNothing,
      );

      // Navigate to HelpCenterScreen via HelpSettingsTile
      await tester.tap(find.byType(HelpSettingsTile));
      await tester.pumpAndSettle();

      expect(find.text('সহায়তা ও প্রশ্নোত্তর'), findsOneWidget);
      await tester.tap(
        find.text('ইন্টারনেট ছাড়া কি এই অ্যাপটি কাজ করবে?'),
      );
      await tester.pumpAndSettle();
      expect(find.text('উত্তরটি কি কাজে লেগেছে?'), findsOneWidget);

      await tester.tap(find.text('হ্যাঁ'));
      await tester.pumpAndSettle();
      expect(find.text('মতামতের জন্য ধন্যবাদ!'), findsOneWidget);

      await tester.ensureVisible(find.text('হোয়াটসঅ্যাপ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('হোয়াটসঅ্যাপ'));
      await tester.pumpAndSettle();
      expect(launchedUri?.host, 'wa.me');
    });
  });
}
