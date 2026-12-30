import { View, Text, FlatList, Pressable, StyleSheet } from 'react-native';
import { useRouter } from 'expo-router';
import { useProjectStore } from '../store/projectStore';

export default function ProjectsScreen() {
  const router = useRouter();
  const projects = useProjectStore(s => s.projects);
  const selectProject = useProjectStore(s => s.selectProject);

  return (
    <View style={styles.container}>
      <FlatList
        data={projects}
        keyExtractor={p => p.id}
        renderItem={({ item }) => (
          <Pressable
            style={styles.card}
            onPress={() => { selectProject(item.id); router.push(`/check/${item.id}`); }}
          >
            <Text style={styles.title}>{item.title}</Text>
            <Text style={styles.subtitle}>{item.address}</Text>
            <Text style={styles.meta}>{item.clientName} · {item.phone}</Text>
          </Pressable>
        )}
      />
      <Pressable style={styles.btn} onPress={() => router.push('/learning')}>
        <Text style={styles.btnText}>Обозначения</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: 16, backgroundColor: '#f5f5f5' },
  card: { backgroundColor: '#fff', borderRadius: 12, padding: 16, marginBottom: 12 },
  title: { fontSize: 18, fontWeight: '600' },
  subtitle: { fontSize: 14, color: '#555', marginTop: 4 },
  meta: { fontSize: 12, color: '#888', marginTop: 4 },
  btn: { backgroundColor: '#1e88e5', padding: 14, borderRadius: 10, alignItems: 'center', marginTop: 8 },
  btnText: { color: '#fff', fontWeight: '600' },
});