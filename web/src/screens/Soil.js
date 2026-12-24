import { useEffect, useState } from 'react';
import { ScrollView, Text, View } from 'react-native';
import * as api from '../api';
import { C, PracticeRow, s } from '../ui';

// Methods a farmer can do without a lab or meter.
const AT_HOME = /jar test|home diy|finger|hunger signs|traditional land|roman physical|field trials|soil health card/i;

export default function Soil({ t, openPractice }) {
  const [rows, setRows] = useState([]);
  useEffect(() => {
    api.soilTests().then(setRows);
  }, []);
  const home = rows.filter((r) => AT_HOME.test(r.name));
  const lab = rows.filter((r) => !AT_HOME.test(r.name));
  const list = (items) => (
    <View style={[s.card, { overflow: 'hidden' }]}>
      {items.map((r, i) => (
        <View key={r.id}>
          {i > 0 ? <View style={s.sep} /> : null}
          <PracticeRow item={{ ...r, summary: r.elements ? `${t('measures')}: ${r.elements}` : r.summary }} t={t} showGranth={false}
            onPress={() => openPractice(r.id)} />
        </View>
      ))}
    </View>
  );
  return (
    <ScrollView contentContainerStyle={{ padding: 16, paddingBottom: 32, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
      <Text style={s.h1}>{t('soilTitle')}</Text>
      <Text style={[s.body, { color: C.muted, marginTop: 4 }]}>{t('soilSub')}</Text>
      <Text style={[s.h2, { marginTop: 20, marginBottom: 10 }]}>{t('atHome')} · {home.length}</Text>
      {list(home)}
      <Text style={[s.h2, { marginTop: 22, marginBottom: 10 }]}>{t('inLab')} · {lab.length}</Text>
      {list(lab)}
    </ScrollView>
  );
}
