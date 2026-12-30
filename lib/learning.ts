import * as SQLite from 'expo-sqlite';
import { LearnedPattern, ElementKind } from './types';

const db = SQLite.openDatabaseSync('smetchik.db');

export function initLearningTable() {
  db.execSync(`
    CREATE TABLE IF NOT EXISTS learned_patterns (
      id TEXT PRIMARY KEY NOT NULL,
      source_type TEXT NOT NULL,
      pattern TEXT NOT NULL,
      element_kind TEXT NOT NULL,
      meta TEXT,
      created_at TEXT NOT NULL
    );
  `);
}

export function addLearnedPattern(p: Omit<LearnedPattern, 'id' | 'createdAt'>) {
  const id = String(Date.now());
  const createdAt = new Date().toISOString();
  db.runSync(
    'INSERT INTO learned_patterns (id, source_type, pattern, element_kind, meta, created_at) VALUES (?,?,?,?,?,?)',
    id, p.sourceType, p.pattern, p.elementKind,
    p.meta ? JSON.stringify(p.meta) : null, createdAt
  );
  return { ...p, id, createdAt } as LearnedPattern;
}

export function listLearnedPatterns(): LearnedPattern[] {
  const rows = db.getAllSync<any>('SELECT * FROM learned_patterns ORDER BY created_at DESC');
  return rows.map(r => ({
    id: r.id, sourceType: r.source_type, pattern: r.pattern,
    elementKind: r.element_kind as ElementKind,
    meta: r.meta ? JSON.parse(r.meta) : undefined,
    createdAt: r.created_at,
  }));
}

export function removeLearnedPattern(id: string) {
  db.runSync('DELETE FROM learned_patterns WHERE id = ?', id);
}