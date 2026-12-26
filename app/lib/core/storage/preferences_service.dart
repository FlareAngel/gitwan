import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';

class AppSettings {
  final AppThemeKind appTheme;
  final AppThemeKind readerTheme;
  final double readerFontSize;
  final double readerLineHeight;
  final bool preferChineseReadme;
  final String customFeedUrl;
  final String imageProxyTemplate;
  final String customProxyAddress;
  final bool followSyncToGithub;
  final bool trackingEnabled;
  final bool onboardingSeen;
  final List<String> subscribedStacks;
  final List<String> blockedInterestTopics;
  final String aiPresetId;
  final String aiBaseUrl;
  final String aiModel;
  final int aiDailyTokenBudget;
  final int aiUsedTokensToday;
  final String aiTokenUsageDate;

  const AppSettings({
    this.appTheme = AppThemeKind.light,
    this.readerTheme = AppThemeKind.sepia,
    this.readerFontSize = 15.5,
    this.readerLineHeight = 1.68,
    this.preferChineseReadme = true,
    this.customFeedUrl = '',
    this.imageProxyTemplate = '',
    this.customProxyAddress = '',
    this.followSyncToGithub = true,
    this.trackingEnabled = true,
    this.onboardingSeen = false,
    this.subscribedStacks = const ['ai', 'productivity', 'cross-platform', 'web'],
    this.blockedInterestTopics = const [],
    this.aiPresetId = 'deepseek',
    this.aiBaseUrl = 'https://api.deepseek.com/v1',
    this.aiModel = 'deepseek-chat',
    this.aiDailyTokenBudget = 80000,
    this.aiUsedTokensToday = 0,
    this.aiTokenUsageDate = '',
  });

  AppSettings copyWith({
    AppThemeKind? appTheme,
    AppThemeKind? readerTheme,
    double? readerFontSize,
    double? readerLineHeight,
    bool? preferChineseReadme,
    String? customFeedUrl,
    String? imageProxyTemplate,
    String? customProxyAddress,
    bool? followSyncToGithub,
    bool? trackingEnabled,
    bool? onboardingSeen,
    List<String>? subscribedStacks,
    List<String>? blockedInterestTopics,
    String? aiPresetId,
    String? aiBaseUrl,
    String? aiModel,
    int? aiDailyTokenBudget,
    int? aiUsedTokensToday,
    String? aiTokenUsageDate,
  }) {
    return AppSettings(
      appTheme: appTheme ?? this.appTheme,
      readerTheme: readerTheme ?? this.readerTheme,
      readerFontSize: readerFontSize ?? this.readerFontSize,
      readerLineHeight: readerLineHeight ?? this.readerLineHeight,
      preferChineseReadme: preferChineseReadme ?? this.preferChineseReadme,
      customFeedUrl: customFeedUrl ?? this.customFeedUrl,
      imageProxyTemplate: imageProxyTemplate ?? this.imageProxyTemplate,
      customProxyAddress: customProxyAddress ?? this.customProxyAddress,
      followSyncToGithub: followSyncToGithub ?? this.followSyncToGithub,
      trackingEnabled: trackingEnabled ?? this.trackingEnabled,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      subscribedStacks: subscribedStacks ?? this.subscribedStacks,
      blockedInterestTopics: blockedInterestTopics ?? this.blockedInterestTopics,
      aiPresetId: aiPresetId ?? this.aiPresetId,
      aiBaseUrl: aiBaseUrl ?? this.aiBaseUrl,
      aiModel: aiModel ?? this.aiModel,
      aiDailyTokenBudget: aiDailyTokenBudget ?? this.aiDailyTokenBudget,
      aiUsedTokensToday: aiUsedTokensToday ?? this.aiUsedTokensToday,
      aiTokenUsageDate: aiTokenUsageDate ?? this.aiTokenUsageDate,
    );
  }

  List<String> get orderedFeedSources {
    final sources = <String>[];
    final custom = customFeedUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (custom.isNotEmpty) {
      sources.add(custom);
    }
    sources.add(AppConfig.defaultPagesFeedUrl);
    sources.add(AppConfig.defaultJsDelivrFeedUrl);
    sources.add(AppConfig.defaultRawFeedUrl);
    return sources.toSet().toList();
  }
}

class PreferencesService {
  PreferencesService(this._prefs);
  final SharedPreferences _prefs;

  AppSettings load() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = _prefs.getString('ai_token_usage_date') ?? '';
    final usedToday = savedDate == today ? (_prefs.getInt('ai_used_tokens_today') ?? 0) : 0;

    return AppSettings(
      appTheme: AppThemeKind.fromKey(_prefs.getString('app_theme')),
      readerTheme: AppThemeKind.fromKey(_prefs.getString('reader_theme') ?? 'sepia'),
      readerFontSize: _prefs.getDouble('reader_font_size') ?? 15.5,
      readerLineHeight: _prefs.getDouble('reader_line_height') ?? 1.68,
      preferChineseReadme: _prefs.getBool('prefer_zh_readme') ?? true,
      customFeedUrl: _prefs.getString('custom_feed_url') ?? '',
      imageProxyTemplate: _prefs.getString('image_proxy_template') ?? '',
      customProxyAddress: _prefs.getString('custom_proxy_address') ?? '',
      followSyncToGithub: _prefs.getBool('follow_sync_github') ?? true,
      trackingEnabled: _prefs.getBool('tracking_enabled') ?? true,
      onboardingSeen: _prefs.getBool('onboarding_seen') ?? false,
      subscribedStacks: _prefs.getStringList('subscribed_stacks') ??
          const ['ai', 'productivity', 'cross-platform', 'web'],
      blockedInterestTopics: _prefs.getStringList('blocked_interest_topics') ?? const [],
      aiPresetId: _prefs.getString('ai_preset_id') ?? 'deepseek',
      aiBaseUrl: _prefs.getString('ai_base_url') ?? 'https://api.deepseek.com/v1',
      aiModel: _prefs.getString('ai_model') ?? 'deepseek-chat',
      aiDailyTokenBudget: _prefs.getInt('ai_daily_token_budget') ?? 80000,
      aiUsedTokensToday: usedToday,
      aiTokenUsageDate: today,
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString('app_theme', s.appTheme.key);
    await _prefs.setString('reader_theme', s.readerTheme.key);
    await _prefs.setDouble('reader_font_size', s.readerFontSize);
    await _prefs.setDouble('reader_line_height', s.readerLineHeight);
    await _prefs.setBool('prefer_zh_readme', s.preferChineseReadme);
    await _prefs.setString('custom_feed_url', s.customFeedUrl);
    await _prefs.setString('image_proxy_template', s.imageProxyTemplate);
    await _prefs.setString('custom_proxy_address', s.customProxyAddress);
    await _prefs.setBool('follow_sync_github', s.followSyncToGithub);
    await _prefs.setBool('tracking_enabled', s.trackingEnabled);
    await _prefs.setBool('onboarding_seen', s.onboardingSeen);
    await _prefs.setStringList('subscribed_stacks', s.subscribedStacks);
    await _prefs.setStringList('blocked_interest_topics', s.blockedInterestTopics);
    await _prefs.setString('ai_preset_id', s.aiPresetId);
    await _prefs.setString('ai_base_url', s.aiBaseUrl);
    await _prefs.setString('ai_model', s.aiModel);
    await _prefs.setInt('ai_daily_token_budget', s.aiDailyTokenBudget);
    await _prefs.setInt('ai_used_tokens_today', s.aiUsedTokensToday);
    await _prefs.setString('ai_token_usage_date', s.aiTokenUsageDate);
  }

  Future<void> clearAll() => _prefs.clear();
}
