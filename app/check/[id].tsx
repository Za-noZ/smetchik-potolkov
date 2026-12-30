import { View, Text, Image, StyleSheet, Pressable, TextInput, Modal } from 'react-native';
import { useLocalSearchParams, useRouter } from 'expo-router';
import { useState } from 'react';
import Svg, { Rect } from 'react-native-svg';
import { useProjectStore } from '../../store/projectStore';

export default function CheckScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const router = useRouter();
  const project = useProjectStore(s => s.currentProject);
  const updateOverlay = useProjectStore(s => s.updateOverlay);

  const [editingId, setEditingId] = useState<string | null>(null);
  const [draft, setDraft] = useState('');

  if (!project) return <Text style={{ padding: 20 }}>Проект не выбран</Text>;

  const hasRed = project.overlays.some(o => o.confidence < 0.6);

  return (
    <View style={styles.container}>
      <View style={styles.imageWrap}>
        <Image source={{ uri: project.photoUri }} style={styles.image} resizeMode="contain" />
        <Svg style={StyleSheet.absoluteFill} viewBox="0 0 100 100" preserveAspectRatio="none">
          {project.overlays.map(o => {
            const color = o.confidence < 0.6 ? '#e53935' : o.confidence < 0.85 ? '#fbc02d' : '#43a047';
            return (
              <Rect key={o.id} x={o.x * 100 - 6} y={o.y * 100 - 3} width={12} height={6} rx={1} fill={color} opacity={0.75} />
            );
          })}
        </Svg>
        {project.overlays.map(o => (
          <Pressable
            key={o.id}
            style={[styles.hit, { left: `${o.x * 100}%`, top: `${o.y * 100}%` }]}
            onPress={() => { setEditingId(o.id); setDraft(o.value || ''); }}
          />
        ))}
      </View>

      <View style={styles.row}>
        <Pressable style={styles.btn} onPress={() => router.push(`/estimate/${id}`)} disabled={hasRed}>
          <Text style={[styles.btnText, hasRed && { opacity: 0.4 }]}>Далее</Text>
        </Pressable>
      </View>

      <Modal visible={!!editingId} transparent animationType="slide">
        <View style={styles.modalBackdrop}>
          <View style={styles.modal}>
            <Text style={styles.modalTitle}>Значение</Text>
            <TextInput style={styles.input} value={draft} onChangeText={setDraft} keyboardType="numeric" />
            <View style={styles.modalRow}>
              <Pressable
                style={styles.modalBtn}
                onPress={() => {
                  if (editingId) updateOverlay(editingId, { value: draft, confidence: 1 });
                  setEditingId(null);
                }}
              >
                <Text>Сохранить</Text>
              </Pressable>
              <Pressable style={styles.modalBtn} onPress={() => setEditingId(null)}>
                <Text>Отмена</Text>
              </Pressable>
            </View>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#000' },
  imageWrap: { flex: 1, position: 'relative' },
  image: { width: '100%', height: '100%' },
  hit: { position: 'absolute', width: 40, height: 40, marginLeft: -20, marginTop: -20 },
  row: { padding: 16, backgroundColor: '#fff' },
  btn: { backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center' },
  btnText: { color: '#fff', fontWeight: '600' },
  modalBackdrop: { flex: 1, justifyContent: 'flex-end', backgroundColor: 'rgba(0,0,0,0.4)' },
  modal: { backgroundColor: '#fff', padding: 20, borderTopLeftRadius: 16, borderTopRightRadius: 16 },
  modalTitle: { fontSize: 16, fontWeight: '600', marginBottom: 8 },
  input: { borderWidth: 1, borderColor: '#ccc', borderRadius: 8, padding: 12, fontSize: 18 },
  modalRow: { flexDirection: 'row', justifyContent: 'flex-end', marginTop: 12, gap: 12 },
  modalBtn: { padding: 10, borderRadius: 8, backgroundColor: '#eee' },
});