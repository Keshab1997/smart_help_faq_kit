import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'faq_models.dart';
import 'help_faq_controller.dart';
import 'help_faq_strings.dart';

/// Dismissible first-time inline coach tip banner backed by [HelpFaqController].
class QuickTipBanner extends StatelessWidget {
  const QuickTipBanner({
    super.key,
    required this.controller,
    required this.tipId,
    required this.message,
    this.title,
    this.icon = Icons.lightbulb_outline_rounded,
    this.isBangla = false,
    this.strings,
  });

  final HelpFaqController controller;
  final String tipId;
  final String message;
  final String? title;
  final IconData icon;
  final bool isBangla;
  final HelpFaqStrings? strings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = strings ?? HelpFaqStrings.of(isBangla: isBangla);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.shouldShowTip(tipId)) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  icon,
                  size: 20,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (title != null) ...<Widget>[
                      Text(
                        title!,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: s.dismissTipTooltip,
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.dismissTip(tipId),
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bottom support card for Email / WhatsApp / 1-tap Copy Email.
class SupportContactCard extends StatelessWidget {
  const SupportContactCard({
    super.key,
    required this.config,
    this.isBangla = false,
    this.strings,
  });

  final SupportContactConfig config;
  final bool isBangla;
  final HelpFaqStrings? strings;

  Future<void> _handleEmail(BuildContext context, HelpFaqStrings s) async {
    final uri = SupportUriBuilder.buildMailtoUri(config, isBangla: isBangla);
    if (config.onLaunchUri != null) {
      final launched = await config.onLaunchUri!(uri);
      if (launched) return;
    }
    final email = config.supportEmail ?? '';
    if (email.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: email));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.copiedEmailSnack)),
        );
      }
    }
  }

  Future<void> _handleWhatsApp() async {
    if (config.onLaunchUri == null) return;
    final uri = SupportUriBuilder.buildWhatsAppUri(config, isBangla: isBangla);
    await config.onLaunchUri!(uri);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = strings ?? HelpFaqStrings.of(isBangla: isBangla);
    final hasEmail =
        config.supportEmail != null && config.supportEmail!.trim().isNotEmpty;
    final hasWhatsApp = config.whatsAppNumber != null &&
        config.whatsAppNumber!.trim().isNotEmpty &&
        config.onLaunchUri != null;

    if (!hasEmail && !hasWhatsApp) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.support_agent_rounded, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.supportCardTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            s.supportCardSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (hasEmail)
                FilledButton.tonalIcon(
                  onPressed: () => _handleEmail(context, s),
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: Text(
                    config.onLaunchUri != null
                        ? s.emailSupportLabel
                        : s.copyEmailLabel,
                  ),
                ),
              if (hasWhatsApp)
                OutlinedButton.icon(
                  onPressed: _handleWhatsApp,
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: Text(s.whatsAppSupportLabel),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full searchable offline Help & FAQ screen (`EN` + `বাংলা`).
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({
    super.key,
    required this.controller,
    this.supportConfig,
    this.isBangla = false,
    this.strings,
  });

  final HelpFaqController controller;
  final SupportContactConfig? supportConfig;
  final bool isBangla;
  final HelpFaqStrings? strings;

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.query);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = widget.strings ?? HelpFaqStrings.of(isBangla: widget.isBangla);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.screenTitle),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final categories =
              widget.controller.categories(isBangla: widget.isBangla);
          final items = widget.controller.filteredItems();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextField(
                controller: _searchCtrl,
                onChanged: widget.controller.setQuery,
                decoration: InputDecoration(
                  hintText: s.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  suffixIcon: widget.controller.query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            widget.controller.setQuery('');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                ),
              ),
              if (categories.length > 1) ...<Widget>[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected:
                              widget.controller.selectedCategoryId == null,
                          label: Text(s.allCategoriesLabel),
                          onSelected: (_) =>
                              widget.controller.setCategoryId(null),
                        ),
                      ),
                      for (final cat in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            selected:
                                widget.controller.selectedCategoryId == cat.key,
                            label: Text(cat.value),
                            onSelected: (_) =>
                                widget.controller.setCategoryId(cat.key),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      s.noMatchesText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final item in items)
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    child: ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      title: Text(
                        item.question(isBangla: widget.isBangla),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      children: <Widget>[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item.answer(isBangla: widget.isBangla),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _HelpfulVoteRow(
                          controller: widget.controller,
                          faqId: item.id,
                          strings: s,
                        ),
                      ],
                    ),
                  ),
              if (widget.supportConfig != null) ...<Widget>[
                const SizedBox(height: 8),
                SupportContactCard(
                  config: widget.supportConfig!,
                  isBangla: widget.isBangla,
                  strings: s,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HelpfulVoteRow extends StatelessWidget {
  const _HelpfulVoteRow({
    required this.controller,
    required this.faqId,
    required this.strings,
  });

  final HelpFaqController controller;
  final String faqId;
  final HelpFaqStrings strings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final vote = controller.helpfulVoteOf(faqId);
    if (vote != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          strings.thanksFeedbackLabel,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      );
    }

    return Row(
      children: <Widget>[
        Text(
          strings.wasHelpfulPrompt,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: () => controller.markHelpful(faqId, helpful: true),
          icon: const Icon(Icons.thumb_up_alt_outlined, size: 16),
          label: Text(strings.yesHelpfulLabel),
        ),
        TextButton.icon(
          onPressed: () => controller.markHelpful(faqId, helpful: false),
          icon: const Icon(Icons.thumb_down_alt_outlined, size: 16),
          label: Text(strings.noHelpfulLabel),
        ),
      ],
    );
  }
}

/// 1-line Settings tile that opens [HelpCenterScreen].
class HelpSettingsTile extends StatelessWidget {
  const HelpSettingsTile({
    super.key,
    required this.controller,
    this.supportConfig,
    this.isBangla = false,
    this.strings,
  });

  final HelpFaqController controller;
  final SupportContactConfig? supportConfig;
  final bool isBangla;
  final HelpFaqStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? HelpFaqStrings.of(isBangla: isBangla);
    return ListTile(
      leading: const Icon(Icons.help_outline_rounded),
      title: Text(s.screenTitle),
      subtitle: Text(s.settingsSubtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HelpCenterScreen(
              controller: controller,
              supportConfig: supportConfig,
              isBangla: isBangla,
              strings: s,
            ),
          ),
        );
      },
    );
  }
}
