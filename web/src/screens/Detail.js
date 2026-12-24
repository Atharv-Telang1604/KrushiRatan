import { useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, ScrollView, Text, View } from 'react-native';
import * as api from '../api';
import { C, CAT_STYLE, F, Icon, s, Tag } from '../ui';

export default function Detail({ id, t, lang, onBack }) {
  const [r, setR] = useState(null);
  useEffect(() => {
    setR(null);
    api.practice(id).then(setR);
  }, [id]);

  const cs = r ? CAT_STYLE[r.category] || CAT_STYLE.system : CAT_STYLE.system;
  return (
    <View style={{ flex: 1, backgroundColor: C.ground }}>
      <View style={{ backgroundColor: C.leafDeep }}>
        <View style={{ maxWidth: 852, width: '100%', alignSelf: 'center', paddingHorizontal: 8, paddingTop: 8, paddingBottom: 20 }}>
          <Pressable onPress={onBack} accessibilityRole="button" accessibilityLabel={t('back')}
            style={{ flexDirection: 'row', alignItems: 'center', gap: 6, minHeight: 44, paddingHorizontal: 8, alignSelf: 'flex-start' }}>
            <Icon name="back" color="#fff" />
            <Text style={{ fontFamily: F.body, fontSize: 16, color: '#fff', fontWeight: '600' }}>{t('back')}</Text>
          </Pressable>
          {r ? (
            <View style={{ paddingHorizontal: 8, marginTop: 6 }}>
              <Text style={[s.h1, { color: '#fff' }]}>{r.name}</Text>
              {r.aka ? <Text style={[s.body, { color: '#CFE3D3' }]}>{r.aka}</Text> : null}
              <View style={[s.tags, { marginTop: 6 }]}>
                <Tag label={t.cat(r.category)} fg={cs.fg} bg={cs.bg} icon={cs.icon} />
                <Tag label={r.dataset_name} fg={C.leafDeep} bg={C.turmericSoft} icon="book" />
                {r.urgency ? <Tag label={`${t('urgency')}: ${r.urgency}`} fg="#fff" bg="rgba(255,255,255,.16)" /> : null}
              </View>
              {r.origin ? <Text style={[s.small, { color: '#CFE3D3', marginTop: 8 }]}>{r.origin}</Text> : null}
            </View>
          ) : null}
        </View>
      </View>
      {!r ? (
        <ActivityIndicator style={{ marginTop: 40 }} color={C.leaf} />
      ) : (
        <ScrollView contentContainerStyle={{ padding: 16, paddingBottom: 40, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
          {r.safety && r.safety.length ? (
            <View style={{ backgroundColor: C.turmericSoft, borderRadius: 16, padding: 14, marginBottom: 14, borderWidth: 1, borderColor: '#F0D28A' }}>
              <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8, marginBottom: 4 }}>
                <Icon name="warning" color="#8A5A00" />
                <Text style={[s.h3, { color: '#5A3B00' }]}>{t('safety')}</Text>
              </View>
              {r.safety.map((x, i) => (
                <Text key={i} style={[s.body, { color: '#5A3B00', marginTop: 4 }]}>{x}</Text>
              ))}
            </View>
          ) : null}
          {t('englishOnly') ? <Text style={[s.small, { marginBottom: 10 }]}>{t('englishOnly')}</Text> : null}
          {r.sections.map((sec) => (
            <View key={sec.title} style={[s.card, { padding: 16, marginBottom: 12 }]}>
              <Text style={[s.h3, { marginBottom: 6 }]}>{sec.title}</Text>
              {sec.kind === 'list' ? (
                sec.items.map((it, i) => (
                  <View key={i} style={{ flexDirection: 'row', gap: 12, marginTop: i ? 10 : 2 }}>
                    <View style={{ width: 30, height: 30, borderRadius: 15, backgroundColor: C.turmeric, alignItems: 'center', justifyContent: 'center' }}>
                      <Text style={{ fontFamily: F.head, fontWeight: '700', color: C.leafDeep, fontSize: 15 }}>{i + 1}</Text>
                    </View>
                    <Text style={[s.body, { flex: 1 }]}>{it}</Text>
                  </View>
                ))
              ) : (
                <Text style={s.body}>{sec.text}</Text>
              )}
            </View>
          ))}
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8, marginTop: 4 }}>
            <Icon name="hourglass" size={18} color="#B26A00" />
            <Text style={[s.small, { color: '#8A5A00', fontWeight: '700' }]}>{t('pending')}</Text>
          </View>
          {r.sources ? <Text style={[s.small, { marginTop: 6 }]}>{t('sources')}: {r.sources} · {r.id}</Text> : null}
        </ScrollView>
      )}
    </View>
  );
}
