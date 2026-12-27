// GitWan personal V1.1: local-only research archive. No credentials are stored here.
export const ARCHIVE_VERSION = 1;
export const PROMPT_VERSION = 'gitwan-v1.1-r1';
export type ArchiveKind = 'chat' | 'translation' | 'brief';
export type ArchiveStatus = 'streaming' | 'complete' | 'interrupted' | 'failed';
export type ChatMsg = { role: 'user' | 'assistant'; content: string };
export interface ArchiveEntry {
  version: number;
  id: string;
  repoId: string;
  kind: ArchiveKind;
  context: string;
  provider: string;
  model: string;
  promptVersion: string;
  createdAt: number;
  updatedAt: number;
  status: ArchiveStatus;
  messages: ChatMsg[];
  tokens?: number; // provider-reported or estimated; absent for existing streaming API
}
export function providerIdentity(baseUrl: string): string {
  try {
    const u = new URL(baseUrl.trim());
    if (u.protocol !== 'http:' && u.protocol !== 'https:') return '';
    return `${u.origin}${u.pathname.replace(/\/+$/, '').replace(/\/chat\/completions$/, '')}`;
  } catch { return ''; }
}
export function sameContext(a: ArchiveEntry, context: string, provider: string, model: string): boolean {
  return a.version === ARCHIVE_VERSION && a.promptVersion === PROMPT_VERSION &&
    !!provider && !!model && a.context === context && a.provider === provider && a.model === model;
}
export function findCached(entries: ArchiveEntry[], kind: ArchiveKind, context: string, provider: string,
  model: string, question: string): ArchiveEntry | undefined {
  return entries.find(a => a.kind === kind && a.status === 'complete' && sameContext(a, context, provider, model) &&
    a.messages.length === 2 && a.messages[0].role === 'user' && a.messages[0].content === question &&
    a.messages[1].role === 'assistant' && !!a.messages[1].content.trim());
}
export function createEntry(repoId: string, kind: ArchiveKind, context: string, provider: string,
  model: string, question: string): ArchiveEntry {
  const now = Date.now();
  return { version: ARCHIVE_VERSION, id: crypto.randomUUID(), repoId: repoId.toLowerCase(), kind,
    context, provider, model, promptVersion: PROMPT_VERSION, createdAt: now, updatedAt: now,
    status: 'streaming', messages: [{ role: 'user', content: question }, { role: 'assistant', content: '' }] };
}
export function archiveMarkdown(a: ArchiveEntry): string {
  const lines = [`# ${a.repoId} · AI 研究记录`, '', `- 模型：${a.model}`, `- 时间：${new Date(a.updatedAt).toISOString()}`,
    `- 状态：${a.status === 'streaming' ? 'interrupted' : a.status}`, ...(a.tokens == null ? [] : [`- Tokens：${a.tokens}`]), ''];
  for (const m of a.messages) lines.push(`## ${m.role === 'user' ? '问题' : 'AI 分析'}`, '', m.content || '（无正文）', '');
  return lines.join('\n');
}
export function appendNote(old: string, addition: string): string {
  const clean = addition.trim();
  if (!clean || old.includes(clean)) return old;
  return [old.trimEnd(), clean].filter(Boolean).join('\n\n---\n\n');
}
const DB_NAME = 'gitwan_ai_archive_v1';
const STORE = 'entries';
let pendingDb: Promise<IDBDatabase> | undefined;
function openDb(): Promise<IDBDatabase> {
  if (pendingDb) return pendingDb;
  pendingDb = new Promise<IDBDatabase>((resolve, reject) => {
    const req = indexedDB.open(DB_NAME, 1);
    req.onupgradeneeded = () => {
      const db = req.result;
      if (!db.objectStoreNames.contains(STORE)) {
        const store = db.createObjectStore(STORE, { keyPath: 'id' });
        store.createIndex('repoId', 'repoId');
      }
    };
    req.onerror = () => reject(req.error ?? new Error('无法打开本地 AI 归档'));
    req.onblocked = () => reject(new Error('AI 归档数据库被其他页面占用'));
    req.onsuccess = () => {
      const db = req.result;
      db.onversionchange = () => { db.close(); pendingDb = undefined; };
      resolve(db);
    };
  }).catch(e => { pendingDb = undefined; throw e; });
  return pendingDb;
}
export async function listArchive(repoId: string): Promise<ArchiveEntry[]> {
  const db = await openDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(STORE, 'readonly');
    const req = tx.objectStore(STORE).index('repoId').getAll(repoId.toLowerCase());
    req.onsuccess = () => resolve((req.result as ArchiveEntry[]).sort((a,b) => b.updatedAt - a.updatedAt));
    req.onerror = () => reject(req.error ?? new Error('读取 AI 归档失败'));
    tx.onabort = () => reject(tx.error ?? new Error('读取 AI 归档中止'));
  });
}
async function write(op: (store: IDBObjectStore) => void): Promise<void> {
  const db = await openDb();
  return new Promise((resolve, reject) => {
    const tx = db.transaction(STORE, 'readwrite');
    tx.oncomplete = () => resolve();
    tx.onabort = () => reject(tx.error ?? new Error('本地 AI 归档写入中止'));
    tx.onerror = () => reject(tx.error ?? new Error('本地 AI 归档写入失败'));
    try { op(tx.objectStore(STORE)); } catch(e) { tx.abort(); reject(e); }
  });
}
export function saveArchive(entry: ArchiveEntry): Promise<void> {
  const copy = structuredClone(entry);
  return write(store => { store.put(copy); });
}
export function deleteArchive(id: string): Promise<void> { return write(store => { store.delete(id); }); }
export function clearArchive(): Promise<void> { return write(store => { store.clear(); }); }
export function exportMarkdown(entry: ArchiveEntry): void {
  const url = URL.createObjectURL(new Blob([archiveMarkdown(entry)], { type: 'text/markdown;charset=utf-8' }));
  const a = document.createElement('a');
  a.href = url; a.download = `${entry.repoId.replace(/[^a-z0-9._-]/gi, '_')}-${entry.createdAt}.md`;
  document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(url), 1000);
}
