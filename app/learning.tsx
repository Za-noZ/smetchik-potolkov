import { View, Text, FlatList, Pressable, TextInput, StyleSheet } from 'react-native';
import { useState, useEffect } from 'react';
import { listLearnedPatterns, addLearnedPattern, removeLearnedPattern, initLearningTable } from '../lib/learning';
import { LearnedPattern, ElementKind } from '../lib/types';

const ELEMENTS: { kind: ElementKind; label: string }[] = [
  { kind: 'baguette-regular', label: 'Багет обычный' },
  { kind: 'baguette-shadow', label: 'Багет теневой' },
  { kind: 'baguette-floating', label: 'Багет парящий' },
  { kind: 'curtain', label: 'Гардина' },
  { kind: 'niche', label: 'Ниша' },
  { kind: 'sofit', label: 'Софит' },
  { kind: 'chandelier', label: 'Люстра' },
  { kind: 'extra-work', label: 'Доп. услуга' },
];

export default function LearningScreen() {
  const [pattern, setPattern] = useState('');
  const [kind, setKind] = useState<ElementKind>('baguette-regular');
  const [items, setItems] = useState<LearnedPattern[]>([]);

  const reload = () => setItems(listLearnedPatterns());
  useEffect(() => { initLearningTable(); reload(); }, []);

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Обучить обозначению</Text>
      <TextInput
        style={styles.input}
        placeholder="Слово или фраза с чертежа"
        value={pattern}
        onChangeText={setPattern}
      />
      <View style={styles.row}>
        {ELEMENTS.map(e => (
          <Pressable
            key={e.kind}
            style={[styles.chip, kind === e.kind && styles.chipActive]}
            onPress={() => setKind(e.kind)}
          >
            <Text>{e.label}</Text>
          </Pressable>
        ))}
      </View>
      <Pressable
        style={styles.btn}
        onPress={() => {
          if (!pattern.trim()) return;
          addLearnedPattern({ sourceType: 'text', pattern: pattern.trim(), elementKind: kind });
          setPattern('');
          reload();
        }}
      >
        <Text style={styles.btnText}>Сохранить</Text>
      </Pressable>

      <FlatList
        data={items}
        keyExtractor={i => i.id}
        renderItem={({ item }) => (
          <View style={styles.item}>
            <Text style={styles.itemTitle}>{item.pattern}</Text>
            <Text style={styles.itemMeta}>{ELEMENTS.find(e => e.kind === item.elementKind)?.label}</Text>
            <Pressable onPress={() => { removeLearnedPattern(item.id); reload(); }}>
              <Text style={styles.remove}>Удалить</Text>
            </Pressable>
          </View>
        )}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: '#f5f5f5' },
  title: { fontSize: 18, fontWeight: '600', marginBottom: 8 },
  input: { backgroundColor: '#fff', borderRadius: 8, padding: 12, borderWidth: 1, borderColor: '#ddd' },
  row: { flexDirection: 'row', flexWrap: 'wrap', marginTop: 12, gap: 8 },
  chip: { paddingHorizontal: 12, paddingVertical: 6, borderRadius: 16, backgroundColor: '#fff', borderWidth: 1, borderColor: '#ddd' },
  chipActive: { backgroundColor: '#1e88e5', borderColor: '#1e88e5' },
  btn: { marginTop: 12, backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center' },
  btnText: { color: '#fff', fontWeight: '600' },
  item: { backgroundColor: '#fff', padding: 12, borderRadius: 8, marginTop: 8 },
  itemTitle: { fontSize: 15, fontWeight: '600' },
  itemMeta: { fontSize: 12, color: '#555' },
  remove: { color: '#e53935', marginTop: 4 },
});