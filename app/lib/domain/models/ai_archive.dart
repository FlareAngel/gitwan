import 'dart:math';

const aiArchiveVersion = 1;
const aiPromptVersion = 'gitwan-v1.1-r1';

String aiProviderIdentity(String baseUrl) {
  final u = Uri.tryParse(baseUrl.trim());
  if (u == null || !u.hasAuthority || (u.scheme != 'http' && u.scheme != 'https')) return '';
  return '${u.origin}${u.path.replaceFirst(RegExp(r'/+$'), '').replaceFirst(RegExp(r'/chat/completions$'), '')}';
}

class AiArchiveEntry {
  final int version;
  final String id, repoId, kind, context, provider, model, promptVersion, status;
  final int createdAt, updatedAt;
  final List<Map<String, String>> messages;
  final int? tokens;

  const AiArchiveEntry({required this.version, required this.id, required this.repoId,
    required this.kind, required this.context, required this.provider, required this.model,
    required this.promptVersion, required this.createdAt, required this.updatedAt,
    required this.status, required this.messages, this.tokens});

  factory AiArchiveEntry.start({required String repoId, required String kind, required String context,
    required String provider, required String model, required String question}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final random = Random.secure();
    final suffix = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    return AiArchiveEntry(version: aiArchiveVersion, id: '$now-$suffix', repoId: repoId.toLowerCase(), kind: kind,
      context: context, provider: provider, model: model, promptVersion: aiPromptVersion,
      createdAt: now, updatedAt: now, status: 'streaming',
      messages: [{'role':'user','content':question},{'role':'assistant','content':''}]);
  }

  AiArchiveEntry change({String? status, List<Map<String,String>>? messages, int? tokens}) => AiArchiveEntry(
    version: version, id: id, repoId: repoId, kind: kind, context: context, provider: provider,
    model: model, promptVersion: promptVersion, createdAt: createdAt,
    updatedAt: DateTime.now().millisecondsSinceEpoch, status: status ?? this.status,
    messages: messages ?? this.messages, tokens: tokens ?? this.tokens);

  bool matches(String slice, String p, String m) => version == aiArchiveVersion &&
    promptVersion == aiPromptVersion && p.isNotEmpty && m.isNotEmpty && context == slice && provider == p && model == m;

  bool reusable(String k, String slice, String p, String m, String question) => kind == k && status == 'complete' &&
    matches(slice, p, m) && messages.length == 2 && messages.first['role'] == 'user' &&
    messages.first['content'] == question && messages.last['role'] == 'assistant' &&
    (messages.last['content'] ?? '').trim().isNotEmpty;

  factory AiArchiveEntry.fromJson(Map<String,dynamic> j) => AiArchiveEntry(
    version: j['version'] as int, id: j['id'] as String, repoId: j['repoId'] as String, kind: j['kind'] as String,
    context: j['context'] as String, provider: j['provider'] as String, model: j['model'] as String,
    promptVersion: j['promptVersion'] as String, createdAt: j['createdAt'] as int, updatedAt: j['updatedAt'] as int,
    status: j['status'] as String, messages: (j['messages'] as List).map((e) => Map<String,String>.from(e as Map)).toList(),
    tokens: j['tokens'] as int?);

  Map<String,dynamic> toJson() => {'version':version,'id':id,'repoId':repoId,'kind':kind,'context':context,
    'provider':provider,'model':model,'promptVersion':promptVersion,'createdAt':createdAt,'updatedAt':updatedAt,
    'status':status,'messages':messages,if(tokens!=null)'tokens':tokens};

  String toMarkdown() {
    final out = StringBuffer('# $repoId · AI 研究记录\n\n')
      ..writeln('- 模型：$model')
      ..writeln('- 时间：${DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc:true).toIso8601String()}')
      ..writeln('- 状态：${status == 'streaming' ? 'interrupted' : status}');
    if (tokens != null) out.writeln('- Tokens：$tokens');
    for (final msg in messages) {
      out.writeln('\n## ${msg['role'] == 'user' ? '问题' : 'AI 分析'}\n');
      out.writeln((msg['content'] ?? '').isEmpty ? '（无正文）' : msg['content']);
    }
    return out.toString();
  }
}

String appendAiNote(String old, String addition) {
  final clean = addition.trim();
  if (clean.isEmpty || old.contains(clean)) return old;
  return [old.trimRight(), clean].where((s) => s.isNotEmpty).join('\n\n---\n\n');
}
