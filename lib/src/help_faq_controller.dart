import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'faq_models.dart';

/// Decoupled controller managing FAQ search/category filtering, helpfulness
/// votes, and persistent Quick-Tip Coach Banner dismissal.
class HelpFaqController extends ChangeNotifier {
  HelpFaqController({
    List<FaqItem>? items,
    this.dismissedTipsKey = 'smart_help_dismissed_tips_v1',
    this.helpfulVotesPrefix = 'smart_help_vote_v1_',
  }) : _items = List<FaqItem>.unmodifiable(
          items ?? FaqPresets.universalItems(),
        );

  final List<FaqItem> _items;
  final String dismissedTipsKey;
  final String helpfulVotesPrefix;

  SharedPreferences? _prefs;
  String _query = '';
  String? _selectedCategoryId;
  final Set<String> _dismissedTips = <String>{};
  final Map<String, bool> _helpfulVotes = <String, bool>{};

  List<FaqItem> get allItems => _items;
  String get query => _query;
  String? get selectedCategoryId => _selectedCategoryId;

  Future<void> init({SharedPreferences? prefs}) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    final savedTips = _prefs?.getStringList(dismissedTipsKey);
    if (savedTips != null) {
      _dismissedTips
        ..clear()
        ..addAll(savedTips);
    }
    for (final item in _items) {
      final key = '$helpfulVotesPrefix${item.id}';
      if (_prefs != null && _prefs!.containsKey(key)) {
        final vote = _prefs!.getBool(key);
        if (vote != null) {
          _helpfulVotes[item.id] = vote;
        }
      }
    }
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategoryId(String? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  /// Distinct `(categoryId, label)` pairs in insertion order.
  List<MapEntry<String, String>> categories({required bool isBangla}) {
    final seen = <String, String>{};
    for (final item in _items) {
      seen.putIfAbsent(
          item.categoryId, () => item.category(isBangla: isBangla));
    }
    return seen.entries.toList(growable: false);
  }

  /// Filtered FAQs matching active category and English/Bangla search query.
  List<FaqItem> filteredItems() {
    final normalizedQuery = _normalize(_query);
    return _items.where((item) {
      if (_selectedCategoryId != null &&
          item.categoryId != _selectedCategoryId) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      final haystack = _normalize(
        '${item.questionEn} ${item.questionBn} '
        '${item.answerEn} ${item.answerBn} '
        '${item.keywords.join(' ')}',
      );
      for (final token in normalizedQuery.split(' ')) {
        if (token.isNotEmpty && !haystack.contains(token)) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  bool? helpfulVoteOf(String faqId) => _helpfulVotes[faqId];

  Future<void> markHelpful(String faqId, {required bool helpful}) async {
    _helpfulVotes[faqId] = helpful;
    await _prefs?.setBool('$helpfulVotesPrefix$faqId', helpful);
    notifyListeners();
  }

  bool shouldShowTip(String tipId) => !_dismissedTips.contains(tipId);

  Future<void> dismissTip(String tipId) async {
    if (_dismissedTips.add(tipId)) {
      await _prefs?.setStringList(
        dismissedTipsKey,
        _dismissedTips.toList(growable: false),
      );
      notifyListeners();
    }
  }

  Future<void> resetAllTips() async {
    _dismissedTips.clear();
    await _prefs?.remove(dismissedTipsKey);
    notifyListeners();
  }

  static String _normalize(String raw) {
    if (raw.isEmpty) return '';
    final buf = StringBuffer();
    for (final rune in raw.toLowerCase().runes) {
      if (rune >= 0x09E6 && rune <= 0x09EF) {
        buf.writeCharCode(0x30 + (rune - 0x09E6));
      } else {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
