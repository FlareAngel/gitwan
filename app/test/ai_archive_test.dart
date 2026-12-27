import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gitwan/data/db/app_database.dart';
import 'package:gitwan/domain/models/ai_archive.dart';

AiArchiveEntry sample(String repo) => AiArchiveEntry.start(repoId:repo,kind:'chat',context:'README',provider:'https://api.example.test/v1',model:'model',question:'架构').change(
  status:'complete',messages:[{'role':'user','content':'架构'},{'role':'assistant','content':'核心模块'}]);

void main(){
  test('strict cache identity, no partial cache reuse, markdown and note append',(){
    final a=sample('Org/One');
    expect(a.repoId,'org/one');
    expect(a.reusable('chat','README','https://api.example.test/v1','model','架构'),isTrue);
    expect(a.reusable('chat','changed','https://api.example.test/v1','model','架构'),isFalse);
    expect(a.reusable('chat','README','https://api.example.test/v1','other','架构'),isFalse);
    expect(a.change(status:'interrupted').reusable('chat','README','https://api.example.test/v1','model','架构'),isFalse);
    expect(a.toMarkdown(),contains('核心模块'));
    expect(appendAiNote('old','new'),contains('old'));
    expect(appendAiNote('old\nnew','new'),'old\nnew');
    expect(aiProviderIdentity('https://name:secret@api.example.test/v1/?secret=123'),'https://api.example.test/v1');
  });
  test('SQLite archive isolates repositories, preserves notes and clears',() async {
    final db=AppDatabase(NativeDatabase.memory());
    try{
      final a=sample('org/one');final b=sample('org/two');
      await db.saveAiArchive(a);await db.saveAiArchive(b);
      expect((await db.listAiArchive('ORG/ONE')).single.id,a.id);
      await db.saveNote('org/one','existing');await db.appendAiArchiveNote('org/one',a.toMarkdown());
      expect((await db.getNote('org/one'))!.content,contains('existing'));
      await db.deleteAiArchive(a.id);expect(await db.listAiArchive('org/one'),isEmpty);
      expect(await db.listAiArchive('org/two'),hasLength(1));
      await db.clearAllLocalData();expect(await db.listAiArchive('org/two'),isEmpty);
    }finally{await db.close();}
  });
  test('schema v1 to v2 preserves existing user notes and creates archive',() async {
    final dir=await Directory.systemTemp.createTemp('gitwan-migration-');
    final file=File('${dir.path}/test.sqlite');
    try{
      final first=AppDatabase(NativeDatabase(file));
      await first.saveNote('org/one','v1 note');
      await first.customStatement('DROP TABLE ai_archive');
      await first.customStatement('PRAGMA user_version = 1');
      await first.close();
      final next=AppDatabase(NativeDatabase(file));
      try{
        expect((await next.getNote('org/one'))?.content,'v1 note');
        final a=sample('org/one');await next.saveAiArchive(a);
        expect((await next.listAiArchive('org/one')).single.id,a.id);
      }finally{await next.close();}
    }finally{await dir.delete(recursive:true);}
  });
}
