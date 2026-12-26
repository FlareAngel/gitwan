import '../../core/network/dio_client.dart';

class TocHeading {
  final int level; // 1, 2, 3
  final String title;
  final String anchor;
  final int sectionIndex;

  const TocHeading({
    required this.level,
    required this.title,
    required this.anchor,
    required this.sectionIndex,
  });
}

class ReadmeSection {
  final int index;
  final String heading;
  final int level;
  final String markdown;

  const ReadmeSection({
    required this.index,
    required this.heading,
    required this.level,
    required this.markdown,
  });
}

class ProcessedReadme {
  final String cleanedMarkdown;
  final List<String> foldedBadges;
  final List<TocHeading> toc;
  final List<ReadmeSection> sections;
  final bool hasComplexHtml;

  const ProcessedReadme({
    required this.cleanedMarkdown,
    required this.foldedBadges,
    required this.toc,
    required this.sections,
    required this.hasComplexHtml,
  });
}

class ReadmePreprocessor {
  const ReadmePreprocessor._();

  static final RegExp _badgeHostPattern = RegExp(
    r'(shields\.io|badgen\.net|codecov\.io|travis-ci|circleci|sonarcloud|codacy|snyk\.io|coveralls\.io|badge\.fury\.io|komarev\.com|visitor-badge|hits\.seeyoufarm|github\.com/[^/]+/[^/]+/actions/workflows/.+/badge|github\.com/[^/]+/[^/]+/workflows/.+/badge)',
    caseSensitive: false,
  );

  /// Detects if the primary README links directly to an official Chinese README file.
  static String? detectChineseReadmePath(String markdown) {
    final linkPattern = RegExp(
      r'\[([^\]]*(?:中文|简体|Chinese|zh[-_]?CN)[^\]]*)\]\(([^)\s]+)\)',
      caseSensitive: false,
    );
    for (final m in linkPattern.allMatches(markdown)) {
      final href = (m.group(2) ?? '').trim();
      if (href.toLowerCase().endsWith('.md') && !href.startsWith('#')) {
        return href;
      }
    }
    final htmlLink = RegExp(
      r'<a\b[^>]*href=["' "'" r']([^"' "'" r']+\.md)["' "'" r'][^>]*>([^<]*(?:中文|简体|Chinese)[^<]*)</a>',
      caseSensitive: false,
    );
    final hm = htmlLink.firstMatch(markdown);
    if (hm != null) return hm.group(1)?.trim();
    return null;
  }

  /// Resolves a relative asset path or github.com/blob URL to raw.githubusercontent.com,
  /// applying optional image proxy acceleration template.
  static String resolveAssetUrl(
    String rawUrl, {
    required String owner,
    required String repo,
    required String defaultBranch,
    String imageProxyTemplate = '',
  }) {
    var url = rawUrl.trim();
    if (url.isEmpty || url.startsWith('data:') || url.startsWith('#') || url.startsWith('mailto:')) {
      return url;
    }
    if (url.startsWith('//')) {
      url = 'https:$url';
    } else if (RegExp(r'^https?://', caseSensitive: false).hasMatch(url)) {
      final blobMatch = RegExp(
        r'^https?://github\.com/([^/]+)/([^/]+)/(?:blob|raw)/([^/]+)/(.+)$',
        caseSensitive: false,
      ).firstMatch(url);
      if (blobMatch != null) {
        final cleanedPath = blobMatch.group(4)!.replaceAll(RegExp(r'\?raw=true', caseSensitive: false), '');
        url =
            'https://raw.githubusercontent.com/${blobMatch.group(1)}/${blobMatch.group(2)}/${blobMatch.group(3)}/$cleanedPath';
      }
    } else {
      final cleanRel = url.replaceFirst(RegExp(r'^\.?/'), '').replaceAll(RegExp(r'^(\.\./)+'), '');
      url = 'https://raw.githubusercontent.com/$owner/$repo/$defaultBranch/$cleanRel';
    }
    return rewriteImageUrl(url, imageProxyTemplate);
  }

  /// Resolves HTML `<picture>` tags based on active theme brightness (dark vs light).
  static String resolvePictureTags(String markdown, {required bool isDark}) {
    final pictureRegex = RegExp(r'<picture\b[^>]*>([\s\S]*?)</picture>', caseSensitive: false);
    return markdown.replaceAllMapped(pictureRegex, (match) {
      final inner = match.group(1) ?? '';
      final sourceRegex = RegExp(r'<source\b[^>]*>', caseSensitive: false);
      String? chosenSrc;

      for (final s in sourceRegex.allMatches(inner)) {
        final tag = s.group(0) ?? '';
        final media = _extractAttr(tag, 'media').toLowerCase();
        final srcset = _extractAttr(tag, 'srcset');
        if (srcset.isEmpty) continue;
        final matchesDark = media.contains('prefers-color-scheme: dark');
        final matchesLight = media.contains('prefers-color-scheme: light');
        if (isDark && matchesDark) {
          chosenSrc = srcset.split(',').first.trim().split(' ').first;
          break;
        }
        if (!isDark && matchesLight) {
          chosenSrc = srcset.split(',').first.trim().split(' ').first;
          break;
        }
      }

      if (chosenSrc == null || chosenSrc.isEmpty) {
        final imgMatch = RegExp(r'<img\b[^>]*>', caseSensitive: false).firstMatch(inner);
        if (imgMatch != null) {
          chosenSrc = _extractAttr(imgMatch.group(0) ?? '', 'src');
        }
      }

      if (chosenSrc == null || chosenSrc.isEmpty) return '';
      return '\n![]($chosenSrc)\n';
    });
  }

  /// Resolves GitHub `#gh-dark-mode-only` / `#gh-light-mode-only` dual-mode image syntax.
  static String resolveDualModeHashImages(String markdown, {required bool isDark}) {
    // 1. Markdown images: ![alt](url#gh-dark-mode-only)
    var out = markdown.replaceAllMapped(
      RegExp(r'!\[([^\]]*)\]\(([^)\n]+)\)'),
      (m) {
        final alt = m.group(1) ?? '';
        final url = (m.group(2) ?? '').trim();
        final lower = url.toLowerCase();
        if (lower.contains('#gh-dark-mode-only')) {
          return isDark ? '![$alt](${url.replaceAll(RegExp(r'#gh-dark-mode-only', caseSensitive: false), '')})' : '';
        }
        if (lower.contains('#gh-light-mode-only')) {
          return !isDark ? '![$alt](${url.replaceAll(RegExp(r'#gh-light-mode-only', caseSensitive: false), '')})' : '';
        }
        return m.group(0)!;
      },
    );

    // 2. HTML <img> tags with #gh-dark-mode-only / #gh-light-mode-only
    out = out.replaceAllMapped(
      RegExp(r'<img\b[^>]*>', caseSensitive: false),
      (m) {
        final tag = m.group(0) ?? '';
        final src = _extractAttr(tag, 'src');
        if (src.isEmpty) return tag;
        final lower = src.toLowerCase();
        if (lower.contains('#gh-dark-mode-only')) {
          if (!isDark) return '';
          final clean = src.replaceAll(RegExp(r'#gh-dark-mode-only', caseSensitive: false), '');
          final alt = _extractAttr(tag, 'alt');
          return '![$alt]($clean)';
        }
        if (lower.contains('#gh-light-mode-only')) {
          if (isDark) return '';
          final clean = src.replaceAll(RegExp(r'#gh-light-mode-only', caseSensitive: false), '');
          final alt = _extractAttr(tag, 'alt');
          return '![$alt]($clean)';
        }
        final alt = _extractAttr(tag, 'alt');
        return '![$alt]($src)';
      },
    );

    return out;
  }

  /// Main preprocessing pipeline for the native Flutter Markdown reader.
  static ProcessedReadme process({
    required String rawMarkdown,
    required String owner,
    required String repo,
    required String defaultBranch,
    required bool isDark,
    String imageProxyTemplate = '',
  }) {
    final hasComplexHtml = RegExp(
      r'<(table|iframe|details|summary|svg|video)\b',
      caseSensitive: false,
    ).hasMatch(rawMarkdown);

    // 1. Resolve <picture> and dual-mode hash images
    var text = resolvePictureTags(rawMarkdown, isDark: isDark);
    text = resolveDualModeHashImages(text, isDark: isDark);

    // Strip pure layout wrapper tags (<p align="center">, <div>, <center>) while keeping content
    text = text.replaceAll(RegExp(r'</?(?:p|div|center|span|br)\b[^>]*>', caseSensitive: false), '\n');

    // 2. Fold badge images (linked or standalone shields/CI badges)
    final foldedBadges = <String>[];
    final linkedBadgeRegex = RegExp(
      r'\[!\[([^\]]*)\]\(([^)\n]+)\)\]\(([^)\n]+)\)',
    );
    text = text.replaceAllMapped(linkedBadgeRegex, (m) {
      final alt = (m.group(1) ?? '').trim();
      final imgUrl = (m.group(2) ?? '').trim();
      if (_isBadgeUrl(imgUrl, alt)) {
        foldedBadges.add(alt.isNotEmpty ? alt : _badgeFallbackLabel(imgUrl));
        return '';
      }
      final resolved = resolveAssetUrl(
        imgUrl,
        owner: owner,
        repo: repo,
        defaultBranch: defaultBranch,
        imageProxyTemplate: imageProxyTemplate,
      );
      return '[![$alt]($resolved)](${m.group(3)})';
    });

    final standaloneImgRegex = RegExp(r'!\[([^\]]*)\]\(([^)\n]+)\)');
    text = text.replaceAllMapped(standaloneImgRegex, (m) {
      final alt = (m.group(1) ?? '').trim();
      final imgUrl = (m.group(2) ?? '').trim();
      if (_isBadgeUrl(imgUrl, alt)) {
        foldedBadges.add(alt.isNotEmpty ? alt : _badgeFallbackLabel(imgUrl));
        return '';
      }
      final resolved = resolveAssetUrl(
        imgUrl,
        owner: owner,
        repo: repo,
        defaultBranch: defaultBranch,
        imageProxyTemplate: imageProxyTemplate,
      );
      return '![$alt]($resolved)';
    });

    // Clean excessive blank lines left by removed badge walls
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();

    // 3. Extract TOC and sections for reader navigation & per-section translation / AI slicing
    final sections = splitSections(text);
    final toc = <TocHeading>[];
    for (final sec in sections) {
      if (sec.heading.isNotEmpty && sec.level >= 1 && sec.level <= 3) {
        toc.add(
          TocHeading(
            level: sec.level,
            title: sec.heading,
            anchor: sec.heading.toLowerCase().replaceAll(RegExp(r'[^\w\u4e00-\u9fa5]+'), '-'),
            sectionIndex: sec.index,
          ),
        );
      }
    }

    return ProcessedReadme(
      cleanedMarkdown: text,
      foldedBadges: foldedBadges,
      toc: toc,
      sections: sections,
      hasComplexHtml: hasComplexHtml,
    );
  }

  /// Splits Markdown into logical heading-bounded sections (ignoring headings inside code fences).
  static List<ReadmeSection> splitSections(String markdown) {
    final lines = markdown.split('\n');
    final sections = <ReadmeSection>[];
    var currentHeading = '简介';
    var currentLevel = 0;
    final buffer = StringBuffer();
    var inFence = false;

    void flush() {
      final content = buffer.toString().trim();
      if (content.isNotEmpty || sections.isEmpty) {
        sections.add(
          ReadmeSection(
            index: sections.length,
            heading: currentHeading,
            level: currentLevel,
            markdown: content,
          ),
        );
      }
      buffer.clear();
    }

    for (final line in lines) {
      if (line.trimLeft().startsWith('```')) {
        inFence = !inFence;
      }
      final headingMatch = !inFence ? RegExp(r'^(#{1,3})\s+(.+)$').firstMatch(line) : null;
      if (headingMatch != null) {
        if (buffer.isNotEmpty) flush();
        currentLevel = headingMatch.group(1)!.length;
        currentHeading = headingMatch
            .group(2)!
            .replaceAll(RegExp(r'<[^>]+>'), '')
            .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]*\)'), r'$1')
            .trim();
        buffer.writeln(line);
      } else {
        buffer.writeln(line);
      }
    }
    flush();
    return sections;
  }

  /// Builds a token-thrifty context slice (6,000 ~ 8,000 chars) for the AI companion drawer,
  /// prioritizing overview, features, installation, and usage while dropping bulky changelogs/contributors.
  static String buildAiContextSlice(String markdown, {int maxChars = 7200}) {
    if (markdown.length <= maxChars) return markdown;

    final sections = splitSections(markdown);
    final skipPattern = RegExp(
      r'(changelog|contributors|acknowledg|star history|sponsors|backers|license|release notes)',
      caseSensitive: false,
    );
    final priorityPattern = RegExp(
      r'(intro|overview|feature|install|quick ?start|usage|getting started|architecture|简介|特性|安装|快速开始|使用)',
      caseSensitive: false,
    );

    final prioritized = <ReadmeSection>[];
    final regular = <ReadmeSection>[];

    for (var i = 0; i < sections.length; i++) {
      final s = sections[i];
      if (i > 0 && skipPattern.hasMatch(s.heading)) continue;
      if (i == 0 || priorityPattern.hasMatch(s.heading)) {
        prioritized.add(s);
      } else {
        regular.add(s);
      }
    }

    final buffer = StringBuffer();
    for (final sec in [...prioritized, ...regular]) {
      if (buffer.length >= maxChars) break;
      final remaining = maxChars - buffer.length;
      if (sec.markdown.length <= remaining) {
        buffer.writeln(sec.markdown);
        buffer.writeln();
      } else {
        buffer.writeln(sec.markdown.substring(0, remaining));
        break;
      }
    }
    return buffer.toString().trim();
  }

  static bool _isBadgeUrl(String url, String alt) {
    if (_badgeHostPattern.hasMatch(url)) return true;
    final lower = url.toLowerCase();
    if (lower.endsWith('.svg') && (lower.contains('badge') || lower.contains('status'))) {
      return true;
    }
    final altLower = alt.toLowerCase();
    if (lower.contains('.svg') &&
        (altLower.contains('license') ||
            altLower.contains('build') ||
            altLower.contains('version') ||
            altLower.contains('downloads') ||
            altLower.contains('stars'))) {
      return true;
    }
    return false;
  }

  static String _badgeFallbackLabel(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('license')) return 'License';
    if (lower.contains('workflow') || lower.contains('actions')) return 'CI';
    if (lower.contains('release') || lower.contains('version')) return 'Version';
    if (lower.contains('stars')) return 'Stars';
    return 'Badge';
  }

  static String _extractAttr(String tag, String attr) {
    final m = RegExp(
      '$attr\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\'|([^\\s>]+))',
      caseSensitive: false,
    ).firstMatch(tag);
    return (m?.group(1) ?? m?.group(2) ?? m?.group(3) ?? '').trim();
  }
}
