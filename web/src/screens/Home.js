import { Pressable, ScrollView, Text, View } from 'react-native';
import METRICS from '../model/metrics.json';
import KB from '../model/kb.json';
import { C, CAT_STYLE, F, Icon, s } from '../ui';

const GRANTHS = [
  { id: 'kavach', name: 'Kavach-Mantra Granth', what: { en: 'Pest and disease remedies', mr: 'कीड व रोग उपाय', hi: 'कीट और रोग उपाय' } },
  { id: 'bhumi_poshak', name: 'Bhumi Poshak Granth', what: { en: 'Soil nutrition', mr: 'माती पोषण', hi: 'मिट्टी पोषण' } },
  { id: 'bhumi_geeta', name: 'Bhumi Geeta', what: { en: 'Soil testing', mr: 'माती परीक्षण', hi: 'मिट्टी जाँच' } },
  { id: 'darshana', name: 'Darshana', what: { en: 'Traditional farming systems', mr: 'पारंपरिक शेती पद्धती', hi: 'पारंपरिक खेती प्रणालियाँ' } },
  { id: 'agni_purana', name: 'Agni-Purana', what: { en: 'Practices with modern sensors', mr: 'आधुनिक सेन्सरसह पद्धती', hi: 'आधुनिक सेंसर के साथ पद्धतियाँ' } },
];

export default function Home({ t, lang, go, wide }) {
  const counts = {};
  for (const r of KB) counts[r.dataset] = (counts[r.dataset] || 0) + 1;
  const tiles = [
    { label: t('tileProblems'), cat: 'pest', onPress: () => go('problems') },
    { label: t('tileNutrient'), cat: 'nutrient', onPress: () => go('library', { category: 'nutrient' }) },
    { label: t('tileSoil'), cat: 'soil_test', onPress: () => go('soil') },
    { label: t('tileWater'), cat: 'water', onPress: () => go('library', { category: 'water' }) },
  ];
  return (
    <ScrollView contentContainerStyle={{ paddingBottom: 32 }}>
      <View style={{ backgroundColor: C.leafDeep, paddingHorizontal: 20, paddingTop: 28, paddingBottom: 28 }}>
        <View style={{ maxWidth: 820, width: '100%', alignSelf: 'center' }}>
          <Text style={[s.h1, { color: '#fff' }]}>{t('greeting')}</Text>
          <Text style={[s.body, { color: '#CFE3D3', marginTop: 4 }]}>{t('tagline')}</Text>
          <Pressable
            onPress={() => go('ask')}
            accessibilityRole="button"
            style={({ pressed }) => ({
              marginTop: 20, backgroundColor: '#fff', borderRadius: 22, padding: 16,
              flexDirection: 'row', alignItems: 'center', gap: 16, opacity: pressed ? 0.9 : 1,
            })}
          >
            <View style={{ width: 64, height: 64, borderRadius: 32, backgroundColor: C.leaf, alignItems: 'center', justifyContent: 'center' }}>
              <Icon name="mic" size={34} color="#fff" />
            </View>
            <View style={{ flex: 1, minWidth: 0 }}>
              <Text style={[s.h3, { fontSize: 21, color: C.leafDeep }]}>{t('askCardTitle')}</Text>
              <Text style={[s.small, { fontSize: 15 }]}>{t('askCardSub')}</Text>
            </View>
            <Icon name="chevron" size={30} color={C.leaf} />
          </Pressable>
        </View>
      </View>

      <View style={{ paddingHorizontal: 16, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
        <Text style={[s.h2, { marginTop: 22, marginBottom: 12 }]}>{t('whatToDo')}</Text>
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', marginHorizontal: -6 }}>
          {tiles.map((tile) => {
            const cs = CAT_STYLE[tile.cat];
            return (
              <View key={tile.cat} style={{ width: wide ? '25%' : '50%', padding: 6 }}>
                <Pressable
                  onPress={tile.onPress}
                  accessibilityRole="button"
                  style={({ pressed }) => ({
                    backgroundColor: cs.bg, borderRadius: 18, paddingVertical: 20, paddingHorizontal: 12,
                    alignItems: 'center', minHeight: 128, justifyContent: 'center', opacity: pressed ? 0.85 : 1,
                  })}
                >
                  <Icon name={cs.icon} size={40} color={cs.fg} />
                  <Text style={{ fontFamily: F.body, fontSize: 16, fontWeight: '700', color: cs.fg, textAlign: 'center', marginTop: 8, lineHeight: 20 }}>
                    {tile.label}
                  </Text>
                </Pressable>
              </View>
            );
          })}
        </View>

        <Text style={[s.h2, { marginTop: 22, marginBottom: 12 }]}>{t('granths')}</Text>
        <View style={[s.card, { overflow: 'hidden' }]}>
          {GRANTHS.map((g, i) => (
            <Pressable
              key={g.id}
              onPress={() => go('library', { dataset: g.id })}
              accessibilityRole="button"
              style={({ pressed }) => [
                { flexDirection: 'row', alignItems: 'center', padding: 14, gap: 12, backgroundColor: pressed ? '#F7FAF6' : '#fff' },
                i > 0 && { borderTopWidth: 1, borderTopColor: C.line },
              ]}
            >
              <View style={{ width: 44, height: 44, borderRadius: 22, backgroundColor: C.turmericSoft, alignItems: 'center', justifyContent: 'center' }}>
                <Icon name="book" size={22} color={C.soil} />
              </View>
              <View style={{ flex: 1, minWidth: 0 }}>
                <Text style={s.h3}>{g.name}</Text>
                <Text style={s.small}>{g.what[lang] || g.what.en}</Text>
              </View>
              <Text style={{ fontFamily: F.head, fontSize: 22, fontWeight: '700', color: C.leaf }}>{counts[g.id] || 0}</Text>
              <Icon name="chevron" color={C.muted} />
            </Pressable>
          ))}
        </View>
        <Text style={[s.small, { marginTop: 14 }]}>
          {t('modelLine', { n: METRICS.practices, t1: Math.round(METRICS.farmer_top1 * 100) })}
        </Text>
        <Text style={[s.small, { marginTop: 6 }]}>{t('disclaimer')}</Text>
      </View>
    </ScrollView>
  );
}
