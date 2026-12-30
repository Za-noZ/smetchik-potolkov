import { View, Text, FlatList, StyleSheet, Pressable } from 'react-native';
import { useLocalSearchParams } from 'expo-router';
import { useProjectStore } from '../../store/projectStore';
import { calcProjectEstimate, calcTotal } from '../../lib/estimate';

export default function EstimateScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const project = useProjectStore(s => s.currentProject);

  if (!project) return <Text style={{ padding: 20 }}>Проект не выбран</Text>;

  const lines = calcProjectEstimate(project.rooms);
  const total = calcTotal(lines);

  return (
    <View style={styles.container}>
      <FlatList
        data={lines}
        keyExtractor={(_, i) => String(i)}
        renderItem={({ item }) => (
          <View style={styles.row}>
            <Text style={styles.title}>{item.title}</Text>
            <Text style={styles.qty}>{item.quantity.toFixed(1)} {item.unit} × {item.price} ₽</Text>
            <Text style={styles.total}>{item.total.toFixed(0)} ₽</Text>
          </View>
        )}
      />
      <View style={styles.footer}>
        <Text style={styles.grandTotal}>Итого: {total.toFixed(0)} ₽</Text>
        <Pressable style={styles.btn}>
          <Text style={styles.btnText}>Отправить</Text>
        </Pressable>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#f5f5f5' },
  row: { backgroundColor: '#fff', padding: 14, borderBottomWidth: 1, borderBottomColor: '#eee' },
  title: { fontSize: 15, fontWeight: '600' },
  qty: { fontSize: 13, color: '#555', marginTop: 2 },
  total: { fontSize: 14, fontWeight: '700', marginTop: 4 },
  footer: { padding: 16, backgroundColor: '#fff', borderTopWidth: 1, borderTopColor: '#eee' },
  grandTotal: { fontSize: 18, fontWeight: '700', marginBottom: 8 },
  btn: { backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center' },
  btnText: { color: '#fff', fontWeight: '600' },
});