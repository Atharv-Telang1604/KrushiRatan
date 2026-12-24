import { useEffect, useMemo, useState } from 'react';
import { Modal, Platform, Pressable, SafeAreaView, Text, useWindowDimensions, View } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import * as api from './src/api';
import { LANGS, makeT } from './src/i18n';
import { C, F, Icon, s } from './src/ui';
import Home from './src/screens/Home';
import Ask from './src/screens/Ask';
import Problems from './src/screens/Problems';
import Library from './src/screens/Library';
import Soil from './src/screens/Soil';
import Detail from './src/screens/Detail';

const TABS = [
  { id: 'home', icon: 'home', label: 'navHome' },
  { id: 'ask', icon: 'mic', label: 'navAsk' },
  { id: 'problems', icon: 'bug', label: 'navProblems' },
  { id: 'library', icon: 'book', label: 'navLibrary' },
  { id: 'soil', icon: 'flask', label: 'navSoil' },
];

const store = {
  get(k) {
    try { return Platform.OS === 'web' ? window.localStorage.getItem(k) : null; } catch (e) { return null; }
  },
  set(k, v) {
    try { if (Platform.OS === 'web') window.localStorage.setItem(k, v); } catch (e) { /* storage off */ }
  },
};

export default function App() {
  const saved = store.get('kr.lang');
  const [lang, setLangState] = useState(saved && LANGS.some((l) => l.id === saved) ? saved : 'en');
  const [pickLang, setPickLang] = useState(!saved);
  const [tab, setTab] = useState('home');
  const [detail, setDetail] = useState(null);
  const [libFilter, setLibFilter] = useState(null);
  const [listen, setListen] = useState(false);
  const { width } = useWindowDimensions();
  const wide = width >= 900;
  const t = useMemo(() => makeT(lang), [lang]);

  useEffect(() => api.wake(), []);

  useEffect(() => {
    if (Platform.OS === 'web') document.documentElement.lang = lang;
  }, [lang]);

  const setLang = (l) => {
    setLangState(l);
    store.set('kr.lang', l);
  };
  const go = (id, filter) => {
    setDetail(null);
    if (id === 'library') setLibFilter(filter ? { ...filter, at: Date.now() } : null);
    if (id === 'ask' && tab !== 'ask') setListen(false);
    setTab(id);
  };
  const openPractice = (id) => setDetail(id);

  let screen;
  if (detail) screen = <Detail id={detail} t={t} lang={lang} onBack={() => setDetail(null)} />;
  else if (tab === 'home') screen = <Home t={t} lang={lang} go={go} wide={width >= 700} />;
  else if (tab === 'ask') screen = <Ask t={t} lang={lang} openPractice={openPractice} startListening={listen} onListenStarted={() => setListen(false)} />;
  else if (tab === 'problems') screen = <Problems t={t} openPractice={openPractice} wide={width >= 700} />;
  else if (tab === 'library') screen = <Library t={t} openPractice={openPractice} filter={libFilter} />;
  else screen = <Soil t={t} openPractice={openPractice} />;

  const navItem = (it, vertical) => {
    const active = tab === it.id && !detail;
    return (
      <Pressable key={it.id} onPress={() => go(it.id)} accessibilityRole="tab" accessibilityState={{ selected: active }}
        accessibilityLabel={t(it.label)}
        style={({ pressed }) => ({
          flex: vertical ? undefined : 1, alignItems: 'center', justifyContent: 'center',
          paddingVertical: vertical ? 10 : 6, minHeight: 56, opacity: pressed ? 0.7 : 1,
        })}>
        <View style={{ backgroundColor: active ? C.sprout : 'transparent', borderRadius: 16, paddingHorizontal: 18, paddingVertical: 4 }}>
          <Icon name={it.icon} color={active ? C.leaf : C.muted} />
        </View>
        <Text numberOfLines={1} style={{ fontFamily: F.body, fontSize: 13, fontWeight: active ? '700' : '500', color: active ? C.leafDeep : C.muted, marginTop: 2 }}>
          {t(it.label)}
        </Text>
      </Pressable>
    );
  };

  const langButton = (
    <Pressable onPress={() => setPickLang(true)} accessibilityRole="button" accessibilityLabel={t('chooseLang')}
      style={({ pressed }) => ({ flexDirection: 'row', alignItems: 'center', gap: 6, minHeight: 44, paddingHorizontal: 12, borderRadius: 22, backgroundColor: pressed ? '#E6EEE4' : 'transparent' })}>
      <Icon name="translate" color={C.leaf} />
      <Text style={{ fontFamily: F.body, fontSize: 15, fontWeight: '700', color: C.leaf }}>{LANGS.find((l) => l.id === lang).label}</Text>
    </Pressable>
  );

  const brand = (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10 }}>
      <View style={{ width: 36, height: 36, borderRadius: 18, backgroundColor: C.turmeric, alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="leaf" size={22} color={C.leafDeep} />
      </View>
      <Text style={{ fontFamily: F.head, fontSize: 21, fontWeight: '700', color: C.leafDeep }}>{t('appName')}</Text>
    </View>
  );

  const status = (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
      <Icon name={api.mode() === 'server' ? 'check' : 'offline'} size={14} color={C.muted} />
      <Text style={[s.small, { fontSize: 13, flexShrink: 1 }]} numberOfLines={2}>{t(api.mode())}</Text>
    </View>
  );

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: C.ground }}>
      <StatusBar style="dark" />
      <View style={{ flex: 1, flexDirection: wide ? 'row' : 'column' }}>
        {wide ? (
          <View style={{ width: 220, borderRightWidth: 1, borderRightColor: C.line, backgroundColor: '#fff', paddingVertical: 16, paddingHorizontal: 10 }}>
            <View style={{ paddingHorizontal: 8, marginBottom: 18 }}>{brand}</View>
            {TABS.map((it) => (
              <Pressable key={it.id} onPress={() => go(it.id)} accessibilityRole="tab" accessibilityState={{ selected: tab === it.id && !detail }}
                style={({ pressed }) => ({
                  flexDirection: 'row', alignItems: 'center', gap: 12, minHeight: 50, paddingHorizontal: 14, borderRadius: 14, marginBottom: 4,
                  backgroundColor: tab === it.id && !detail ? C.sprout : pressed ? '#F1F5EF' : 'transparent',
                })}>
                <Icon name={it.icon} color={tab === it.id && !detail ? C.leaf : C.muted} />
                <Text style={{ fontFamily: F.body, fontSize: 17, fontWeight: tab === it.id && !detail ? '700' : '500', color: C.ink }}>{t(it.label)}</Text>
              </Pressable>
            ))}
            <View style={{ flex: 1 }} />
            {langButton}
            <View style={{ paddingHorizontal: 12, marginTop: 8 }}>{status}</View>
          </View>
        ) : (
          <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 12, paddingVertical: 6, backgroundColor: '#fff', borderBottomWidth: 1, borderBottomColor: C.line }}>
            {brand}
            {langButton}
          </View>
        )}
        <View style={{ flex: 1, minWidth: 0 }}>{screen}</View>
        {!wide ? (
          <View style={{ flexDirection: 'row', backgroundColor: '#fff', borderTopWidth: 1, borderTopColor: C.line, paddingBottom: 2 }}>
            {TABS.map((it) => navItem(it, false))}
          </View>
        ) : null}
      </View>

      <Modal visible={pickLang} transparent animationType="fade" onRequestClose={() => setPickLang(false)}>
        <View style={{ flex: 1, backgroundColor: 'rgba(8,30,16,.6)', alignItems: 'center', justifyContent: 'center', padding: 16 }}>
          <View style={{ width: '100%', maxWidth: 420, backgroundColor: C.leafDeep, borderRadius: 24, padding: 24 }}>
            <View style={{ alignItems: 'center' }}>
              <View style={{ width: 76, height: 76, borderRadius: 38, backgroundColor: C.turmeric, alignItems: 'center', justifyContent: 'center' }}>
                <Icon name="leaf" size={44} color={C.leafDeep} />
              </View>
              <Text style={[s.h1, { color: '#fff', marginTop: 12, textAlign: 'center' }]}>Krushi Ratan</Text>
              <Text style={[s.body, { color: '#CFE3D3', textAlign: 'center' }]}>{t('chooseLang')} · भाषा निवडा · भाषा चुनें</Text>
            </View>
            <View style={{ marginTop: 18 }}>
              {LANGS.map((l) => {
                const active = l.id === lang;
                return (
                  <Pressable key={l.id} onPress={() => { setLang(l.id); setPickLang(false); }} accessibilityRole="button"
                    style={({ pressed }) => ({
                      flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', minHeight: 60, borderRadius: 16,
                      paddingHorizontal: 20, marginBottom: 10, borderWidth: active ? 2 : 1,
                      borderColor: active ? C.turmeric : 'rgba(255,255,255,.25)',
                      backgroundColor: active ? '#fff' : pressed ? 'rgba(255,255,255,.14)' : 'rgba(255,255,255,.07)',
                    })}>
                    <Text style={{ fontFamily: F.body, fontSize: 21, fontWeight: '700', color: active ? C.leafDeep : '#fff' }}>{l.label}</Text>
                    {active ? <Icon name="check" color={C.leaf} /> : null}
                  </Pressable>
                );
              })}
            </View>
          </View>
        </View>
      </Modal>
    </SafeAreaView>
  );
}
