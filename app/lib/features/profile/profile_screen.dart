import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/repo_item.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _profileExpanded = true;

  Future<void> _openDeviceFlowDialog() async {
    final gh = ref.read(githubApiProvider);
    var statusText = '正在向 GitHub 申请设备授权码…';
    String? userCode;
    String? verificationUri;
    String? errorMsg;
    var cancelled = false;
    var started = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          if (!started) {
            started = true;
            Future.microtask(() async {
              try {
                final dc = await gh.requestDeviceCode();
                if (cancelled) return;
                setDialogState(() {
                  userCode = dc.userCode;
                  verificationUri = dc.verificationUri;
                  statusText = '请复制上方 8 位设备码并前往 GitHub 完成授权，授权后本窗口自动登录。';
                });

                final intervalSec = dc.interval < 5 ? 5 : dc.interval;
                final deadline = DateTime.now().add(Duration(seconds: dc.expiresIn));
                while (!cancelled && DateTime.now().isBefore(deadline)) {
                  await Future<void>.delayed(Duration(seconds: intervalSec));
                  if (cancelled) return;
                  final token = await gh.pollDeviceAccessToken(dc.deviceCode);
                  if (token != null && token.isNotEmpty) {
                    setDialogState(() => statusText = '授权成功，正在加密保存并同步 Stars…');
                    await ref.read(authProvider.notifier).signInWithToken(
                          token,
                          method: 'device_flow',
                        );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('GitHub 设备码登录成功！')),
                      );
                    }
                    return;
                  }
                }
              } catch (e) {
                if (!cancelled && ctx.mounted) {
                  setDialogState(() => errorMsg = '$e');
                }
              }
            });
          }

          final palette = ctx.palette;
          return AlertDialog(
            title: const Text('GitHub 设备码登录'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (userCode != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
                    ),
                    child: SelectableText(
                      userCode!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: palette.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: userCode!));
                      HapticFeedback.mediumImpact();
                      final uri = Uri.tryParse(verificationUri ?? 'https://github.com/login/device');
                      if (uri != null) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.open_in_browser_rounded, size: 18),
                    label: const Text('复制并前往 GitHub 授权'),
                  ),
                  const SizedBox(height: 10),
                ] else if (errorMsg == null)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                Text(
                  errorMsg ?? statusText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: errorMsg != null ? palette.danger : palette.inkSecondary,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  cancelled = true;
                  Navigator.pop(ctx);
                },
                child: const Text('取消'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openPatLoginDialog() async {
    final ctrl = TextEditingController();
    var submitting = false;
    String? err;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('使用 Personal Access Token 登录'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '支持 Classic PAT（建议勾选 public_repo, read:user, user:follow）或 Fine-grained PAT。Token 将通过系统 Keystore 加密存储。',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: 'ghp_... 或 github_pat_...',
                  isDense: true,
                ),
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: TextStyle(fontSize: 12, color: ctx.palette.danger)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      setDialogState(() {
                        submitting = true;
                        err = null;
                      });
                      try {
                        await ref.read(authProvider.notifier).signInWithToken(
                              ctrl.text,
                              method: 'pat',
                            );
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (mounted) {
                          final scopes = ref.read(authProvider).scopes;
                          final scopeMsg = scopes.isEmpty
                              ? 'PAT 登录成功（Fine-grained Token）'
                              : 'PAT 登录成功 · 权限：${scopes.join(', ')}';
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(scopeMsg)));
                        }
                      } catch (e) {
                        setDialogState(() {
                          submitting = false;
                          err = '$e';
                        });
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('校验并登录'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRepoListSheet({
    required String title,
    required Future<List<RepoItem>> Function() loader,
    String emptyHint = '暂无内容',
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => FutureBuilder<List<RepoItem>>(
          future: loader(),
          builder: (ctx, snap) {
            final repos = snap.data ?? const [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                  child: Text(
                    '$title (${repos.length})',
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: snap.connectionState == ConnectionState.waiting
                      ? const Center(child: CircularProgressIndicator())
                      : repos.isEmpty
                          ? Center(child: Text(emptyHint))
                          : ListView.builder(
                              controller: scrollCtrl,
                              itemCount: repos.length,
                              itemBuilder: (_, idx) {
                                final r = repos[idx];
                                return ListTile(
                                  title: Text(r.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  subtitle: Text('${r.id} · ★ ${formatCompactNumber(r.stars)}'),
                                  trailing: const Icon(Icons.chevron_right_rounded),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    context.push('/repo', extra: r);
                                  },
                                );
                              },
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openCollectionsSheet() async {
    final db = ref.read(appDatabaseProvider);
    final collections = await db.listCollections();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: Text('本地收藏夹（独立于 GitHub Stars）', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            if (collections.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('暂未创建本地收藏夹，在任意项目详情页点击「收藏夹」即可新建'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: collections.length,
                  itemBuilder: (_, i) {
                    final col = collections[i];
                    return ListTile(
                      leading: const Icon(Icons.folder_rounded),
                      title: Text(col.name),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(ctx);
                        _openRepoListSheet(
                          title: '收藏夹 · ${col.name}',
                          loader: () async {
                            final ids = await db.getCollectionRepoIds(col.id);
                            return db.getCachedReposByIds(ids);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNotesSheet() async {
    final db = ref.read(appDatabaseProvider);
    final notes = await db.listNotes();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: Text('我的私密笔记 (${notes.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            if (notes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('还没有项目笔记，在详情页点击「笔记」记录灵感与踩坑'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: notes.length,
                  itemBuilder: (_, i) {
                    final n = notes[i];
                    return ListTile(
                      leading: const Icon(Icons.edit_note_rounded),
                      title: Text(n.repoId, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
                      subtitle: Text(n.content, maxLines: 2, overflow: TextOverflow.ellipsis),
                      onTap: () async {
                        final repo = await db.getCachedRepo(n.repoId);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (repo != null && mounted) {
                          context.push('/repo', extra: repo);
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final auth = ref.watch(authProvider);
    final rateLimit = ref.watch(rateLimitProvider);
    final starredCount = ref.watch(starredIdsProvider).length;
    final readLaterCount = ref.watch(readLaterIdsProvider).length;
    final interestAsync = ref.watch(interestProfileProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        actions: [
          IconButton(
            tooltip: '设置',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 32),
        children: [
          // GitHub Account Card + API Rate Limit Bar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: palette.accentSoft,
                        backgroundImage: auth.user?.avatarUrl.isNotEmpty == true
                            ? CachedNetworkImageProvider(auth.user!.avatarUrl)
                            : null,
                        child: auth.user == null
                            ? Icon(Icons.person_outline_rounded, color: palette.accent, size: 28)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.isLoggedIn ? auth.user!.name : '游客模式（免登录可刷静态池）',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: palette.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              auth.isLoggedIn
                                  ? '@${auth.user!.login} · ${auth.authMethod == 'device_flow' ? 'Device Flow' : 'PAT'} 已同步'
                                  : '登录 GitHub 解除 API 限流并同步真实 Star / Release 雷达',
                              style: TextStyle(fontSize: 12, color: palette.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (auth.isLoggedIn) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => ref.read(authProvider.notifier).syncStarsAndFollowing(),
                            icon: const Icon(Icons.sync_rounded, size: 16),
                            label: const Text('同步 Stars'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => ref.read(authProvider.notifier).signOut(),
                          child: const Text('退出'),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _openDeviceFlowDialog,
                            icon: const Icon(Icons.devices_rounded, size: 16),
                            label: const Text('设备码登录'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openPatLoginDialog,
                            icon: const Icon(Icons.key_rounded, size: 16),
                            label: const Text('PAT 令牌登录'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (rateLimit != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'GitHub API 剩余配额',
                          style: TextStyle(fontSize: 11.5, color: palette.inkMuted),
                        ),
                        const Spacer(),
                        Text(
                          '${rateLimit.remaining} / ${rateLimit.limit}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w700,
                            color: rateLimit.ratio < 0.15 ? palette.danger : palette.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    LinearProgressIndicator(
                      value: rateLimit.ratio,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick Entry Grid (Stars | Read Later | Collections | Notes | History)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.32,
                children: [
                  _QuickGridTile(
                    icon: Icons.star_rounded,
                    color: const Color(0xFFF59E0B),
                    label: 'GitHub Stars',
                    badge: '$starredCount',
                    onTap: () => _openRepoListSheet(
                      title: 'GitHub Stars',
                      emptyHint: '暂无已同步的 Star 仓库',
                      loader: () async {
                        final db = ref.read(appDatabaseProvider);
                        final ids = (await db.getStarredIds()).toList();
                        return db.getCachedReposByIds(ids);
                      },
                    ),
                  ),
                  _QuickGridTile(
                    icon: Icons.bookmark_rounded,
                    color: palette.accent,
                    label: '稍后阅读',
                    badge: '$readLaterCount',
                    onTap: () => _openRepoListSheet(
                      title: '稍后阅读',
                      emptyHint: '暂未加入稍后阅读项目',
                      loader: () async {
                        final db = ref.read(appDatabaseProvider);
                        final ids = await db.getReadLaterRepoIds();
                        return db.getCachedReposByIds(ids);
                      },
                    ),
                  ),
                  _QuickGridTile(
                    icon: Icons.offline_pin_rounded,
                    color: palette.success,
                    label: '离线 README',
                    onTap: () => _openRepoListSheet(
                      title: '已缓存离线 README',
                      emptyHint: '暂未离线缓存 README',
                      loader: () async {
                        final db = ref.read(appDatabaseProvider);
                        final rows = await db.listOfflineReadmes();
                        return db.getCachedReposByIds(rows.map((e) => e.repoId).toList());
                      },
                    ),
                  ),
                  _QuickGridTile(
                    icon: Icons.folder_copy_rounded,
                    color: Colors.indigo,
                    label: '本地收藏夹',
                    onTap: _openCollectionsSheet,
                  ),
                  _QuickGridTile(
                    icon: Icons.edit_note_rounded,
                    color: Colors.teal,
                    label: '我的笔记',
                    onTap: _openNotesSheet,
                  ),
                  _QuickGridTile(
                    icon: Icons.history_rounded,
                    color: palette.inkMuted,
                    label: '浏览历史',
                    onTap: () => _openRepoListSheet(
                      title: '最近浏览历史',
                      emptyHint: '暂无浏览记录',
                      loader: () async {
                        final db = ref.read(appDatabaseProvider);
                        final ids = await db.getRecentViewedRepoIds();
                        return db.getCachedReposByIds(ids);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Explainable Local Interest Profile (Expandable, transparent evidence, 1-tap remove/restore)
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.psychology_alt_rounded, color: palette.accent),
                  title: const Text('我的本地兴趣画像（透明可解释）', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    settings.trackingEnabled
                        ? '7 天半衰期衰减 · 全部存本机 SQLite，绝不上传'
                        : '已暂停行为采集（仅使用已有权重）',
                    style: TextStyle(fontSize: 11.5, color: palette.inkMuted),
                  ),
                  trailing: Icon(_profileExpanded ? Icons.expand_less : Icons.expand_more),
                  onTap: () => setState(() => _profileExpanded = !_profileExpanded),
                ),
                if (_profileExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: interestAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      ),
                      error: (e, _) => Text('加载画像失败：$e'),
                      data: (items) {
                        if (items.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              '暂无兴趣证据。Star、稍后读、收藏标签或深度阅读同类主题 ≥2 个项目后，这里会透明展示每条权重来源。',
                              style: TextStyle(fontSize: 12, color: palette.inkMuted),
                            ),
                          );
                        }
                        return Column(
                          children: items.take(12).map((ev) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: ev.isBlocked ? palette.chipBg.withValues(alpha: 0.5) : palette.chipBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '#${ev.topic}',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                decoration: ev.isBlocked ? TextDecoration.lineThrough : null,
                                                color: ev.isBlocked ? palette.inkMuted : palette.inkPrimary,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '权重 ${ev.weight.toStringAsFixed(1)} · ${ev.evidenceCount} 条证据',
                                              style: TextStyle(fontSize: 11, color: palette.inkMuted),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          ev.sourceRepos.isEmpty
                                              ? ev.summaryReason
                                              : '${ev.summaryReason}（${ev.sourceRepos.take(2).join(', ')}）',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 11, color: palette.inkSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final blocked = List<String>.from(settings.blockedInterestTopics);
                                      if (ev.isBlocked) {
                                        blocked.remove(ev.topic);
                                      } else if (!blocked.contains(ev.topic)) {
                                        blocked.add(ev.topic);
                                      }
                                      await ref
                                          .read(settingsProvider.notifier)
                                          .update((s) => s.copyWith(blockedInterestTopics: blocked));
                                      ref.invalidate(interestProfileProvider);
                                    },
                                    child: Text(ev.isBlocked ? '恢复' : '移除'),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Settings shortcut card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.palette_outlined, color: palette.accent),
                  title: const Text('主题外观与阅读设置'),
                  subtitle: Text('当前：${settings.appTheme.label} · 阅读器：${settings.readerTheme.label}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.auto_awesome_outlined, color: palette.accent),
                  title: const Text('AI 模型配置中心与预算'),
                  subtitle: Text('${settings.aiModel} · 今日已用 ${settings.aiUsedTokensToday} / ${settings.aiDailyTokenBudget} Tokens'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.dns_outlined, color: palette.accent),
                  title: const Text('网络加速、数据源与隐私控制'),
                  subtitle: Text(
                    settings.customFeedUrl.isNotEmpty
                        ? '自定义源：${settings.customFeedUrl}'
                        : '多源自动回退（GitHub Pages ↔ jsDelivr）',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickGridTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String? badge;
  final VoidCallback onTap;

  const _QuickGridTile({
    required this.icon,
    required this.color,
    required this.label,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color, size: 26),
              if (badge != null && badge != '0')
                Positioned(
                  top: -5,
                  right: -12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: palette.inkSecondary),
          ),
        ],
      ),
    );
  }
}
