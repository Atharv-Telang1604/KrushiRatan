// On-device copy of the Krushi Ratan retrieval model (backend/krushi_model.py).
// model.json is exported by backend/train.py; this file ranks questions with the same maths,
// so the website works without the Flask server (offline / static hosting).
import MODEL from './model/model.json';
import KB from './model/kb.json';

export const CATEGORY_IDS = ['pest', 'disease', 'nutrient', 'soil_test', 'water', 'system'];

const TERM_INDEX = new Map(MODEL.terms.map((t, i) => [t, i]));
const STOP = new Set(MODEL.stop_words);
const BY_ID = new Map(KB.map((r) => [r.id, r]));
const DOCS = MODEL.docs.map((pairs) => {
  const m = new Map();
  for (const [j, v] of pairs) m.set(j, v);
  return m;
});
const DOC_RECORDS = MODEL.doc_ids.map((id) => BY_ID.get(id));
const IS_ASCII = /^[\x00-\x7f]*$/;
const escapeRe = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

function normalise(text) {
  return text.toLowerCase().normalize('NFKD').replace(/[\u0300-\u036f]/g, '');
}

function inQuestion(word, low) {
  if (IS_ASCII.test(word)) return new RegExp('\\b' + escapeRe(word) + '\\b').test(low);
  return low.includes(word);
}

export function expandQuery(q) {
  const low = q.toLowerCase();
  const extra = [];
  for (const [word, en] of Object.entries(MODEL.glossary)) {
    if (inQuestion(word.toLowerCase(), low)) extra.push(en);
  }
  return extra.length ? q + ' ' + extra.join(' ') : q;
}

function queryVector(text) {
  const toks = (normalise(text).match(/[a-z0-9]{2,}/g) || []).filter((t) => !STOP.has(t));
  const grams = [...toks];
  for (let i = 0; i + 1 < toks.length; i++) grams.push(toks[i] + ' ' + toks[i + 1]);
  const tf = new Map();
  for (const g of grams) {
    const j = TERM_INDEX.get(g);
    if (j !== undefined) tf.set(j, (tf.get(j) || 0) + 1);
  }
  let norm = 0;
  const vec = new Map();
  for (const [j, c] of tf) {
    const w = (1 + Math.log(c)) * MODEL.idf[j];
    vec.set(j, w);
    norm += w * w;
  }
  norm = Math.sqrt(norm) || 1;
  for (const [j, w] of vec) vec.set(j, w / norm);
  return vec;
}

function scores(question) {
  const qv = queryVector(expandQuery(question));
  return DOCS.map((d) => {
    let s = 0;
    for (const [j, w] of qv) {
      const v = d.get(j);
      if (v) s += v * w;
    }
    return s;
  });
}

export function search(question, { top = 5, category = null } = {}) {
  const s = scores(question);
  const order = s.map((v, i) => [v, i]).sort((a, b) => b[0] - a[0]);
  const out = [];
  for (const [v, i] of order) {
    if (v <= 0) break;
    const r = DOC_RECORDS[i];
    if (category && r.category !== category) continue;
    out.push([r, v]);
    if (out.length === top) break;
  }
  return out;
}

export function classify(question) {
  const hits = search(question, { top: MODEL.k });
  if (!hits.length) return [null, 0];
  const votes = {};
  let total = 0;
  for (const [r, sc] of hits) {
    votes[r.category] = (votes[r.category] || 0) + sc;
    total += sc;
  }
  const cat = Object.keys(votes).reduce((a, b) => (votes[b] > votes[a] ? b : a));
  return [cat, votes[cat] / total];
}

export function composeAnswer(r) {
  const sec = Object.fromEntries(r.sections.map((s) => [s.title, s]));
  const lines = [`${r.name}${r.origin ? ` (${r.origin})` : ''}: ${r.summary}`];
  for (const title of ['Steps', 'How to make', 'How it works']) {
    const s = sec[title];
    if (s) {
      const body = s.kind === 'list' ? s.items.slice(0, 3) : [s.text];
      lines.push((title !== 'How it works' ? 'How: ' : '') + body.join(' '));
      break;
    }
  }
  if (sec['How to apply']) lines.push('Apply: ' + sec['How to apply'].text);
  if (r.safety && r.safety.length) lines.push('Safety: ' + r.safety[0]);
  return lines.join('\n');
}

export function answer(question) {
  const hits = search(question, { top: 5 });
  const [cat, conf] = classify(question);
  if (!hits.length || hits[0][1] < 0.05) {
    return { found: false, category: null, confidence: 0, answer: null, results: [] };
  }
  const best = hits[0][0];
  return {
    found: true,
    category: cat,
    confidence: Math.round(conf * 1000) / 1000,
    answer: composeAnswer(best),
    best_id: best.id,
    results: hits.map(([r, s]) => ({
      id: r.id, name: r.name, category: r.category, dataset_name: r.dataset_name,
      summary: r.summary, score: Math.round(s * 10000) / 10000,
    })),
  };
}

export const allRecords = () => KB;
export const getRecord = (id) => BY_ID.get(id) || null;
