import { useEffect, useState } from 'react';
import { FlatList, Pressable, ScrollView, Text, TextInput, View } from 'react-native';
import * as api from '../api';
import { CATEGORY_IDS } from '../engine';
import { C, Chip, F, Icon, PracticeRow, s } from '../ui';

const DATASETS = [
  ['kavach', 'Kavach-Mantra Granth'],
  ['bhumi_poshak', 'Bhumi Poshak Granth'],
  ['bhumi_geeta', 'Bhumi Geeta'],
  ['darshana', 'Darshana'],
  ['agni_purana', 'Agni-Purana'],
];

export default function Library({ t, openPractice, filter }) {
  const [q, setQ] = useState('');
  const [category, setCategory] = useState(null);
  const [dataset, setDataset] = useState(null);
  const [rows, setRows] = useState([]);

  // A tile on Home can open the library on a category or granth.
  useEffect(() => {
    if (filter) {
      setCategory(filter.category || null);
      setDataset(filter.dataset || null);
      setQ('');
    }
  }, [filter]);

  useEffect(() => {
    let live = true;
    const id = setTimeout(() => {
      api.practices({ q, category, dataset }).then((r) => live && setRows(r));
    }, 120);
    return () => {
      live = false;
      clearTimeout(id);
    };
  }, [q, category, dataset]);

  const header = (
    <View style={{ paddingTop: 16 }}>
      <Text style={s.h1}>{t('libraryTitle')}</Text>
      <View style={{ flexDirection: 'row', alignItems: 'center', backgroundColor: '#fff', borderRadius: 28, borderWidth: 1, borderColor: C.line, paddingHorizontal: 14, marginTop: 14 }}>
        <Icon name="search" color={C.muted} />
        <TextInput
          value={q}
          onChangeText={setQ}
          placeholder={t('search')}
          placeholderTextColor="#7C8A80"
          nativeID="library-search"
          accessibilityLabel={t('search')}
          style={{ flex: 1, minWidth: 0, fontFamily: F.body, fontSize: 17, paddingVertical: 14, paddingHorizontal: 10, color: C.ink, outlineStyle: 'none' }}
        />
        {q ? (
          <Pressable onPress={() => setQ('')} accessibilityLabel="Clear" style={{ width: 44, height: 44, alignItems: 'center', justifyContent: 'center' }}>
            <Icon name="close" color={C.muted} />
          </Pressable>
        ) : null}
      </View>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} style={{ marginTop: 12 }} contentContainerStyle={{ paddingRight: 8 }}>
        <Chip label={t('all')} active={!category} onPress={() => setCategory(null)} />
        {CATEGORY_IDS.map((c) => (
          <Chip key={c} label={t.cat(c)} active={category === c} onPress={() => setCategory(category === c ? null : c)} />
        ))}
      </ScrollView>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingRight: 8 }}>
        {DATASETS.map(([id, name]) => (
          <Chip key={id} label={name} color={C.soil} active={dataset === id} onPress={() => setDataset(dataset === id ? null : id)} />
        ))}
      </ScrollView>
      <Text style={[s.small, { marginTop: 4, marginBottom: 8 }]}>{rows.length} {t('results')}</Text>
    </View>
  );

  return (
    <FlatList
      data={rows}
      keyExtractor={(r) => r.id}
      ListHeaderComponent={header}
      contentContainerStyle={{ paddingHorizontal: 16, paddingBottom: 32, maxWidth: 852, width: '100%', alignSelf: 'center' }}
      ItemSeparatorComponent={() => <View style={s.sep} />}
      renderItem={({ item, index }) => (
        <View style={{ borderLeftWidth: 1, borderRightWidth: 1, borderColor: C.line, overflow: 'hidden',
          borderTopWidth: index === 0 ? 1 : 0, borderTopLeftRadius: index === 0 ? 18 : 0, borderTopRightRadius: index === 0 ? 18 : 0,
          borderBottomWidth: index === rows.length - 1 ? 1 : 0,
          borderBottomLeftRadius: index === rows.length - 1 ? 18 : 0, borderBottomRightRadius: index === rows.length - 1 ? 18 : 0 }}>
          <PracticeRow item={item} t={t} onPress={() => openPractice(item.id)} />
        </View>
      )}
      ListEmptyComponent={<Text style={[s.body, { color: C.muted, textAlign: 'center', marginTop: 24 }]}>{t('noResults')}</Text>}
    />
  );
}
