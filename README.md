# `smart_help_faq_kit`

Zero-plugin searchable offline FAQ center, dismissible contextual quick-tip banners, and 1-tap WhatsApp/email support card for Flutter (`EN` + `বাংলা`):

- **`FaqItem` & `FaqPresets.universalItems()`**: Ready-made EN/বাংলা FAQs for offline usage, encrypted backups, language switching, and privacy/data deletion, plus custom app FAQs.
- **`HelpFaqController`**: Category + Bangla-safe search filtering, persistent helpfulness votes, and `SharedPreferences`-backed quick-tip dismissal state.
- **`HelpCenterScreen`, `QuickTipBanner`, `SupportContactCard` & `HelpSettingsTile`**: Material 3 theme-driven UI (`Theme.of(context).colorScheme`) with clipboard fallback when no external launcher is wired.
