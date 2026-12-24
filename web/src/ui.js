// Shared colours, type, icons and small building blocks.
import { Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import Svg, { Path } from 'react-native-svg';

export const C = {
  leaf: '#1E6B3A',
  leafDeep: '#0F3D22',
  sprout: '#DCEFD8',
  turmeric: '#F2A900',
  turmericSoft: '#FFF3D6',
  soil: '#7A4E2D',
  red: '#C8402E',
  redSoft: '#FBE6E1',
  water: '#1F6FA8',
  waterSoft: '#E1EFF9',
  ground: '#F4F7F2',
  card: '#FFFFFF',
  ink: '#16241A',
  muted: '#55655A',
  line: '#D9E2D6',
};

// Web loads Baloo 2 and Mukta from Google Fonts (see public/index.html); phones use the system font.
export const F = Platform.select({
  web: { head: '"Baloo 2", Mukta, system-ui, sans-serif', body: 'Mukta, system-ui, -apple-system, "Segoe UI", sans-serif' },
  default: { head: undefined, body: undefined },
});

export const CAT_STYLE = {
  pest: { fg: C.red, bg: C.redSoft, icon: 'bug' },
  disease: { fg: '#9A3412', bg: '#FDEBD3', icon: 'spots' },
  nutrient: { fg: C.leaf, bg: C.sprout, icon: 'leaf' },
  soil_test: { fg: C.soil, bg: C.turmericSoft, icon: 'flask' },
  water: { fg: C.water, bg: C.waterSoft, icon: 'drop' },
  system: { fg: '#4D5E1F', bg: '#ECF0D9', icon: 'hill' },
};

// Material Design icon paths (24 x 24).
const PATHS = {
  home: 'M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z',
  mic: 'M12 14c1.66 0 3-1.34 3-3V5c0-1.66-1.34-3-3-3S9 3.34 9 5v6c0 1.66 1.34 3 3 3zm5.3-3c0 3-2.54 5.1-5.3 5.1S6.7 14 6.7 11H5c0 3.41 2.72 6.23 6 6.72V21h2v-3.28c3.28-.48 6-3.3 6-6.72h-1.7z',
  bug: 'M20 8h-2.81c-.45-.78-1.07-1.45-1.82-1.96L17 4.41 15.59 3l-2.17 2.17C12.96 5.06 12.49 5 12 5c-.49 0-.96.06-1.41.17L8.41 3 7 4.41l1.62 1.63C7.88 6.55 7.26 7.22 6.81 8H4v2h2.09c-.05.33-.09.66-.09 1v1H4v2h2v1c0 .34.04.67.09 1H4v2h2.81c1.04 1.79 2.97 3 5.19 3s4.15-1.21 5.19-3H20v-2h-2.09c.05-.33.09-.66.09-1v-1h2v-2h-2v-1c0-.34-.04-.67-.09-1H20V8zm-6 8h-4v-2h4v2zm0-4h-4v-2h4v2z',
  book: 'M21 5c-1.11-.35-2.33-.5-3.5-.5-1.95 0-4.05.4-5.5 1.5-1.45-1.1-3.55-1.5-5.5-1.5S2.45 4.9 1 6v14.65c0 .25.25.5.5.5.1 0 .15-.05.25-.05C3.1 20.45 5.05 20 6.5 20c1.95 0 4.05.4 5.5 1.5 1.35-.85 3.8-1.5 5.5-1.5 1.65 0 3.35.3 4.75 1.05.1.05.15.05.25.05.25 0 .5-.25.5-.5V6c-.6-.45-1.25-.75-2-1zm0 13.5c-1.1-.35-2.3-.5-3.5-.5-1.7 0-4.15.65-5.5 1.5V8c1.35-.85 3.8-1.5 5.5-1.5 1.2 0 2.4.15 3.5.5v11.5z',
  flask: 'M19.8 18.4L14 10.67V6.5l1.35-1.69c.26-.33.03-.81-.39-.81H9.04c-.42 0-.65.48-.39.81L10 6.5v4.17L4.2 18.4c-.49.66-.02 1.6.8 1.6h14c.82 0 1.29-.94.8-1.6z',
  drop: 'M12 2c-5.33 4.55-8 8.48-8 11.8 0 4.98 3.8 8.2 8 8.2s8-3.22 8-8.2c0-3.32-2.67-7.25-8-11.8z',
  leaf: 'M17 8C8 10 5.9 16.17 3.82 21.34l1.89.66.95-2.3c.48.17.98.3 1.34.3C19 20 22 3 22 3c-1 2-8 2.25-13 3.25S2 11.5 2 13.5s1.75 3.75 1.75 3.75C7 8 17 8 17 8z',
  spots: 'M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zM8 9.5a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3zm4 6a2 2 0 1 1 0 4 2 2 0 0 1 0-4zm3-9a2.5 2.5 0 1 1 0 5 2.5 2.5 0 0 1 0-5z',
  hill: 'M14 6l-3.75 5 2.85 3.8-1.6 1.2C9.81 13.75 7 10 7 10l-6 8h22L14 6z',
  search: 'M15.5 14h-.79l-.28-.27A6.471 6.471 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z',
  translate: 'M12.87 15.07l-2.54-2.51.03-.03A17.52 17.52 0 0 0 14.07 6H17V4h-7V2H8v2H1v2h11.17C11.5 7.92 10.44 9.75 9 11.35 8.07 10.32 7.3 9.19 6.69 8h-2c.73 1.63 1.73 3.17 2.98 4.56l-5.09 5.02L4 19l5-5 3.11 3.11.76-2.04zM18.5 10h-2L12 22h2l1.12-3h4.75L21 22h2l-4.5-12zm-2.62 7l1.62-4.33L19.12 17h-3.24z',
  send: 'M2.01 21L23 12 2.01 3 2 10l15 2-15 2z',
  back: 'M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z',
  chevron: 'M10 6L8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z',
  warning: 'M1 21h22L12 2 1 21zm12-3h-2v-2h2v2zm0-4h-2v-4h2v4z',
  hourglass: 'M6 2v6h.01L6 8.01 10 12l-4 4 .01.01H6V22h12v-5.99h-.01L18 16l-4-4 4-3.99-.01-.01H18V2H6z',
  check: 'M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z',
  close: 'M19 6.41L17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z',
  offline: 'M12 21l3.6-4.8A5.96 5.96 0 0 0 12 15c-1.35 0-2.6.45-3.6 1.2L12 21zM12 3C7.95 3 4.21 4.34 1.2 6.6L3 9c2.5-1.88 5.62-3 9-3s6.5 1.12 9 3l1.8-2.4C19.79 4.34 16.05 3 12 3zm0 6c-2.7 0-5.19.89-7.2 2.4l1.8 2.4C8.1 12.67 9.97 12 12 12s3.9.67 5.4 1.8l1.8-2.4C17.19 9.89 14.7 9 12 9z',
};

export function Icon({ name, size = 24, color = C.ink }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" accessibilityElementsHidden>
      <Path d={PATHS[name] || PATHS.leaf} fill={color} />
    </Svg>
  );
}

export function Chip({ label, active, onPress, color = C.leaf }) {
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityState={{ selected: !!active }}
      style={({ pressed }) => [
        s.chip,
        active && { backgroundColor: color, borderColor: color },
        pressed && { opacity: 0.8 },
      ]}
    >
      <Text style={[s.chipText, active && { color: '#fff' }]} numberOfLines={1}>{label}</Text>
    </Pressable>
  );
}

export function Tag({ label, fg, bg, icon }) {
  return (
    <View style={[s.tag, { backgroundColor: bg }]}>
      {icon ? <Icon name={icon} size={14} color={fg} /> : null}
      <Text style={[s.tagText, { color: fg }]} numberOfLines={1}>{label}</Text>
    </View>
  );
}

export function PracticeRow({ item, t, onPress, showGranth = true }) {
  const cs = CAT_STYLE[item.category] || CAT_STYLE.system;
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      style={({ pressed }) => [s.row, pressed && { backgroundColor: '#F7FAF6' }]}
    >
      <View style={[s.rowIcon, { backgroundColor: cs.bg }]}>
        <Icon name={cs.icon} size={26} color={cs.fg} />
      </View>
      <View style={{ flex: 1, minWidth: 0 }}>
        <Text style={s.rowTitle}>{item.name}</Text>
        {item.summary ? <Text style={s.rowSub} numberOfLines={2}>{item.summary}</Text> : null}
        <View style={s.tags}>
          <Tag label={t.cat(item.category)} fg={cs.fg} bg={cs.bg} />
          {showGranth ? <Tag label={item.dataset_name} fg={C.muted} bg="#EEF2EC" /> : null}
          {item.has_safety_note ? <Tag label={t('safety')} fg="#8A5A00" bg={C.turmericSoft} icon="warning" /> : null}
        </View>
      </View>
      <Icon name="chevron" color={C.muted} />
    </Pressable>
  );
}

export const s = StyleSheet.create({
  h1: { fontFamily: F.head, fontSize: 34, lineHeight: 38, fontWeight: '700', color: C.ink, letterSpacing: -0.4 },
  h2: { fontFamily: F.head, fontSize: 24, lineHeight: 28, fontWeight: '700', color: C.ink },
  h3: { fontFamily: F.head, fontSize: 19, lineHeight: 23, fontWeight: '700', color: C.ink },
  body: { fontFamily: F.body, fontSize: 17, lineHeight: 25, color: C.ink },
  small: { fontFamily: F.body, fontSize: 14, lineHeight: 20, color: C.muted },
  card: { backgroundColor: C.card, borderRadius: 18, borderWidth: 1, borderColor: C.line },
  chip: {
    minHeight: 44, paddingHorizontal: 16, borderRadius: 22, borderWidth: 1, borderColor: C.line,
    backgroundColor: '#fff', justifyContent: 'center', marginRight: 8, marginBottom: 8,
  },
  chipText: { fontFamily: F.body, fontSize: 15, fontWeight: '600', color: C.ink },
  tag: { flexDirection: 'row', alignItems: 'center', gap: 4, paddingHorizontal: 8, paddingVertical: 2, borderRadius: 12, marginRight: 6, marginTop: 6, maxWidth: '100%' },
  tagText: { fontFamily: F.body, fontSize: 13, fontWeight: '700' },
  tags: { flexDirection: 'row', flexWrap: 'wrap' },
  row: { flexDirection: 'row', alignItems: 'center', gap: 14, padding: 14, backgroundColor: '#fff' },
  rowIcon: { width: 52, height: 52, borderRadius: 14, alignItems: 'center', justifyContent: 'center' },
  rowTitle: { fontFamily: F.head, fontSize: 19, lineHeight: 23, fontWeight: '700', color: C.ink },
  rowSub: { fontFamily: F.body, fontSize: 15, lineHeight: 21, color: C.muted, marginTop: 2 },
  sep: { height: 1, backgroundColor: C.line },
});
