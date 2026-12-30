export function levenshtein(a: string, b: string): number {
  const m = a.length, n = b.length;
  if (!m) return n;
  if (!n) return m;
  const dp = Array.from({ length: m + 1 }, () => new Array<number>(n + 1).fill(0));
  for (let i = 0; i <= m; i++) dp[i][0] = i;
  for (let j = 0; j <= n; j++) dp[0][j] = j;
  for (let i = 1; i <= m; i++) {
    for (let j = 1; j <= n; j++) {
      const c = a[i - 1] === b[j - 1] ? 0 : 1;
      dp[i][j] = Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + c);
    }
  }
  return dp[m][n];
}

export function similarity(a: string, b: string): number {
  const x = a.toLowerCase().trim(), y = b.toLowerCase().trim();
  if (!x && !y) return 1;
  return 1 - levenshtein(x, y) / Math.max(x.length, y.length);
}

export function fuzzyIncludes(text: string, pattern: string, threshold = 0.7): boolean {
  const words = text.toLowerCase().split(/[^a-zа-я0-9]+/i).filter(Boolean);
  const p = pattern.toLowerCase();
  return words.some(w => similarity(w, p) >= threshold) || text.toLowerCase().includes(p);
}

export function detectNicheProfile(text: string): string {
  const t = text.toLowerCase();
  if (t.includes('пк14') || t.includes('пк-14') || t.includes('п14')) return '14';
  if (t.includes('профиль')) return 'профиль';
  if (t.includes('тенев')) return 'теневой';
  if (t.includes('пар')) return 'парящий';
  return 'simple';
}