import 'package:flutter/foundation.dart';

/// Localized strings for [smart_help_faq_kit] (`en` + `bn`).
@immutable
class HelpFaqStrings {
  const HelpFaqStrings({
    required this.screenTitle,
    required this.settingsSubtitle,
    required this.searchHint,
    required this.allCategoriesLabel,
    required this.noMatchesText,
    required this.wasHelpfulPrompt,
    required this.yesHelpfulLabel,
    required this.noHelpfulLabel,
    required this.thanksFeedbackLabel,
    required this.supportCardTitle,
    required this.supportCardSubtitle,
    required this.emailSupportLabel,
    required this.whatsAppSupportLabel,
    required this.copyEmailLabel,
    required this.copiedEmailSnack,
    required this.dismissTipTooltip,
  });

  const HelpFaqStrings.en()
      : screenTitle = 'Help & FAQ',
        settingsSubtitle = 'Offline answers, quick tips & support contact',
        searchHint = 'Search questions...',
        allCategoriesLabel = 'All',
        noMatchesText = 'No matching questions found.',
        wasHelpfulPrompt = 'Was this helpful?',
        yesHelpfulLabel = 'Yes',
        noHelpfulLabel = 'No',
        thanksFeedbackLabel = 'Thanks for your feedback!',
        supportCardTitle = 'Still need help?',
        supportCardSubtitle =
            'Reach out directly and include what you were trying to do.',
        emailSupportLabel = 'Email Support',
        whatsAppSupportLabel = 'WhatsApp',
        copyEmailLabel = 'Copy Email',
        copiedEmailSnack = 'Support email copied to clipboard',
        dismissTipTooltip = 'Dismiss tip';

  const HelpFaqStrings.bn()
      : screenTitle = 'সহায়তা ও প্রশ্নোত্তর',
        settingsSubtitle = 'অফলাইন সমাধান, কুইক টিপস ও সরাসরি যোগাযোগ',
        searchHint = 'প্রশ্ন খুঁজুন...',
        allCategoriesLabel = 'সব',
        noMatchesText = 'মিল রয়েছে এমন কোনো প্রশ্ন পাওয়া যায়নি।',
        wasHelpfulPrompt = 'উত্তরটি কি কাজে লেগেছে?',
        yesHelpfulLabel = 'হ্যাঁ',
        noHelpfulLabel = 'না',
        thanksFeedbackLabel = 'মতামতের জন্য ধন্যবাদ!',
        supportCardTitle = 'এখনো সাহায্য প্রয়োজন?',
        supportCardSubtitle = 'আপনার সমস্যার কথা লিখে সরাসরি যোগাযোগ করুন।',
        emailSupportLabel = 'ইমেইল পাঠান',
        whatsAppSupportLabel = 'হোয়াটসঅ্যাপ',
        copyEmailLabel = 'ইমেইল কপি করুন',
        copiedEmailSnack = 'সাপোর্ট ইমেইল কপি করা হয়েছে',
        dismissTipTooltip = 'টিপস বন্ধ করুন';

  factory HelpFaqStrings.of({required bool isBangla}) =>
      isBangla ? const HelpFaqStrings.bn() : const HelpFaqStrings.en();

  final String screenTitle;
  final String settingsSubtitle;
  final String searchHint;
  final String allCategoriesLabel;
  final String noMatchesText;
  final String wasHelpfulPrompt;
  final String yesHelpfulLabel;
  final String noHelpfulLabel;
  final String thanksFeedbackLabel;
  final String supportCardTitle;
  final String supportCardSubtitle;
  final String emailSupportLabel;
  final String whatsAppSupportLabel;
  final String copyEmailLabel;
  final String copiedEmailSnack;
  final String dismissTipTooltip;
}
