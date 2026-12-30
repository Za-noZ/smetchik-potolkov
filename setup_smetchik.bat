@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ================================================
echo   Сметчик натяжных потолков — полная настройка
echo ================================================
echo.

REM --- 1. Проверки ---
where node >nul 2>nul || (echo [X] Node.js не найден & pause & exit /b 1)
where git  >nul 2>nul || (echo [X] Git не найден & pause & exit /b 1)
where gh   >nul 2>nul || (echo [X] GitHub CLI не найден & pause & exit /b 1)
echo [OK] Node, Git, gh найдены.

REM --- 2. Авторизация GitHub ---
gh auth status >nul 2>nul
if errorlevel 1 (
    echo Требуется вход в GitHub...
    gh auth login --hostname github.com --git-protocol https --web
)
for /f "delims=" %%u in ('gh api user --jq .login') do set GH_USER=%%u
echo [OK] Пользователь: %GH_USER%

REM --- 3. Сгенерировать PowerShell-скрипт с файлами ---
set "PS1=%~dp0_write_smetchik_files.ps1"
> "%PS1%" echo $ErrorActionPreference = 'Stop'
>>"%PS1%" echo $enc = New-Object System.Text.UTF8Encoding($false)
>>"%PS1%" echo function Write-File($path, $content) {
>>"%PS1%" echo     $dir = Split-Path $path -Parent
>>"%PS1%" echo     if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir ^| Out-Null }
>>"%PS1%" echo     [IO.File]::WriteAllText((Join-Path (Get-Location) $path), $content, $enc)
>>"%PS1%" echo }
>>"%PS1%" echo Write-File '.gitignore' @'
>>"%PS1%" echo node_modules/
>>"%PS1%" echo .expo/
>>"%PS1%" echo dist/
>>"%PS1%" echo npm-debug.*
>>"%PS1%" echo *.jks
>>"%PS1%" echo *.p8
>>"%PS1%" echo *.p12
>>"%PS1%" echo *.key
>>"%PS1%" echo *.mobileprovision
>>"%PS1%" echo *.orig.*
>>"%PS1%" echo web-build/
>>"%PS1%" echo .DS_Store
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'app.json' @'
>>"%PS1%" echo {
>>"%PS1%" echo   "expo": {
>>"%PS1%" echo     "name": "Сметчик потолков",
>>"%PS1%" echo     "slug": "smetchik-potolkov",
>>"%PS1%" echo     "version": "1.0.0",
>>"%PS1%" echo     "orientation": "portrait",
>>"%PS1%" echo     "scheme": "smetchik",
>>"%PS1%" echo     "userInterfaceStyle": "light",
>>"%PS1%" echo     "android": {
>>"%PS1%" echo       "package": "com.example.smetchik",
>>"%PS1%" echo       "adaptiveIcon": { "backgroundColor": "#ffffff" }
>>"%PS1%" echo     },
>>"%PS1%" echo     "ios": { "bundleIdentifier": "com.example.smetchik" },
>>"%PS1%" echo     "plugins": ["expo-router", "expo-camera", "expo-image-picker"],
>>"%PS1%" echo     "experiments": { "typedRoutes": true }
>>"%PS1%" echo   }
>>"%PS1%" echo }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'eas.json' @'
>>"%PS1%" echo {
>>"%PS1%" echo   "cli": { "version": ">= 5.0.0" },
>>"%PS1%" echo   "build": {
>>"%PS1%" echo     "preview": { "android": { "buildType": "apk" } },
>>"%PS1%" echo     "production": { "android": { "buildType": "app-bundle" } }
>>"%PS1%" echo   }
>>"%PS1%" echo }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'lib/types.ts' @'
>>"%PS1%" echo export type BaguetteType = 'regular' ^| 'shadow' ^| 'floating';
>>"%PS1%" echo export type NicheAnchor = 'left-wall' ^| 'nearest-wall' ^| 'manual';
>>"%PS1%" echo export type NicheProfile = 'simple' ^| string;
>>"%PS1%" echo export interface Niche { anchor: NicheAnchor; anchorWallId?: string; offsetStart: number; length: number; lengthSource: 'drawing' ^| 'default'; profile: NicheProfile; profileSource: 'default' ^| 'drawing' ^| 'manual'; }
>>"%PS1%" echo export interface Wall { id: string; length: number; baguetteType: BaguetteType; hasCurtain: boolean; niche?: Niche; }
>>"%PS1%" echo export interface ExtraWork { id: string; title: string; quantity: number; price: number; }
>>"%PS1%" echo export interface Room { id: string; name: string; ceilingType: 'matte' ^| 'glossy' ^| 'satin'; walls: Wall[]; angles: number; extraWorks: ExtraWork[]; }
>>"%PS1%" echo export interface PhotoOverlay { id: string; kind: 'sofit' ^| 'chandelier' ^| 'curtain' ^| 'text' ^| 'niche' ^| 'other'; x: number; y: number; width?: number; height?: number; value?: string; confidence: number; }
>>"%PS1%" echo export interface Project { id: string; title: string; address: string; phone: string; clientName: string; createdAt: string; rooms: Room[]; photoUri?: string; overlays: PhotoOverlay[]; comment?: string; }
>>"%PS1%" echo export type ElementKind = 'baguette-regular' ^| 'baguette-shadow' ^| 'baguette-floating' ^| 'curtain' ^| 'niche' ^| 'sofit' ^| 'chandelier' ^| 'extra-work';
>>"%PS1%" echo export interface LearnedPattern { id: string; sourceType: 'symbol' ^| 'text'; pattern: string; elementKind: ElementKind; meta?: Record^<string, string ^| number^>; createdAt: string; }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'lib/fuzzy.ts' @'
>>"%PS1%" echo export function levenshtein(a: string, b: string): number { const m = a.length, n = b.length; if (!m) return n; if (!n) return m; const dp = Array.from({ length: m + 1 }, () => new Array^<number^>(n + 1).fill(0)); for (let i = 0; i ^<= m; i++) dp[i][0] = i; for (let j = 0; j ^<= n; j++) dp[0][j] = j; for (let i = 1; i ^<= m; i++) for (let j = 1; j ^<= n; j++) { const c = a[i-1] === b[j-1] ? 0 : 1; dp[i][j] = Math.min(dp[i-1][j]+1, dp[i][j-1]+1, dp[i-1][j-1]+c); } return dp[m][n]; }
>>"%PS1%" echo export function similarity(a: string, b: string): number { const x = a.toLowerCase().trim(), y = b.toLowerCase().trim(); if (!x ^&^& !y) return 1; return 1 - levenshtein(x, y) / Math.max(x.length, y.length); }
>>"%PS1%" echo export function fuzzyIncludes(text: string, pattern: string, threshold = 0.7): boolean { const words = text.toLowerCase().split(/[^a-zа-я0-9]+/i).filter(Boolean); const p = pattern.toLowerCase(); return words.some(w =^> similarity(w, p) ^>= threshold) ^|^| text.toLowerCase().includes(p); }
>>"%PS1%" echo export function detectNicheProfile(text: string): string { const t = text.toLowerCase(); if (t.includes('пк14') ^|^| t.includes('пк-14') ^|^| t.includes('п14')) return 'ПК14'; if (t.includes('профиль')) return 'профиль'; if (t.includes('тенев')) return 'теневой'; if (t.includes('пар')) return 'парящий'; return 'simple'; }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'lib/estimate.ts' @'
>>"%PS1%" echo import { Room, Wall } from './types';
>>"%PS1%" echo export interface EstimateLine { title: string; unit: string; quantity: number; price: number; total: number; }
>>"%PS1%" echo const PRICES = { ceilingPerSqm: 650, shadowBaguettePerM: 350, floatingBaguettePerM: 420, anglePrice: 150, nicheProfilePerM: 500 };
>>"%PS1%" echo export function calcWall(wall: Wall) { const total = wall.length; const niche = wall.hasCurtain ^&^& wall.niche ? wall.niche : null; let outsideLength = total; let insideLength = 0; if (niche) { const start = Math.max(0, Math.min(niche.offsetStart, total)); const end = Math.max(start, Math.min(niche.offsetStart + niche.length, total)); insideLength = end - start; outsideLength = total - insideLength; } let shadowM = 0; let floatingM = 0; if (wall.baguetteType === 'shadow') shadowM = outsideLength; else if (wall.baguetteType === 'floating') floatingM = outsideLength; const nicheProfile = niche ^&^& niche.profile !== 'simple' ? { title: 'Профиль ниши: ' + niche.profile, length: insideLength } : null; return { total, insideNiche: insideLength, outsideNiche: outsideLength, galtelOutside: outsideLength, shadowM, floatingM, baseBaguetteM: total, rubberM: total, nicheProfile }; }
>>"%PS1%" echo export function calcRoomEstimate(room: Room): EstimateLine[] { const lines: EstimateLine[] = []; const perimeter = room.walls.reduce((s, w) =^> s + w.length, 0); const area = perimeter * 2.5; lines.push({ title: 'Полотно (' + room.ceilingType + ')', unit: 'м²', quantity: area, price: PRICES.ceilingPerSqm, total: area * PRICES.ceilingPerSqm }); let shadowM = 0, floatingM = 0; const profileLines: EstimateLine[] = []; for (const w of room.walls) { const c = calcWall(w); if (w.baguetteType === 'shadow') shadowM += c.shadowM; else if (w.baguetteType === 'floating') floatingM += c.floatingM; if (c.nicheProfile) profileLines.push({ title: c.nicheProfile.title, unit: 'м', quantity: c.nicheProfile.length, price: PRICES.nicheProfilePerM, total: c.nicheProfile.length * PRICES.nicheProfilePerM }); } if (shadowM ^> 0) lines.push({ title: 'Багет теневой (монтаж)', unit: 'м', quantity: shadowM, price: PRICES.shadowBaguettePerM, total: shadowM * PRICES.shadowBaguettePerM }); if (floatingM ^> 0) lines.push({ title: 'Багет парящий (монтаж)', unit: 'м', quantity: floatingM, price: PRICES.floatingBaguettePerM, total: floatingM * PRICES.floatingBaguettePerM }); lines.push(...profileLines); if (room.angles ^> 0) lines.push({ title: 'Углы (стыки)', unit: 'шт', quantity: room.angles, price: PRICES.anglePrice, total: room.angles * PRICES.anglePrice }); for (const e of room.extraWorks) lines.push({ title: 'Доп. услуга: ' + e.title, unit: 'шт', quantity: e.quantity, price: e.price, total: e.quantity * e.price }); return lines; }
>>"%PS1%" echo export function calcProjectEstimate(rooms: Room[]): EstimateLine[] { return rooms.flatMap(calcRoomEstimate); }
>>"%PS1%" echo export function calcTotal(lines: EstimateLine[]): number { return lines.reduce((s, l) =^> s + l.total, 0); }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'lib/learning.ts' @'
>>"%PS1%" echo import * as SQLite from 'expo-sqlite';
>>"%PS1%" echo import { LearnedPattern, ElementKind } from './types';
>>"%PS1%" echo const db = SQLite.openDatabaseSync('smetchik.db');
>>"%PS1%" echo export function initLearningTable() { db.execSync('CREATE TABLE IF NOT EXISTS learned_patterns (id TEXT PRIMARY KEY NOT NULL, source_type TEXT NOT NULL, pattern TEXT NOT NULL, element_kind TEXT NOT NULL, meta TEXT, created_at TEXT NOT NULL);'); }
>>"%PS1%" echo export function addLearnedPattern(p: Omit^<LearnedPattern, 'id' ^| 'createdAt'^>) { const id = String(Date.now()); const createdAt = new Date().toISOString(); db.runSync('INSERT INTO learned_patterns (id, source_type, pattern, element_kind, meta, created_at) VALUES (?,?,?,?,?,?)', id, p.sourceType, p.pattern, p.elementKind, p.meta ? JSON.stringify(p.meta) : null, createdAt); return { ...p, id, createdAt } as LearnedPattern; }
>>"%PS1%" echo export function listLearnedPatterns(): LearnedPattern[] { const rows = db.getAllSync^<any^>('SELECT * FROM learned_patterns ORDER BY created_at DESC'); return rows.map(r =^> ({ id: r.id, sourceType: r.source_type, pattern: r.pattern, elementKind: r.element_kind as ElementKind, meta: r.meta ? JSON.parse(r.meta) : undefined, createdAt: r.created_at })); }
>>"%PS1%" echo export function removeLearnedPattern(id: string) { db.runSync('DELETE FROM learned_patterns WHERE id = ?', id); }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'lib/mock.ts' @'
>>"%PS1%" echo import { Project } from './types';
>>"%PS1%" echo export const mockProjects: Project[] = [{ id: '1', title: 'Квартира на Ленина 15', address: 'ул. Ленина, 15, кв. 42', phone: '+7 900 123-45-67', clientName: 'Иван Петров', createdAt: new Date().toISOString(), photoUri: 'https://placehold.co/800x600/png', overlays: [{ id: 'o1', kind: 'sofit', x: 0.2, y: 0.3, confidence: 0.95, value: '4' }, { id: 'o2', kind: 'chandelier', x: 0.5, y: 0.5, confidence: 0.9, value: '1' }, { id: 'o3', kind: 'curtain', x: 0.8, y: 0.2, confidence: 0.8, value: '3.2' }], rooms: [{ id: 'r1', name: 'Гостиная', ceilingType: 'matte', angles: 4, extraWorks: [], walls: [{ id: 'w1', length: 4, baguetteType: 'shadow', hasCurtain: true, niche: { anchor: 'left-wall', offsetStart: 0, length: 4, lengthSource: 'default', profile: 'simple', profileSource: 'default' } }, { id: 'w2', length: 3, baguetteType: 'regular', hasCurtain: false }, { id: 'w3', length: 4, baguetteType: 'floating', hasCurtain: false }, { id: 'w4', length: 3, baguetteType: 'regular', hasCurtain: false }] }] }];
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'store/projectStore.ts' @'
>>"%PS1%" echo import { create } from 'zustand';
>>"%PS1%" echo import { Project, Room, PhotoOverlay } from '../lib/types';
>>"%PS1%" echo import { mockProjects } from '../lib/mock';
>>"%PS1%" echo interface ProjectState { projects: Project[]; currentProject: Project ^| null; selectProject: (id: string) =^> void; clearCurrent: () =^> void; updateOverlay: (overlayId: string, patch: Partial^<PhotoOverlay^>) =^> void; updateRoom: (roomId: string, patch: Partial^<Room^>) =^> void; }
>>"%PS1%" echo export const useProjectStore = create^<ProjectState^>((set, get) =^> ({ projects: mockProjects, currentProject: null, selectProject: (id) =^> { const p = get().projects.find(x =^> x.id === id) ^|^| null; set({ currentProject: p }); }, clearCurrent: () =^> set({ currentProject: null }), updateOverlay: (overlayId, patch) =^> { const cur = get().currentProject; if (!cur) return; set({ currentProject: { ...cur, overlays: cur.overlays.map(o =^> o.id === overlayId ? { ...o, ...patch } : o) } }); }, updateRoom: (roomId, patch) =^> { const cur = get().currentProject; if (!cur) return; set({ currentProject: { ...cur, rooms: cur.rooms.map(r =^> r.id === roomId ? { ...r, ...patch } : r) } }); } }));
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'app/_layout.tsx' @'
>>"%PS1%" echo import { Stack } from 'expo-router';
>>"%PS1%" echo export default function RootLayout() { return (^<Stack^>^<Stack.Screen name="index" options={{ title: 'Проекты' }} /^>^<Stack.Screen name="check/[id]" options={{ title: 'Проверка фото' }} /^>^<Stack.Screen name="estimate/[id]" options={{ title: 'Смета' }} /^>^<Stack.Screen name="learning" options={{ title: 'Обозначения' }} /^>^</Stack^>); }
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'app/index.tsx' @'
>>"%PS1%" echo import { View, Text, FlatList, Pressable, StyleSheet } from 'react-native';
>>"%PS1%" echo import { useRouter } from 'expo-router';
>>"%PS1%" echo import { useProjectStore } from '../store/projectStore';
>>"%PS1%" echo export default function ProjectsScreen() { const router = useRouter(); const projects = useProjectStore(s =^> s.projects); const selectProject = useProjectStore(s =^> s.selectProject); return (^<View style={styles.container}^>^<FlatList data={projects} keyExtractor={p =^> p.id} renderItem={({ item }) =^> (^<Pressable style={styles.card} onPress={() =^> { selectProject(item.id); router.push('/check/' + item.id); }}^>^<Text style={styles.title}^{item.title}^</Text^>^<Text style={styles.subtitle}^{item.address}^</Text^>^<Text style={styles.meta}^{item.clientName} · {item.phone}^</Text^>^</Pressable^>)} /^>^<Pressable style={styles.btn} onPress={() =^> router.push('/learning')}^>^<Text style={styles.btnText}^>Обозначения^</Text^>^</Pressable^>^</View^>); }
>>"%PS1%" echo const styles = StyleSheet.create({ container: { flex: 1, padding: 16, backgroundColor: '#f5f5f5' }, card: { backgroundColor: '#fff', borderRadius: 12, padding: 16, marginBottom: 12 }, title: { fontSize: 18, fontWeight: '600' }, subtitle: { fontSize: 14, color: '#555', marginTop: 4 }, meta: { fontSize: 12, color: '#888', marginTop: 4 }, btn: { backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center', marginTop: 8 }, btnText: { color: '#fff', fontWeight: '600' } });
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'app/check/[id].tsx' @'
>>"%PS1%" echo import { View, Text, Image, StyleSheet, Pressable, TextInput, Modal } from 'react-native';
>>"%PS1%" echo import { useLocalSearchParams, useRouter } from 'expo-router';
>>"%PS1%" echo import { useState } from 'react';
>>"%PS1%" echo import Svg, { Rect } from 'react-native-svg';
>>"%PS1%" echo import { useProjectStore } from '../../store/projectStore';
>>"%PS1%" echo export default function CheckScreen() { const { id } = useLocalSearchParams^<{ id: string }^>(); const router = useRouter(); const project = useProjectStore(s =^> s.currentProject); const updateOverlay = useProjectStore(s =^> s.updateOverlay); const [editingId, setEditingId] = useState^<string ^| null^>(null); const [draft, setDraft] = useState(''); if (!project) return ^<Text style={{ padding: 20 }}^>Проект не выбран^</Text^>; const hasRed = project.overlays.some(o =^> o.confidence ^< 0.6); return (^<View style={styles.container}^>^<View style={styles.imageWrap}^>^<Image source={{ uri: project.photoUri }} style={styles.image} resizeMode="contain" /^>^<Svg style={StyleSheet.absoluteFill} viewBox="0 0 100 100" preserveAspectRatio="none"^>{project.overlays.map(o =^> { const color = o.confidence ^< 0.6 ? '#e53935' : o.confidence ^< 0.85 ? '#fbc02d' : '#43a047'; return ^<Rect key={o.id} x={o.x * 100 - 6} y={o.y * 100 - 3} width={12} height={6} rx={1} fill={color} opacity={0.75} /^>; })}^</Svg^>{project.overlays.map(o =^> (^<Pressable key={o.id} style={[styles.hit, { left: (o.x * 100) + '%', top: (o.y * 100) + '%' }]} onPress={() =^> { setEditingId(o.id); setDraft(o.value ^|^| ''); }} /^>))}^</View^>^<View style={styles.row}^>^<Pressable style={styles.btn} onPress={() =^> router.push('/estimate/' + id)} disabled={hasRed}^>^<Text style={[styles.btnText, hasRed ^&^& { opacity: 0.4 }]}^>Далее^</Text^>^</Pressable^>^</View^>^<Modal visible={!!editingId} transparent animationType="slide"^>^<View style={styles.modalBackdrop}^>^<View style={styles.modal}^>^<Text style={styles.modalTitle}^>Значение^</Text^>^<TextInput style={styles.input} value={draft} onChangeText={setDraft} keyboardType="numeric" /^>^<View style={styles.modalRow}^>^<Pressable style={styles.modalBtn} onPress={() =^> { if (editingId) updateOverlay(editingId, { value: draft, confidence: 1 }); setEditingId(null); }}^>^<Text^>Сохранить^</Text^>^</Pressable^>^<Pressable style={styles.modalBtn} onPress={() =^> setEditingId(null)}^>^<Text^>Отмена^</Text^>^</Pressable^>^</View^>^</View^>^</View^>^</Modal^>^</View^>); }
>>"%PS1%" echo const styles = StyleSheet.create({ container: { flex: 1, backgroundColor: '#000' }, imageWrap: { flex: 1, position: 'relative' }, image: { width: '100%', height: '100%' }, hit: { position: 'absolute', width: 40, height: 40, marginLeft: -20, marginTop: -20 }, row: { padding: 16, backgroundColor: '#fff' }, btn: { backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center' }, btnText: { color: '#fff', fontWeight: '600' }, modalBackdrop: { flex: 1, justifyContent: 'flex-end', backgroundColor: 'rgba(0,0,0,0.4)' }, modal: { backgroundColor: '#fff', padding: 20, borderTopLeftRadius: 16, borderTopRightRadius: 16 }, modalTitle: { fontSize: 16, fontWeight: '600', marginBottom: 8 }, input: { borderWidth: 1, borderColor: '#ccc', borderRadius: 8, padding: 12, fontSize: 18 }, modalRow: { flexDirection: 'row', justifyContent: 'flex-end', marginTop: 12, gap: 12 }, modalBtn: { padding: 10, borderRadius: 8, backgroundColor: '#eee' } });
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'app/estimate/[id].tsx' @'
>>"%PS1%" echo import { View, Text, FlatList, StyleSheet, Pressable } from 'react-native';
>>"%PS1%" echo import { useLocalSearchParams } from 'expo-router';
>>"%PS1%" echo import { useProjectStore } from '../../store/projectStore';
>>"%PS1%" echo import { calcProjectEstimate, calcTotal } from '../../lib/estimate';
>>"%PS1%" echo export default function EstimateScreen() { const { id } = useLocalSearchParams^<{ id: string }^>(); const project = useProjectStore(s =^> s.currentProject); if (!project) return ^<Text style={{ padding: 20 }}^>Проект не выбран^</Text^>; const lines = calcProjectEstimate(project.rooms); const total = calcTotal(lines); return (^<View style={styles.container}^>^<FlatList data={lines} keyExtractor={(_, i) =^> String(i)} renderItem={({ item }) =^> (^<View style={styles.row}^>^<Text style={styles.title}^{item.title}^</Text^>^<Text style={styles.qty}^{item.quantity.toFixed(1)} {item.unit} × {item.price} ₽^</Text^>^<Text style={styles.total}^{item.total.toFixed(0)} ₽^</Text^>^</View^>)} /^>^<View style={styles.footer}^>^<Text style={styles.grandTotal}^>Итого: {total.toFixed(0)} ₽^</Text^>^<Pressable style={styles.btn}^>^<Text style={styles.btnText}^>Отправить^</Text^>^</Pressable^>^</View^>^</View^>); }
>>"%PS1%" echo const styles = StyleSheet.create({ container: { flex: 1, backgroundColor: '#f5f5f5' }, row: { backgroundColor: '#fff', padding: 14, borderBottomWidth: 1, borderBottomColor: '#eee' }, title: { fontSize: 15, fontWeight: '600' }, qty: { fontSize: 13, color: '#555', marginTop: 2 }, total: { fontSize: 14, fontWeight: '700', marginTop: 4 }, footer: { padding: 16, backgroundColor: '#fff', borderTopWidth: 1, borderTopColor: '#eee' }, grandTotal: { fontSize: 18, fontWeight: '700', marginBottom: 8 }, btn: { backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center' }, btnText: { color: '#fff', fontWeight: '600' } });
>>"%PS1%" echo '@
>>"%PS1%" echo Write-File 'app/learning.tsx' @'
>>"%PS1%" echo import { View, Text, FlatList, Pressable, TextInput, StyleSheet } from 'react-native';
>>"%PS1%" echo import { useState, useEffect } from 'react';
>>"%PS1%" echo import { listLearnedPatterns, addLearnedPattern, removeLearnedPattern, initLearningTable } from '../lib/learning';
>>"%PS1%" echo import { LearnedPattern, ElementKind } from '../lib/types';
>>"%PS1%" echo const ELEMENTS = [ { kind: 'baguette-regular', label: 'Багет обычный' }, { kind: 'baguette-shadow', label: 'Багет теневой' }, { kind: 'baguette-floating', label: 'Багет парящий' }, { kind: 'curtain', label: 'Гардина' }, { kind: 'niche', label: 'Ниша' }, { kind: 'sofit', label: 'Софит' }, { kind: 'chandelier', label: 'Люстра' }, { kind: 'extra-work', label: 'Доп. услуга' } ];
>>"%PS1%" echo export default function LearningScreen() { const [pattern, setPattern] = useState(''); const [kind, setKind] = useState('baguette-regular'); const [items, setItems] = useState([]); const reload = () =^> setItems(listLearnedPatterns()); useEffect(() =^> { initLearningTable(); reload(); }, []); return (^<View style={styles.container}^>^<Text style={styles.title}^>Обучить обозначению^</Text^>^<TextInput style={styles.input} placeholder="Слово или фраза с чертежа" value={pattern} onChangeText={setPattern} /^>^<View style={styles.row}^>{ELEMENTS.map(e =^> (^<Pressable key={e.kind} style={[styles.chip, kind === e.kind ^&^& styles.chipActive]} onPress={() =^> setKind(e.kind)}^>^<Text^>{e.label}^</Text^>^</Pressable^>))}^</View^>^<Pressable style={styles.btn} onPress={() =^> { if (!pattern.trim()) return; addLearnedPattern({ sourceType: 'text', pattern: pattern.trim(), elementKind: kind }); setPattern(''); reload(); }}^>^<Text style={styles.btnText}^>Сохранить^</Text^>^</Pressable^>^<FlatList data={items} keyExtractor={i =^> i.id} renderItem={({ item }) =^> (^<View style={styles.item}^>^<Text style={styles.itemTitle}^{item.pattern}^</Text^>^<Text style={styles.itemMeta}^{ELEMENTS.find(e =^> e.kind === item.elementKind)?.label}^</Text^>^<Pressable onPress={() =^> { removeLearnedPattern(item.id); reload(); }}^>^<Text style={styles.remove}^>Удалить^</Text^>^</Pressable^>^</View^>)} /^>^</View^>); }
>>"%PS1%" echo const styles = StyleSheet.create({ container: { flex: 1, padding: 16, backgroundColor: '#f5f5f5' }, title: { fontSize: 18, fontWeight: '600', marginBottom: 8 }, input: { backgroundColor: '#fff', borderRadius: 8, padding: 12, borderWidth: 1, borderColor: '#ddd' }, row: { flexDirection: 'row', flexWrap: 'wrap', marginTop: 12, gap: 8 }, chip: { paddingHorizontal: 12, paddingVertical: 6, borderRadius: 16, backgroundColor: '#fff', borderWidth: 1, borderColor: '#ddd' }, chipActive: { backgroundColor: '#1e88e5', borderColor: '#1e88e5' }, btn: { marginTop: 12, backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center' }, btnText: { color: '#fff', fontWeight: '600' }, item: { backgroundColor: '#fff', padding: 12, borderRadius: 8, marginTop: 8 }, itemTitle: { fontSize: 15, fontWeight: '600' }, itemMeta: { fontSize: 12, color: '#555' }, remove: { color: '#e53935', marginTop: 4 } });
>>"%PS1%" echo '@

REM --- 4. Запуск PowerShell-скрипта ---
echo Запись файлов проекта...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
if errorlevel 1 (
    echo [X] Ошибка записи файлов.
    pause & exit /b 1
)
echo [OK] Файлы записаны.

REM --- 5. Git init / commit ---
if not exist ".git" (
    git init
    git branch -M main
)
git config user.email >nul 2>nul || git config user.email "local-builder@users.noreply.github.com"
git config user.name  >nul 2>nul || git config user.name  "Local Builder"
git config core.autocrlf input
git add .
git commit -m "Initial commit" >nul 2>nul
git branch -M main

REM --- 6. Создать репозиторий и push ---
set "REPO_NAME=smetchik-potolkov"
gh repo view %GH_USER%/%REPO_NAME% >nul 2>nul
if errorlevel 1 (
    echo Создание репозитория %REPO_NAME%...
    gh repo create %REPO_NAME% --public --source=. --push || (
        echo [X] Не удалось создать/отправить репозиторий. & pause & exit /b 1
    )
) else (
    echo Репозиторий уже есть. Отправка кода...
    git remote remove origin >nul 2>nul
    git remote add origin https://github.com/%GH_USER%/%REPO_NAME%.git
    git push -u origin main --force || (
        echo [X] Push не удался. & pause & exit /b 1
    )
)
echo.
echo ================================================
echo  ГОТОВО!
echo  Репозиторий: https://github.com/%GH_USER%/%REPO_NAME%
echo ================================================
echo.
pause