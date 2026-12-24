import { useEffect, useRef, useState } from 'react';
import { ActivityIndicator, Platform, Pressable, ScrollView, Text, TextInput, View } from 'react-native';
import * as api from '../api';
import { LANGS, SUGGESTIONS } from '../i18n';
import { C, CAT_STYLE, F, Icon, s, Tag } from '../ui';

function speechApi() {
  if (Platform.OS !== 'web' || typeof window === 'undefined') return null;
  return window.SpeechRecognition || window.webkitSpeechRecognition || null;
}

export default function Ask({ t, lang, openPractice, startListening, onListenStarted }) {
  const [msgs, setMsgs] = useState([]);
  const [text, setText] = useState('');
  const [busy, setBusy] = useState(false);
  const [listening, setListening] = useState(false);
  const [notice, setNotice] = useState('');
  const scroll = useRef(null);
  const rec = useRef(null);
  const Speech = speechApi();

  useEffect(() => {
    if (startListening) {
      onListenStarted();
      if (Speech) listen();
    }
  }, [startListening]);

  useEffect(() => () => rec.current && rec.current.abort && rec.current.abort(), []);

  async function send(q) {
    q = (q || '').trim();
    if (!q || busy) return;
    setText('');
    setNotice('');
    setMsgs((m) => [...m, { me: true, text: q }]);
    setBusy(true);
    try {
      const res = await api.ask(q, lang);
      setMsgs((m) => [...m, { me: false, res }]);
    } catch (e) {
      setMsgs((m) => [...m, { me: false, res: { found: false } }]);
    } finally {
      setBusy(false);
      setTimeout(() => scroll.current && scroll.current.scrollToEnd({ animated: true }), 50);
    }
  }

  function listen() {
    if (!Speech) return setNotice(t('micBlocked'));
    try {
      const r = new Speech();
      r.lang = (LANGS.find((l) => l.id === lang) || LANGS[2]).speech;
      r.interimResults = false;
      r.maxAlternatives = 1;
      r.onresult = (e) => {
        const said = e.results[0][0].transcript;
        setListening(false);
        send(said);
      };
      r.onerror = () => {
        setListening(false);
        setNotice(t('micBlocked'));
      };
      r.onend = () => setListening(false);
      rec.current = r;
      setListening(true);
      r.start();
    } catch (e) {
      setListening(false);
      setNotice(t('micBlocked'));
    }
  }

  return (
    <View style={{ flex: 1 }}>
      <View style={{ paddingHorizontal: 16, paddingTop: 18, paddingBottom: 8, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
        <Text style={s.h1}>{t('askTitle')}</Text>
      </View>
      <ScrollView ref={scroll} style={{ flex: 1 }} contentContainerStyle={{ padding: 16, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
        <Bubble>
          <Text style={s.body}>{t('askWelcome')}</Text>
        </Bubble>
        {msgs.length === 0 ? (
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', marginTop: 10 }}>
            {(SUGGESTIONS[lang] || SUGGESTIONS.en).map((q) => (
              <Pressable key={q} onPress={() => send(q)} accessibilityRole="button"
                style={({ pressed }) => [s.chip, { backgroundColor: pressed ? C.sprout : '#fff' }]}>
                <Text style={s.chipText}>{q}</Text>
              </Pressable>
            ))}
          </View>
        ) : null}
        {msgs.map((m, i) => (m.me ? <Mine key={i} text={m.text} /> : <Reply key={i} res={m.res} t={t} openPractice={openPractice} />))}
        {busy ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10, marginTop: 12 }}>
            <ActivityIndicator color={C.leaf} />
            <Text style={s.small}>{t('thinking')}</Text>
          </View>
        ) : null}
      </ScrollView>
      {notice ? <Text style={[s.small, { textAlign: 'center', color: C.red, paddingHorizontal: 16 }]}>{notice}</Text> : null}
      <View style={{ borderTopWidth: 1, borderTopColor: C.line, backgroundColor: C.ground }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10, padding: 12, maxWidth: 852, width: '100%', alignSelf: 'center' }}>
          {listening ? (
            <Text style={{ flex: 1, fontFamily: F.head, fontSize: 20, fontWeight: '700', color: C.leaf }}>{t('listening')}</Text>
          ) : (
            <View style={{ flex: 1, flexDirection: 'row', alignItems: 'center', backgroundColor: '#fff', borderRadius: 28, borderWidth: 1, borderColor: C.line, paddingLeft: 18 }}>
              <TextInput
                value={text}
                onChangeText={setText}
                onSubmitEditing={() => send(text)}
                placeholder={t('askHint')}
                placeholderTextColor="#7C8A80"
                returnKeyType="send"
                nativeID="ask-input"
                accessibilityLabel={t('askHint')}
                style={{ flex: 1, minWidth: 0, fontFamily: F.body, fontSize: 17, paddingVertical: 14, color: C.ink, outlineStyle: 'none' }}
              />
              <Pressable onPress={() => send(text)} accessibilityRole="button" accessibilityLabel="Send"
                style={{ width: 48, height: 48, alignItems: 'center', justifyContent: 'center' }}>
                <Icon name="send" color={text.trim() ? C.leaf : '#A7B3AA'} />
              </Pressable>
            </View>
          )}
          {Speech ? (
            <Pressable onPress={listening ? () => rec.current && rec.current.stop() : listen} accessibilityRole="button"
              accessibilityLabel="Microphone"
              style={({ pressed }) => ({
                width: 60, height: 60, borderRadius: 30, alignItems: 'center', justifyContent: 'center',
                backgroundColor: listening ? C.red : C.leaf, opacity: pressed ? 0.85 : 1,
              })}>
              <Icon name="mic" size={30} color="#fff" />
            </Pressable>
          ) : null}
        </View>
      </View>
    </View>
  );
}

function Bubble({ children }) {
  return (
    <View style={{ alignSelf: 'flex-start', maxWidth: 640, width: '100%', backgroundColor: '#fff', borderRadius: 18, borderBottomLeftRadius: 4, borderWidth: 1, borderColor: C.line, padding: 14, marginTop: 10 }}>
      {children}
    </View>
  );
}

function Mine({ text }) {
  return (
    <View style={{ alignSelf: 'flex-end', maxWidth: 560, backgroundColor: C.leaf, borderRadius: 18, borderBottomRightRadius: 4, paddingVertical: 10, paddingHorizontal: 14, marginTop: 12 }}>
      <Text style={[s.body, { color: '#fff' }]}>{text}</Text>
    </View>
  );
}

function Reply({ res, t, openPractice }) {
  if (!res || !res.found) {
    return (
      <Bubble>
        <Text style={s.body}>{t('notFound')}</Text>
      </Bubble>
    );
  }
  const cs = CAT_STYLE[res.category] || CAT_STYLE.system;
  const [best, ...rest] = res.results;
  return (
    <Bubble>
      <View style={[s.tags, { marginTop: -6, marginBottom: 6 }]}>
        <Tag label={`${t('topic')}: ${t.cat(res.category)}`} fg={cs.fg} bg={cs.bg} icon={cs.icon} />
        {res.mode === 'rishi' ? (
          <Tag label={t('rishiTag')} fg="#fff" bg={C.leaf} icon="leaf" />
        ) : (
          <Tag label={`${Math.round(res.confidence * 100)}% ${t('match')}`} fg={C.muted} bg="#EEF2EC" />
        )}
      </View>
      {res.answer.split('\n').map((line, i) => {
        const safety = line.startsWith('Safety: ');
        return (
          <Text key={i} style={[s.body, { marginTop: i ? 6 : 0 }, i === 0 && res.mode !== 'rishi' && { fontWeight: '600' }, safety && { color: '#8A5A00' }]}>
            {line}
          </Text>
        );
      })}
      <Pressable onPress={() => openPractice(best.id)} accessibilityRole="button"
        style={({ pressed }) => ({ marginTop: 12, flexDirection: 'row', alignItems: 'center', gap: 8, alignSelf: 'flex-start', backgroundColor: pressed ? '#C9E5C3' : C.sprout, borderRadius: 14, paddingHorizontal: 14, minHeight: 44 })}>
        <Icon name="book" size={20} color={C.leaf} />
        <Text style={{ fontFamily: F.body, fontSize: 16, fontWeight: '700', color: C.leafDeep }}>
          {t('open')}: {best.name}
        </Text>
      </Pressable>
      <Text style={[s.small, { marginTop: 6 }]}>{t('fromGranth')}: {best.dataset_name}</Text>
      {rest.length ? (
        <View style={{ marginTop: 12, borderTopWidth: 1, borderTopColor: C.line, paddingTop: 8 }}>
          <Text style={[s.small, { fontWeight: '700', color: C.ink }]}>{t('alsoSee')}</Text>
          {rest.slice(0, 3).map((r) => (
            <Pressable key={r.id} onPress={() => openPractice(r.id)} accessibilityRole="link"
              style={{ flexDirection: 'row', alignItems: 'center', minHeight: 40, gap: 6 }}>
              <Icon name="chevron" size={18} color={C.leaf} />
              <Text style={{ fontFamily: F.body, fontSize: 16, color: C.leaf, fontWeight: '600', flex: 1 }} numberOfLines={1}>
                {r.name}
              </Text>
              <Text style={s.small} numberOfLines={1}>{r.dataset_name}</Text>
            </Pressable>
          ))}
        </View>
      ) : null}
    </Bubble>
  );
}
