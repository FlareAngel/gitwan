import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import ts from 'typescript';
const source = await readFile(new URL('../src/lib/aiArchive.ts', import.meta.url), 'utf8');
const compiled = ts.transpileModule(source,{compilerOptions:{module:ts.ModuleKind.ESNext,target:ts.ScriptTarget.ES2022}}).outputText;
const a = await import('data:text/javascript;base64,'+Buffer.from(compiled).toString('base64'));
const entry={...a.createEntry('Owner/Repo','chat','README','https://api.example.test/v1','model','架构'),status:'complete',messages:[{role:'user',content:'架构'},{role:'assistant',content:'核心模块'}]};
test('strict cache key and status',()=>{
  assert.equal(entry.repoId,'owner/repo');
  assert.equal(a.findCached([entry],'chat','README','https://api.example.test/v1','model','架构'),entry);
  for(const [kind,ctx,provider,model,prompt] of [['translation','README','https://api.example.test/v1','model','架构'],['chat','updated','https://api.example.test/v1','model','架构'],['chat','README','https://api.other.test/v1','model','架构'],['chat','README','https://api.example.test/v1','changed','架构'],['chat','README','https://api.example.test/v1','model','不同问题']]){
    assert.equal(a.findCached([entry],kind,ctx,provider,model,prompt),undefined);
  }
  for(const status of ['streaming','failed','interrupted'])assert.equal(a.findCached([{...entry,status}],'chat','README','https://api.example.test/v1','model','架构'),undefined);
  assert.equal(a.findCached([{...entry,messages:[...entry.messages,...entry.messages]}],'chat','README','https://api.example.test/v1','model','架构'),undefined);
});
test('exports markdown and appends, never overwrites notes',()=>{
  assert.match(a.archiveMarkdown(entry),/核心模块/);
  const note=a.appendNote('original',a.archiveMarkdown(entry));assert.match(note,/original/);assert.match(note,/核心模块/);
  assert.equal(a.appendNote(note,a.archiveMarkdown(entry)),note);
});
test('provider identity excludes credentials and query string',()=>{
  assert.equal(a.providerIdentity('https://user:secret@api.example.test/v1/chat/completions?key=abc'),'https://api.example.test/v1');
  assert.equal(a.providerIdentity('bad URL'),'');
});
