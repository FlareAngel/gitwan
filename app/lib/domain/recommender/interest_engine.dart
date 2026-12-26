import 'dart:math' as math;

import '../models/repo_item.dart';

class BehaviorSignal {
  final String repoId;
  final String eventType;
  final String topic;
  final double value;
  final DateTime createdAt;

  const BehaviorSignal({
    required this.repoId,
    required this.eventType,
    required this.topic,
    required this.value,
    required this.createdAt,
  });
}

class InterestEvidence {
  final String topic;
  final double weight;
  final int evidenceCount;
  final List<String> sourceRepos;
  final String summaryReason;
  final bool isBlocked;

  const InterestEvidence({
    required this.topic,
    required this.weight,
    required this.evidenceCount,
    required this.sourceRepos,
    required this.summaryReason,
    this.isBlocked = false,
  });
}

/// Local explainable interest profile & multi-factor reranking engine.
///
/// Follows DESIGN_BLUEPRINT Section 5.3:
/// - 7-day half-life decay: decay = 2^(-dt / 7d)
/// - Anti-noise threshold: implicit deep reads (>=10s / source_click) require >= 2 distinct repos
///   sharing the same primary topic within 30 days.
/// - Explicit strong signals: star (+6), bookmark (+5), topic_fav (+9), recent tag_click (+3 decayed).
/// - Multi-factor score: w1 * tanh(affinity) + w2 * log10(1+stars)/6 + w3 * freshBonus
///   + followBoost - seenPenalty + RoundHash(x, round)
class InterestEngine {
  const InterestEngine._();

  static const double halfLifeDays = 7.0;

  static double decayFactor(DateTime eventTime, DateTime now) {
    final days = math.max(0.0, now.difference(eventTime).inMinutes / (60.0 * 24.0));
    return math.pow(2.0, -days / halfLifeDays).toDouble();
  }

  /// Computes transparent per-topic interest profile with evidence trails.
  static List<InterestEvidence> buildInterestProfile({
    required List<BehaviorSignal> events,
    required Set<String> blockedTopics,
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final cutoff30d = refNow.subtract(const Duration(days: 30));
    final cutoff7d = refNow.subtract(const Duration(days: 7));

    final explicitScores = <String, double>{};
    final implicitScores = <String, double>{};
    final implicitDistinctRepos = <String, Set<String>>{};
    final allReposByTopic = <String, Set<String>>{};
    final countsByTopic = <String, int>{};
    final reasonsByTopic = <String, Set<String>>{};

    for (final ev in events) {
      if (ev.createdAt.isBefore(cutoff30d)) continue;
      final topic = ev.topic.trim().toLowerCase();
      if (topic.isEmpty) continue;

      final decay = decayFactor(ev.createdAt, refNow);

      switch (ev.eventType) {
        case 'star':
          explicitScores[topic] = (explicitScores[topic] ?? 0) + 6.0 * decay;
          allReposByTopic.putIfAbsent(topic, () => {}).add(ev.repoId);
          countsByTopic[topic] = (countsByTopic[topic] ?? 0) + 1;
          reasonsByTopic.putIfAbsent(topic, () => {}).add('Star 仓库');
          break;
        case 'unstar':
          explicitScores[topic] = (explicitScores[topic] ?? 0) - 4.0 * decay;
          break;
        case 'bookmark':
          explicitScores[topic] = (explicitScores[topic] ?? 0) + 5.0 * decay;
          allReposByTopic.putIfAbsent(topic, () => {}).add(ev.repoId);
          countsByTopic[topic] = (countsByTopic[topic] ?? 0) + 1;
          reasonsByTopic.putIfAbsent(topic, () => {}).add('稍后读/收藏');
          break;
        case 'topic_fav':
          explicitScores[topic] = (explicitScores[topic] ?? 0) + 9.0 * decay;
          countsByTopic[topic] = (countsByTopic[topic] ?? 0) + 1;
          reasonsByTopic.putIfAbsent(topic, () => {}).add('收藏标签');
          break;
        case 'tag_click':
          if (!ev.createdAt.isBefore(cutoff7d)) {
            explicitScores[topic] = (explicitScores[topic] ?? 0) + 3.0 * decay;
            countsByTopic[topic] = (countsByTopic[topic] ?? 0) + 1;
            reasonsByTopic.putIfAbsent(topic, () => {}).add('近 7 天主动检索');
          }
          break;
        case 'read_seconds':
          if (ev.value >= 10.0) {
            implicitScores[topic] = (implicitScores[topic] ?? 0) + 2.5 * decay;
            implicitDistinctRepos.putIfAbsent(topic, () => {}).add(ev.repoId);
            allReposByTopic.putIfAbsent(topic, () => {}).add(ev.repoId);
            countsByTopic[topic] = (countsByTopic[topic] ?? 0) + 1;
            reasonsByTopic.putIfAbsent(topic, () => {}).add('深度阅读 ≥10s');
          }
          break;
        case 'source_click':
          implicitScores[topic] = (implicitScores[topic] ?? 0) + 2.0 * decay;
          implicitDistinctRepos.putIfAbsent(topic, () => {}).add(ev.repoId);
          allReposByTopic.putIfAbsent(topic, () => {}).add(ev.repoId);
          countsByTopic[topic] = (countsByTopic[topic] ?? 0) + 1;
          reasonsByTopic.putIfAbsent(topic, () => {}).add('跳转原仓');
          break;
        case 'hide':
          explicitScores[topic] = (explicitScores[topic] ?? 0) - 5.0 * decay;
          break;
      }
    }

    final allTopics = <String>{
      ...explicitScores.keys,
      ...implicitScores.keys,
      ...blockedTopics,
    };

    final profile = <InterestEvidence>[];
    for (final topic in allTopics) {
      final exp = explicitScores[topic] ?? 0.0;
      final impRepos = implicitDistinctRepos[topic]?.length ?? 0;
      // Anti-noise threshold: implicit deep signals count only when >= 2 distinct repos share the topic
      final imp = impRepos >= 2 ? (implicitScores[topic] ?? 0.0) : 0.0;
      final total = exp + imp;
      final isBlocked = blockedTopics.contains(topic);

      if (total <= 0.25 && !isBlocked) continue;

      profile.add(
        InterestEvidence(
          topic: topic,
          weight: double.parse(total.toStringAsFixed(2)),
          evidenceCount: countsByTopic[topic] ?? 0,
          sourceRepos: (allReposByTopic[topic] ?? const <String>{}).take(5).toList(),
          summaryReason: (reasonsByTopic[topic] ?? const {'历史偏好'}).join(' · '),
          isBlocked: isBlocked,
        ),
      );
    }

    profile.sort((a, b) {
      if (a.isBlocked != b.isBlocked) return a.isBlocked ? 1 : -1;
      return b.weight.compareTo(a.weight);
    });
    return profile;
  }

  /// Reranks candidate repositories using the multi-factor formula.
  static List<RepoItem> rerank({
    required List<RepoItem> candidates,
    required List<InterestEvidence> profile,
    Set<String> followedOwners = const {},
    Set<String> seenRepoIds = const {},
    Set<String> hiddenRepoIds = const {},
    int round = 0,
    double w1Affinity = 0.42,
    double w2Stars = 0.28,
    double w3Fresh = 0.18,
  }) {
    final activeWeights = <String, double>{
      for (final p in profile)
        if (!p.isBlocked && p.weight > 0) p.topic: p.weight,
    };

    final scored = <(RepoItem, double)>[];
    for (final repo in candidates) {
      if (hiddenRepoIds.contains(repo.id)) continue;

      // Single primary topic + bounded secondary topic contribution smoothed via tanh
      var rawAffinity = activeWeights[repo.primaryTopic] ?? 0.0;
      rawAffinity += (activeWeights[repo.category.toLowerCase()] ?? 0.0) * 0.45;
      for (final t in repo.topics.skip(1).take(2)) {
        rawAffinity += (activeWeights[t.toLowerCase()] ?? 0.0) * 0.25;
      }
      final affinity = _tanh(rawAffinity / 8.0);

      final starFactor = (math.log(1 + math.max(0, repo.stars)) / math.ln10) / 6.0;
      final freshBonus = repo.starsDelta24h > 0
          ? math.min(1.0, (math.log(1 + repo.starsDelta24h) / math.ln10) / 3.0)
          : (repo.trendingSource == 'new_7d' ? 0.65 : 0.25);
      final followBoost = followedOwners.contains(repo.owner.toLowerCase()) ? 0.22 : 0.0;
      final seenPenalty = seenRepoIds.contains(repo.id) ? 0.35 : 0.0;
      final roundNoise = _roundHash(repo.id, round) * 0.14;

      final score = w1Affinity * affinity +
          w2Stars * starFactor +
          w3Fresh * freshBonus +
          followBoost -
          seenPenalty +
          roundNoise;

      scored.add((repo, score));
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.map((e) => e.$1).toList();
  }

  static double _tanh(double x) {
    final e2x = math.exp(2 * x.clamp(-10.0, 10.0));
    return (e2x - 1) / (e2x + 1);
  }

  static double _roundHash(String repoId, int round) {
    var h = 2166136261 ^ round * 16777619;
    for (var i = 0; i < repoId.length; i++) {
      h ^= repoId.codeUnitAt(i);
      h = (h * 16777619) & 0x7fffffff;
    }
    return (h % 1000) / 1000.0;
  }
}
