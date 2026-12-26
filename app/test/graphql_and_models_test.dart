import 'package:flutter_test/flutter_test.dart';
import 'package:gitwan/core/storage/preferences_service.dart';
import 'package:gitwan/data/api/github_api.dart';
import 'package:gitwan/domain/models/repo_item.dart';

void main() {
  group('GraphQL Batch Release Radar', () {
    test('assembles single aliased GraphQL query for 45 repositories', () {
      final repoIds = List.generate(45, (i) => 'org$i/repo$i');
      final query = GitHubApi.buildBatchReleasesGraphQLQuery(repoIds);

      expect(query, contains('query GitWanReleaseRadar'));
      expect(query, contains('r0: repository(owner: "org0", name: "repo0")'));
      expect(query, contains('r44: repository(owner: "org44", name: "repo44")'));
    });

    test('filters out draft and prerelease versions by default', () {
      final mockResponse = {
        'r0': {
          'nameWithOwner': 'flutter/flutter',
          'releases': {
            'nodes': [
              {
                'tagName': '3.51.0-beta.1',
                'name': 'Beta 1',
                'description': 'Preview',
                'publishedAt': '2026-12-26T10:00:00Z',
                'url': 'https://github.com/flutter/flutter/releases/tag/3.51.0-beta.1',
                'isPrerelease': true,
                'isDraft': false,
              },
              {
                'tagName': '3.50.4',
                'name': 'Flutter 3.50.4',
                'description': 'Stable hotfix',
                'publishedAt': '2026-12-20T10:00:00Z',
                'url': 'https://github.com/flutter/flutter/releases/tag/3.50.4',
                'isPrerelease': false,
                'isDraft': false,
              },
            ],
          },
        },
        'r1': {
          'nameWithOwner': 'acme/draft-only',
          'releases': {
            'nodes': [
              {
                'tagName': 'v1.0.0-draft',
                'name': 'Draft',
                'description': '',
                'publishedAt': '2026-12-25T10:00:00Z',
                'url': 'https://github.com/acme/draft-only/releases',
                'isPrerelease': false,
                'isDraft': true,
              },
            ],
          },
        },
      };

      final stableOnly = GitHubApi.parseBatchReleasesResponse(mockResponse);
      expect(stableOnly.length, 1);
      expect(stableOnly.first.tagName, '3.50.4');

      final withPre = GitHubApi.parseBatchReleasesResponse(mockResponse, includePrerelease: true);
      expect(withPre.length, 1);
      expect(withPre.first.tagName, '3.51.0-beta.1');
    });
  });

  group('Models & Multi-Source Feed Ordering', () {
    test('RepoItem clamps aspect ratio and strips opengraph.githubassets.com', () {
      final repo = RepoItem.fromJson({
        'id': 'acme/kit',
        'name': 'kit',
        'owner': 'acme',
        'zhTitle': '极客工具包',
        'images': [
          'https://opengraph.githubassets.com/123/acme/kit',
          'https://raw.githubusercontent.com/acme/kit/main/demo.png',
        ],
        'aspectHint': 2.5,
      });

      expect(repo.images, ['https://raw.githubusercontent.com/acme/kit/main/demo.png']);
      expect(repo.clampedAspectRatio, 1.25);
    });

    test('CustomChannelRule validates JSON and constructs GitHub query', () {
      final rule = CustomChannelRule.fromJson({
        'name': 'Rust 终端工具',
        'query': 'topic:tui',
        'lang': 'Rust',
        'days': 14,
        'minStars': 100,
        'popularityWeight': 0.7,
        'boostWords': ['cli', 'fast'],
      });

      final q = rule.buildGitHubQuery();
      expect(q, contains('topic:tui'));
      expect(q, contains('language:Rust'));
      expect(q, contains('stars:>=100'));
    });

    test('AppSettings puts custom feed URL ahead of GitHub Pages and jsDelivr', () {
      const settings = AppSettings(customFeedUrl: 'https://myfork.github.io/gitwan/');
      final sources = settings.orderedFeedSources;
      expect(sources.first, 'https://myfork.github.io/gitwan');
      expect(sources[1], contains('github.io'));
      expect(sources[2], contains('cdn.jsdelivr.net'));
    });
  });
}
