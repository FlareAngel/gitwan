import 'package:flutter_test/flutter_test.dart';
import 'package:gitwan/core/network/dio_client.dart';
import 'package:gitwan/domain/filter/readme_preprocessor.dart';

void main() {
  group('ReadmePreprocessor', () {
    test('folds top shields and workflow badges while keeping real images', () {
      const md = '''
# Awesome Tool
[![CI](https://github.com/acme/tool/actions/workflows/ci.yml/badge.svg)](https://github.com/acme/tool/actions)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Downloads](https://img.shields.io/npm/dm/tool)

![Screenshot](./docs/app.png)
''';
      final result = ReadmePreprocessor.process(
        rawMarkdown: md,
        owner: 'acme',
        repo: 'tool',
        defaultBranch: 'main',
        isDark: false,
      );

      expect(result.foldedBadges.length, 3);
      expect(result.cleanedMarkdown, isNot(contains('shields.io')));
      expect(
        result.cleanedMarkdown,
        contains('https://raw.githubusercontent.com/acme/tool/main/docs/app.png'),
      );
    });

    test('resolves <picture> dark/light sources based on active theme', () {
      const md = '''
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/banner-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="./assets/banner-light.png">
  <img alt="Banner" src="./assets/banner-fallback.png">
</picture>
''';
      final darkOut = ReadmePreprocessor.process(
        rawMarkdown: md,
        owner: 'acme',
        repo: 'ui',
        defaultBranch: 'main',
        isDark: true,
      );
      final lightOut = ReadmePreprocessor.process(
        rawMarkdown: md,
        owner: 'acme',
        repo: 'ui',
        defaultBranch: 'main',
        isDark: false,
      );

      expect(darkOut.cleanedMarkdown, contains('banner-dark.png'));
      expect(darkOut.cleanedMarkdown, isNot(contains('banner-light.png')));
      expect(lightOut.cleanedMarkdown, contains('banner-light.png'));
      expect(lightOut.cleanedMarkdown, isNot(contains('banner-dark.png')));
    });

    test('resolves #gh-dark-mode-only and #gh-light-mode-only images', () {
      const md = '''
![Hero Dark](./img/dark.png#gh-dark-mode-only)
![Hero Light](./img/light.png#gh-light-mode-only)
''';
      final darkOut = ReadmePreprocessor.process(
        rawMarkdown: md,
        owner: 'acme',
        repo: 'ui',
        defaultBranch: 'main',
        isDark: true,
      );
      final lightOut = ReadmePreprocessor.process(
        rawMarkdown: md,
        owner: 'acme',
        repo: 'ui',
        defaultBranch: 'main',
        isDark: false,
      );

      expect(darkOut.cleanedMarkdown, contains('img/dark.png'));
      expect(darkOut.cleanedMarkdown, isNot(contains('img/light.png')));
      expect(lightOut.cleanedMarkdown, contains('img/light.png'));
      expect(lightOut.cleanedMarkdown, isNot(contains('img/dark.png')));
    });

    test('rewrites relative paths, github blob URLs, and image proxy templates', () {
      final rawResolved = ReadmePreprocessor.resolveAssetUrl(
        'https://github.com/acme/demo/blob/dev/assets/shot.webp?raw=true',
        owner: 'acme',
        repo: 'demo',
        defaultBranch: 'main',
      );
      expect(rawResolved, 'https://raw.githubusercontent.com/acme/demo/dev/assets/shot.webp');

      final proxied = rewriteImageUrl(
        'https://raw.githubusercontent.com/acme/demo/main/a.png',
        'https://img.example.com/?url={encoded_url}',
      );
      expect(
        proxied,
        'https://img.example.com/?url=https%3A%2F%2Fraw.githubusercontent.com%2Facme%2Fdemo%2Fmain%2Fa.png',
      );
    });

    test('detects official Chinese README links and slices AI context within budget', () {
      final md = '''
# Project
[English](README.md) | [简体中文](./docs/README_zh.md)

## Overview
Fast local tool.

## Installation
Run `cargo install demo`.

## Changelog
${'v0.1.0 fixed bug\n' * 600}
''';
      expect(ReadmePreprocessor.detectChineseReadmePath(md), './docs/README_zh.md');

      final slice = ReadmePreprocessor.buildAiContextSlice(md, maxChars: 6500);
      expect(slice.length, lessThanOrEqualTo(6500));
      expect(slice, contains('Installation'));
      expect(slice, isNot(contains('v0.1.0 fixed bug')));
    });
  });
}
