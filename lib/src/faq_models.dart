import 'package:flutter/foundation.dart';

/// Single bilingual FAQ entry decoupled from UI widgets.
@immutable
class FaqItem {
  const FaqItem({
    required this.id,
    required this.categoryId,
    required this.categoryEn,
    required this.categoryBn,
    required this.questionEn,
    required this.questionBn,
    required this.answerEn,
    required this.answerBn,
    this.keywords = const <String>[],
  });

  final String id;
  final String categoryId;
  final String categoryEn;
  final String categoryBn;
  final String questionEn;
  final String questionBn;
  final String answerEn;
  final String answerBn;
  final List<String> keywords;

  String category({required bool isBangla}) =>
      isBangla ? categoryBn : categoryEn;

  String question({required bool isBangla}) =>
      isBangla ? questionBn : questionEn;

  String answer({required bool isBangla}) => isBangla ? answerBn : answerEn;
}

/// Ready-to-use universal FAQs applicable across offline-first Flutter apps.
class FaqPresets {
  const FaqPresets._();

  static List<FaqItem> universalItems() => const <FaqItem>[
        FaqItem(
          id: 'offline_work',
          categoryId: 'general',
          categoryEn: 'General',
          categoryBn: 'সাধারণ',
          questionEn: 'Does this app work without an internet connection?',
          questionBn: 'ইন্টারনেট ছাড়া কি এই অ্যাপটি কাজ করবে?',
          answerEn:
              'Yes. Core data is saved locally on your device so you can keep working offline anytime.',
          answerBn:
              'হ্যাঁ। আপনার মূল তথ্য ফোনের ভেতরেই সংরক্ষিত থাকে, তাই ইন্টারনেট ছাড়াও নির্বিঘ্নে ব্যবহার করতে পারবেন।',
          keywords: <String>['offline', 'internet', 'অফলাইন', 'ইন্টারনেট'],
        ),
        FaqItem(
          id: 'backup_restore',
          categoryId: 'backup',
          categoryEn: 'Backup',
          categoryBn: 'ব্যাকআপ',
          questionEn: 'How do I back up or move my data to a new phone?',
          questionBn: 'নতুন ফোনে ডেটা ব্যাকআপ বা ট্রান্সফার করব কীভাবে?',
          answerEn:
              'Open Settings -> Backup & Restore to export an encrypted backup file, then import that file on your new phone.',
          answerBn:
              'সেটিংস -> ব্যাকআপ ও রিস্টোর অপশনে গিয়ে এনক্রিপ্টেড ফাইল এক্সপোর্ট করুন এবং নতুন ফোনে সেই ফাইলটি ইমপোর্ট করুন।',
          keywords: <String>['backup', 'restore', 'export', 'ব্যাকআপ'],
        ),
        FaqItem(
          id: 'language_change',
          categoryId: 'general',
          categoryEn: 'General',
          categoryBn: 'সাধারণ',
          questionEn: 'Can I switch between English and Bangla anytime?',
          questionBn: 'আমি কি যেকোনো সময় বাংলা ও ইংরেজি ভাষা বদলাতে পারব?',
          answerEn:
              'Yes. Toggle the language switch in the top bar or Settings to switch instantly without losing any data.',
          answerBn:
              'হ্যাঁ। উপরের বার বা সেটিংস থেকে এক ট্যাপেই বাংলা ও ইংরেজি ভাষা পরিবর্তন করতে পারবেন, কোনো তথ্য মুছবে না।',
          keywords: <String>['language', 'bangla', 'english', 'ভাষা', 'বাংলা'],
        ),
        FaqItem(
          id: 'privacy_delete',
          categoryId: 'privacy',
          categoryEn: 'Privacy',
          categoryBn: 'গোপনীয়তা',
          questionEn: 'How can I permanently clear all my local app data?',
          questionBn: 'অ্যাপের সব তথ্য স্থায়ীভাবে মুছে ফেলব কীভাবে?',
          answerEn:
              'Go to Settings -> Legal & Privacy -> Delete All My Data and confirm the 2-step prompt.',
          answerBn:
              'সেটিংস -> গোপনীয়তা ও শর্তাবলী অংশে গিয়ে "সব তথ্য মুছে ফেলুন" বোতামে দুই ধাপে নিশ্চিত করুন।',
          keywords: <String>['delete', 'privacy', 'reset', 'ডিলিট', 'মুছুন'],
        ),
      ];
}

/// Support channel metadata and optional URI launcher hook.
@immutable
class SupportContactConfig {
  const SupportContactConfig({
    required this.appName,
    this.appVersion = '1.0.0',
    this.supportEmail,
    this.whatsAppNumber,
    this.onLaunchUri,
  });

  final String appName;
  final String appVersion;
  final String? supportEmail;
  final String? whatsAppNumber;
  final Future<bool> Function(Uri uri)? onLaunchUri;
}

/// Pure-Dart builder for `mailto:` and `https://wa.me/` support links.
class SupportUriBuilder {
  const SupportUriBuilder._();

  static const int _banglaZero = 0x09E6;
  static const int _banglaNine = 0x09EF;
  static const int _asciiZero = 0x30;

  static String _digitsOnly(String raw) {
    final buf = StringBuffer();
    for (final rune in raw.runes) {
      if (rune >= _banglaZero && rune <= _banglaNine) {
        buf.writeCharCode(_asciiZero + (rune - _banglaZero));
      } else if (rune >= 0x30 && rune <= 0x39) {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString();
  }

  static Uri buildMailtoUri(
    SupportContactConfig config, {
    bool isBangla = false,
  }) {
    final subject = '${config.appName} (${config.appVersion}) - '
        '${isBangla ? 'সহায়তা অনুরোধ' : 'Support Request'}';
    final body = isBangla
        ? 'অ্যাপ: ${config.appName} (${config.appVersion})\nসমস্যার বিবরণ:\n'
        : 'App: ${config.appName} (${config.appVersion})\nIssue details:\n';
    final query = 'subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}';
    return Uri.parse('mailto:${config.supportEmail ?? ''}?$query');
  }

  static Uri buildWhatsAppUri(
    SupportContactConfig config, {
    bool isBangla = false,
  }) {
    final phone = _digitsOnly(config.whatsAppNumber ?? '');
    final greeting = isBangla
        ? 'হ্যালো, ${config.appName} (${config.appVersion}) অ্যাপ সম্পর্কে সাহায্য দরকার: '
        : 'Hello, I need help with ${config.appName} (${config.appVersion}): ';
    return Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(greeting)}',
    );
  }
}
