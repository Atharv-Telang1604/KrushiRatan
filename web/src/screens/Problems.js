import { useEffect, useRef, useState } from 'react';
import { Pressable, ScrollView, Text, View } from 'react-native';
import * as api from '../api';
import { C, CAT_STYLE, F, Icon, PracticeRow, s } from '../ui';

export default function Problems({ t, openPractice, wide }) {
  const [groups, setGroups] = useState([]);
  const [open, setOpen] = useState(null);
  const scroll = useRef(null);
  const remediesY = useRef(0);
  const choose = (problem) => {
    setOpen(problem);
    // Bring the remedies into view, so the tap visibly does something on a phone.
    setTimeout(() => scroll.current && scroll.current.scrollTo({ y: Math.max(0, remediesY.current - 8), animated: true }), 30);
  };
  useEffect(() => {
    api.problems().then((g) => {
      setGroups(g);
      setOpen((o) => o || (g[0] && g[0].problem));
    });
  }, []);

  const section = (type, title) => {
    const list = groups.filter((g) => g.type === type);
    if (!list.length) return null;
    const cs = CAT_STYLE[type];
    return (
      <View style={{ marginTop: 18 }}>
        <Text style={[s.h2, { marginBottom: 10 }]}>{title}</Text>
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', marginHorizontal: -5 }}>
          {list.map((g) => {
            const active = open === g.problem;
            const local = t.problem(g.problem);
            return (
              <View key={g.problem} style={{ width: wide ? '33.33%' : '50%', padding: 5 }}>
                <Pressable
                  onPress={() => choose(g.problem)}
                  accessibilityRole="button"
                  accessibilityState={{ selected: active }}
                  style={({ pressed }) => ({
                    borderRadius: 16, padding: 14, minHeight: 96, borderWidth: 2,
                    borderColor: active ? cs.fg : 'transparent',
                    backgroundColor: active ? '#fff' : cs.bg, opacity: pressed ? 0.85 : 1,
                  })}
                >
                  <Icon name={cs.icon} size={28} color={cs.fg} />
                  <Text style={{ fontFamily: F.head, fontSize: 18, lineHeight: 22, fontWeight: '700', color: C.ink, marginTop: 6 }}>
                    {local || g.problem}
                  </Text>
                  <Text style={s.small}>
                    {local ? g.problem + ' · ' : ''}{g.remedies.length} {g.remedies.length === 1 ? t('remedy') : t('remedies')}
                  </Text>
                </Pressable>
              </View>
            );
          })}
        </View>
      </View>
    );
  };

  const current = groups.find((g) => g.problem === open);
  return (
    <ScrollView ref={scroll} contentContainerStyle={{ padding: 16, paddingBottom: 32, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
      <Text style={s.h1}>{t('problemsTitle')}</Text>
      <Text style={[s.body, { color: C.muted, marginTop: 4 }]}>{t('problemsSub')}</Text>
      {section('pest', t('pests'))}
      {section('disease', t('diseases'))}
      {current ? (
        <View style={{ marginTop: 22 }} nativeID="remedies" onLayout={(e) => { remediesY.current = e.nativeEvent.layout.y; }}>
          <Text style={[s.h2, { marginBottom: 10 }]}>
            {(t.problem(current.problem) || current.problem)}: {current.remedies.length} {current.remedies.length === 1 ? t('remedy') : t('remedies')}
          </Text>
          <View style={[s.card, { overflow: 'hidden' }]}>
            {current.remedies.map((r, i) => (
              <View key={r.id}>
                {i > 0 ? <View style={s.sep} /> : null}
                <PracticeRow item={r} t={t} showGranth={false} onPress={() => openPractice(r.id)} />
              </View>
            ))}
          </View>
        </View>
      ) : null}
      <Text style={[s.small, { marginTop: 14 }]}>{t('disclaimer')}</Text>
    </ScrollView>
  );
}
