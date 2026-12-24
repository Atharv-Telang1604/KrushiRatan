// Data access for the app.
// With EXPO_PUBLIC_API_URL set (e.g. http://localhost:5000) the app talks to the Flask backend.
// Without it, or if the server can't be reached, it uses the on-device model (engine.js),
// which returns the same shapes as the Flask endpoints.
import * as engine from './engine';

const API_URL = (process.env.EXPO_PUBLIC_API_URL || '').replace(/\/$/, '');
const RETRY_AFTER_MS = 30000; // after a failure, use the device model for 30 s, then try the server again
let downUntil = 0;

export const mode = () => (API_URL && Date.now() >= downUntil ? 'server' : 'device');

async function call(path, options, timeoutMs = 10000) {
  const ctrl = typeof AbortController !== 'undefined' ? new AbortController() : null;
  const timer = ctrl && setTimeout(() => ctrl.abort(), timeoutMs);
  try {
    const res = await fetch(API_URL + path, {
      ...options,
      signal: ctrl ? ctrl.signal : undefined,
      headers: { 'Content-Type': 'application/json', ...(options && options.headers) },
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return await res.json();
  } finally {
    if (timer) clearTimeout(timer);
  }
}

async function withFallback(remote, local) {
  if (mode() === 'server') {
    try {
      return await remote();
    } catch (e) {
      downUntil = Date.now() + RETRY_AFTER_MS;
    }
  }
  return local();
}

// A free server sleeps when idle and takes up to a minute to wake. Wake it as soon as the
// app opens, so it is ready by the time the farmer asks something.
export function wake() {
  if (!API_URL) return;
  fetch(API_URL + '/api/health').catch(() => {});
}

const brief = (r) => ({
  id: r.id, name: r.name, aka: r.aka, category: r.category, dataset: r.dataset,
  dataset_name: r.dataset_name, origin: r.origin, summary: r.summary, problem: r.problem,
  problem_type: r.problem_type, urgency: r.urgency, deficiency: r.deficiency, elements: r.elements,
  review_status: r.review_status, has_safety_note: Boolean(r.safety && r.safety.length),
});

// On the server, questions go to Rishi (the AI agent), which itself falls back to the search model.
export function ask(question, lang, profile) {
  return withFallback(
    () => call('/api/rishi', { method: 'POST', body: JSON.stringify({ question, lang, profile: profile || {} }) }, 60000),
    () => engine.answer(question),
  );
}

export function practices({ q = '', category = null, dataset = null } = {}) {
  const params = new URLSearchParams();
  if (q) params.set('q', q);
  if (category) params.set('category', category);
  if (dataset) params.set('dataset', dataset);
  return withFallback(
    () => call('/api/practices?' + params.toString()),
    () => {
      let rows = q.trim()
        ? engine.search(q, { top: 200, category }).map(([r]) => r)
        : engine.allRecords().filter((r) => !category || r.category === category);
      if (dataset) rows = rows.filter((r) => r.dataset === dataset);
      return rows.map(brief);
    },
  );
}

export function practice(id) {
  return withFallback(() => call('/api/practices/' + encodeURIComponent(id)), () => engine.getRecord(id));
}

export function problems() {
  return withFallback(
    () => call('/api/problems'),
    () => {
      const groups = new Map();
      for (const r of engine.allRecords()) {
        if (r.dataset !== 'kavach') continue;
        if (!groups.has(r.problem)) groups.set(r.problem, { problem: r.problem, type: r.problem_type, remedies: [] });
        groups.get(r.problem).remedies.push(brief(r));
      }
      return [...groups.values()];
    },
  );
}

export function soilTests() {
  return withFallback(
    () => call('/api/soil-tests'),
    () => engine.allRecords().filter((r) => r.category === 'soil_test').map(brief),
  );
}
