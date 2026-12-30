import { Stack } from 'expo-router';

export default function RootLayout() {
  return (
    <Stack>
      <Stack.Screen name="index" options={{ title: 'Проекты' }} />
      <Stack.Screen name="check/[id]" options={{ title: 'Проверка фото' }} />
      <Stack.Screen name="estimate/[id]" options={{ title: 'Смета' }} />
      <Stack.Screen name="learning" options={{ title: 'Обозначения' }} />
    </Stack>
  );
}