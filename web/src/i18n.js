// UI text in English, Marathi and Hindi. Practice content comes from the datasets (English).
export const LANGS = [
  { id: 'mr', label: 'मराठी', speech: 'mr-IN' },
  { id: 'hi', label: 'हिंदी', speech: 'hi-IN' },
  { id: 'en', label: 'English', speech: 'en-IN' },
];

const S = {
  appName: { en: 'Krushi Ratan', mr: 'कृषी रत्न', hi: 'कृषि रत्न' },
  tagline: {
    en: 'Ancestral farming wisdom, answered in your language.',
    mr: 'पारंपरिक शेती ज्ञान, तुमच्या भाषेत.',
    hi: 'पारंपरिक खेती ज्ञान, आपकी भाषा में.',
  },
  chooseLang: { en: 'Choose language', mr: 'भाषा निवडा', hi: 'भाषा चुनें' },
  navHome: { en: 'Home', mr: 'मुख्य', hi: 'होम' },
  navAsk: { en: 'Ask', mr: 'विचारा', hi: 'पूछें' },
  navProblems: { en: 'Crop problem', mr: 'पीक समस्या', hi: 'फसल समस्या' },
  navLibrary: { en: 'Library', mr: 'ग्रंथालय', hi: 'ग्रंथालय' },
  navSoil: { en: 'Soil test', mr: 'माती परीक्षण', hi: 'मिट्टी जाँच' },
  greeting: { en: 'Namaste', mr: 'नमस्कार', hi: 'नमस्ते' },
  askCardTitle: { en: 'Ask Rishi anything', mr: 'ऋषीला काहीही विचारा', hi: 'ऋषि से कुछ भी पूछें' },
  askCardSub: {
    en: 'Pests, soil, water, nutrients. Type or speak.',
    mr: 'कीड, माती, पाणी, खत. लिहा किंवा बोला.',
    hi: 'कीट, मिट्टी, पानी, खाद. लिखें या बोलें.',
  },
  whatToDo: { en: 'What do you need today?', mr: 'आज काय हवे आहे?', hi: 'आज क्या चाहिए?' },
  tileProblems: { en: 'Fix a pest or disease', mr: 'कीड किंवा रोग उपाय', hi: 'कीट या रोग का उपाय' },
  tileNutrient: { en: 'Feed my soil', mr: 'मातीला पोषण', hi: 'मिट्टी को पोषण' },
  tileSoil: { en: 'Test my soil', mr: 'माती तपासा', hi: 'मिट्टी जाँचें' },
  tileWater: { en: 'Save water', mr: 'पाणी वाचवा', hi: 'पानी बचाएँ' },
  granths: { en: 'Knowledge granths', mr: 'ज्ञान ग्रंथ', hi: 'ज्ञान ग्रंथ' },
  practicesCount: { en: 'practices', mr: 'पद्धती', hi: 'पद्धतियाँ' },
  modelLine: {
    en: 'Search model trained on {n} practices: finds a right practice first for {t1}% of test questions.',
    mr: '{n} पद्धतींवर प्रशिक्षित शोध मॉडेल: {t1}% चाचणी प्रश्नांना पहिल्याच उत्तरात योग्य पद्धत.',
    hi: '{n} पद्धतियों पर प्रशिक्षित खोज मॉडल: {t1}% परीक्षण सवालों में पहला जवाब सही.',
  },
  askTitle: { en: 'Ask Rishi', mr: 'ऋषीला विचारा', hi: 'ऋषि से पूछें' },
  askHint: { en: 'Type your question…', mr: 'तुमचा प्रश्न लिहा…', hi: 'अपना सवाल लिखें…' },
  askWelcome: {
    en: 'Namaste! Ask about a pest, a disease, your soil or water. I answer from the Krushi Ratan granths and show where the answer comes from.',
    mr: 'नमस्कार! कीड, रोग, माती किंवा पाण्याबद्दल विचारा. मी कृषी रत्न ग्रंथांतून उत्तर देतो आणि स्रोत दाखवतो.',
    hi: 'नमस्ते! कीट, रोग, मिट्टी या पानी के बारे में पूछिए. मैं कृषि रत्न ग्रंथों से जवाब देता हूँ और स्रोत दिखाता हूँ.',
  },
  thinking: { en: 'Searching the granths…', mr: 'ग्रंथ शोधत आहे…', hi: 'ग्रंथ खोज रहा है…' },
  listening: { en: 'Listening… speak now', mr: 'ऐकत आहे… आता बोला', hi: 'सुन रहा है… अब बोलिए' },
  micBlocked: {
    en: 'The microphone is not available here. Please type your question.',
    mr: 'येथे माईक उपलब्ध नाही. कृपया प्रश्न लिहा.',
    hi: 'यहाँ माइक उपलब्ध नहीं है. कृपया सवाल लिखें.',
  },
  notFound: {
    en: "I couldn't find a matching practice in the granths. Try other words, or call the Kisan Call Centre on 1800-180-1551 (free).",
    mr: 'ग्रंथांमध्ये जुळणारी पद्धत सापडली नाही. दुसरे शब्द वापरा किंवा किसान कॉल सेंटर 1800-180-1551 (मोफत) वर फोन करा.',
    hi: 'ग्रंथों में मिलती पद्धति नहीं मिली. दूसरे शब्द आज़माएँ या किसान कॉल सेंटर 1800-180-1551 (निःशुल्क) पर फ़ोन करें.',
  },
  topic: { en: 'Topic', mr: 'विषय', hi: 'विषय' },
  match: { en: 'sure', mr: 'खात्री', hi: 'भरोसा' },
  alsoSee: { en: 'Also see', mr: 'हेही पहा', hi: 'यह भी देखें' },
  open: { en: 'Open', mr: 'उघडा', hi: 'खोलें' },
  problemsTitle: { en: 'What is wrong with your crop?', mr: 'पिकाला काय झाले आहे?', hi: 'फसल को क्या हुआ है?' },
  problemsSub: {
    en: 'Pick the problem to see natural remedies from Kavach-Mantra Granth.',
    mr: 'कवच-मंत्र ग्रंथातील नैसर्गिक उपाय पाहण्यासाठी समस्या निवडा.',
    hi: 'कवच-मंत्र ग्रंथ के प्राकृतिक उपाय देखने के लिए समस्या चुनें.',
  },
  pests: { en: 'Pests', mr: 'कीड', hi: 'कीट' },
  diseases: { en: 'Diseases', mr: 'रोग', hi: 'रोग' },
  remedies: { en: 'remedies', mr: 'उपाय', hi: 'उपाय' },
  remedy: { en: 'remedy', mr: 'उपाय', hi: 'उपाय' },
  libraryTitle: { en: 'Practice library', mr: 'पद्धती ग्रंथालय', hi: 'पद्धति ग्रंथालय' },
  search: { en: 'Search practices, pests, nutrients…', mr: 'पद्धती, कीड, खत शोधा…', hi: 'पद्धति, कीट, खाद खोजें…' },
  all: { en: 'All', mr: 'सर्व', hi: 'सभी' },
  noResults: { en: 'Nothing found. Try another word.', mr: 'काही सापडले नाही. दुसरा शब्द वापरा.', hi: 'कुछ नहीं मिला. दूसरा शब्द आज़माएँ.' },
  results: { en: 'results', mr: 'निकाल', hi: 'नतीजे' },
  soilTitle: { en: 'Test your soil', mr: 'तुमची माती तपासा', hi: 'अपनी मिट्टी जाँचें' },
  soilSub: {
    en: 'Methods from Bhumi Geeta. Start with the ones you can do at home.',
    mr: 'भूमी गीतेतील पद्धती. घरी करता येणाऱ्यांपासून सुरुवात करा.',
    hi: 'भूमि गीता की विधियाँ. घर पर होने वाली से शुरू करें.',
  },
  atHome: { en: 'At home or in the field', mr: 'घरी किंवा शेतात', hi: 'घर या खेत में' },
  inLab: { en: 'Lab and sensor methods', mr: 'प्रयोगशाळा व सेन्सर पद्धती', hi: 'लैब और सेंसर विधियाँ' },
  measures: { en: 'Measures', mr: 'मोजते', hi: 'मापता है' },
  back: { en: 'Back', mr: 'मागे', hi: 'वापस' },
  safety: { en: 'Safety first', mr: 'आधी सुरक्षा', hi: 'पहले सुरक्षा' },
  pending: { en: 'Pending agronomist review', mr: 'कृषी तज्ञ तपासणी बाकी', hi: 'कृषि विशेषज्ञ जाँच बाकी' },
  fromGranth: { en: 'From', mr: 'स्रोत', hi: 'स्रोत' },
  sources: { en: 'Source references', mr: 'संदर्भ', hi: 'संदर्भ' },
  englishOnly: {
    en: '',
    mr: 'ही माहिती सध्या इंग्रजीत आहे. मराठी भाषांतर लवकरच.',
    hi: 'यह जानकारी अभी अंग्रेज़ी में है. हिंदी अनुवाद जल्द.',
  },
  urgency: { en: 'Urgency', mr: 'तातडी', hi: 'तात्कालिकता' },
  rishiTag: { en: 'Rishi AI', mr: 'ऋषी AI', hi: 'ऋषि AI' },
  server: { en: 'Connected to Krushi Ratan server', mr: 'कृषी रत्न सर्व्हरशी जोडलेले', hi: 'कृषि रत्न सर्वर से जुड़ा' },
  device: { en: 'Works offline: model runs on this device', mr: 'ऑफलाइन चालते: मॉडेल या उपकरणावर', hi: 'ऑफ़लाइन चलता है: मॉडल इसी डिवाइस पर' },
  disclaimer: {
    en: 'Practices are from the Krushi Ratan datasets and are pending agronomist review. Try on a small patch first.',
    mr: 'पद्धती कृषी रत्न माहितीसंचातील असून कृषी तज्ञ तपासणी बाकी आहे. आधी लहान भागावर करून पहा.',
    hi: 'पद्धतियाँ कृषि रत्न डेटासेट से हैं और विशेषज्ञ जाँच बाकी है. पहले छोटे हिस्से पर आज़माएँ.',
  },
};

export const CATEGORY_LABELS = {
  pest: { en: 'Pest control', mr: 'कीड नियंत्रण', hi: 'कीट नियंत्रण' },
  disease: { en: 'Plant disease', mr: 'पीक रोग', hi: 'फसल रोग' },
  nutrient: { en: 'Soil health and nutrition', mr: 'माती आरोग्य व पोषण', hi: 'मिट्टी स्वास्थ्य और पोषण' },
  soil_test: { en: 'Soil testing', mr: 'माती परीक्षण', hi: 'मिट्टी जाँच' },
  water: { en: 'Water management', mr: 'पाणी व्यवस्थापन', hi: 'जल प्रबंधन' },
  system: { en: 'Farming system', mr: 'शेती पद्धत', hi: 'खेती प्रणाली' },
};

export const PROBLEM_LABELS = {
  Aphids: { mr: 'मावा', hi: 'माहू' },
  'Stem Borer': { mr: 'खोडकिडा', hi: 'तना छेदक' },
  Mealybugs: { mr: 'पिठ्या ढेकूण', hi: 'मिलीबग' },
  Whitefly: { mr: 'पांढरी माशी', hi: 'सफ़ेद मक्खी' },
  'Powdery Mildew': { mr: 'भुरी', hi: 'चूर्णिल आसिता' },
  'Downy Mildew': { mr: 'केवडा', hi: 'मृदुरोमिल आसिता' },
  'Rust Fungus': { mr: 'तांबेरा', hi: 'गेरुआ (रतुआ)' },
  'Blight (Early & Late)': { mr: 'करपा', hi: 'झुलसा' },
  Nematodes: { mr: 'सूत्रकृमी', hi: 'सूत्रकृमि' },
};

export const SUGGESTIONS = {
  en: ['Aphids on my chilli plants', 'White powder on grape leaves', 'How to make Jeevamrut', 'Is my soil salty?', 'Save rain water on dry land'],
  mr: ['मिरचीवर मावा आला आहे', 'द्राक्षावर भुरी रोग', 'जीवामृत कसे बनवायचे', 'माती खारट आहे का?', 'पावसाचे पाणी साठवण'],
  hi: ['मिर्च पर माहू लगा है', 'अंगूर पर चूर्णिल आसिता', 'जीवामृत कैसे बनाएँ', 'क्या मिट्टी खारी है?', 'बारिश का पानी कैसे बचाएँ'],
};

export function makeT(lang) {
  const t = (key, vars) => {
    const m = S[key];
    let s = m ? m[lang] ?? m.en : key;
    if (vars) for (const [k, v] of Object.entries(vars)) s = s.replace('{' + k + '}', String(v));
    return s;
  };
  t.cat = (id) => (CATEGORY_LABELS[id] ? CATEGORY_LABELS[id][lang] || CATEGORY_LABELS[id].en : id);
  t.problem = (name) => (lang !== 'en' && PROBLEM_LABELS[name] && PROBLEM_LABELS[name][lang]) || null;
  return t;
}
