import 'package:flutter/foundation.dart';

/// Current UI language: 'en', 'mr' (Marathi) or 'hi' (Hindi).
final ValueNotifier<String> appLang = ValueNotifier<String>('en');

const languages = <String, String>{
  'mr': 'मराठी',
  'hi': 'हिंदी',
  'en': 'English',
};

const Map<String, Map<String, String>> _strings = {
  'appName': {'en': 'Krushi Ratan', 'mr': 'कृषी रत्न', 'hi': 'कृषि रत्न'},
  'chooseLang': {
    'en': 'Choose your language',
    'mr': 'तुमची भाषा निवडा',
    'hi': 'अपनी भाषा चुनें'
  },
  'tagline': {
    'en': 'Your farming companion. Speak, snap, grow.',
    'mr': 'तुमचा शेतीचा साथीदार. बोला, फोटो काढा, पिकवा.',
    'hi': 'आपका खेती साथी. बोलिए, फोटो लीजिए, उगाइए.'
  },
  'start': {'en': 'Start', 'mr': 'सुरू करा', 'hi': 'शुरू करें'},
  'navHome': {'en': 'Home', 'mr': 'मुख्य', 'hi': 'होम'},
  'navAsk': {'en': 'Ask', 'mr': 'विचारा', 'hi': 'पूछें'},
  'navScan': {'en': 'Scan', 'mr': 'तपासा', 'hi': 'जाँचें'},
  'navLib': {'en': 'Remedies', 'mr': 'उपाय', 'hi': 'उपाय'},
  'navMarket': {'en': 'Market', 'mr': 'बाजार', 'hi': 'बाज़ार'},
  'greeting': {'en': 'Namaste', 'mr': 'नमस्कार', 'hi': 'नमस्ते'},
  'farmer': {'en': 'Ramesh', 'mr': 'रमेश', 'hi': 'रमेश'},
  'village': {
    'en': 'Junnar, Pune · 2.5 acres',
    'mr': 'जुन्नर, पुणे · २.५ एकर',
    'hi': 'जुन्नर, पुणे · 2.5 एकड़'
  },
  'tapToSpeak': {
    'en': 'Tap and ask anything',
    'mr': 'टॅप करा आणि काहीही विचारा',
    'hi': 'टैप करें और कुछ भी पूछें'
  },
  'tapToSpeakSub': {
    'en': 'Rishi answers in your language',
    'mr': 'ऋषी तुमच्या भाषेत उत्तर देतो',
    'hi': 'ऋषि आपकी भाषा में जवाब देता है'
  },
  'weatherAlert': {
    'en': 'Light rain likely Thursday. Hold the spray until Friday.',
    'mr': 'गुरुवारी हलक्या पावसाची शक्यता. फवारणी शुक्रवारपर्यंत थांबवा.',
    'hi': 'गुरुवार को हल्की बारिश की संभावना. छिड़काव शुक्रवार तक रोकें.'
  },
  'today': {'en': 'Today', 'mr': 'आज', 'hi': 'आज'},
  'whatToDo': {
    'en': 'What do you want to do?',
    'mr': 'तुम्हाला काय करायचे आहे?',
    'hi': 'आप क्या करना चाहते हैं?'
  },
  'tileScan': {'en': 'Check sick crop', 'mr': 'आजारी पीक तपासा', 'hi': 'बीमार फसल जाँचें'},
  'tileLib': {'en': 'Natural remedies', 'mr': 'नैसर्गिक उपाय', 'hi': 'प्राकृतिक उपाय'},
  'tileMarket': {'en': 'Mandi prices', 'mr': 'बाजारभाव', 'hi': 'मंडी भाव'},
  'tileAsk': {'en': 'Ask Rishi', 'mr': 'ऋषीला विचारा', 'hi': 'ऋषि से पूछें'},
  'myCrops': {'en': 'My crops', 'mr': 'माझी पिके', 'hi': 'मेरी फसलें'},
  'todayTask': {'en': "Today's task", 'mr': 'आजचे काम', 'hi': 'आज का काम'},
  'taskText': {
    'en': 'Jeevamrut batch is ready (day 5). Apply with irrigation to tomato plot.',
    'mr': 'जीवामृत तयार आहे (५ वा दिवस). टोमॅटोच्या प्लॉटला पाण्यासोबत द्या.',
    'hi': 'जीवामृत तैयार है (5वाँ दिन). टमाटर के खेत में सिंचाई के साथ दें.'
  },
  'markDone': {'en': 'Mark done', 'mr': 'झाले', 'hi': 'हो गया'},
  'done': {'en': 'Done', 'mr': 'पूर्ण', 'hi': 'पूरा'},
  'askTitle': {'en': 'Ask Rishi', 'mr': 'ऋषीला विचारा', 'hi': 'ऋषि से पूछें'},
  'askHint': {'en': 'Type your question…', 'mr': 'तुमचा प्रश्न लिहा…', 'hi': 'अपना सवाल लिखें…'},
  'listening': {'en': 'Listening…', 'mr': 'ऐकत आहे…', 'hi': 'सुन रहा है…'},
  'thinking': {'en': 'Rishi is thinking…', 'mr': 'ऋषी विचार करत आहे…', 'hi': 'ऋषि सोच रहा है…'},
  'askWelcome': {
    'en': 'Namaste! Ask me about pests, soil, water or prices. Hold the mic and speak, or tap a question below.',
    'mr': 'नमस्कार! कीड, माती, पाणी किंवा भावाबद्दल विचारा. माईक दाबून बोला किंवा खालील प्रश्न निवडा.',
    'hi': 'नमस्ते! कीट, मिट्टी, पानी या भाव के बारे में पूछिए. माइक दबाकर बोलिए या नीचे सवाल चुनिए.'
  },
  'source': {'en': 'Source', 'mr': 'स्रोत', 'hi': 'स्रोत'},
  'openRemedy': {'en': 'Open remedy', 'mr': 'उपाय पहा', 'hi': 'उपाय देखें'},
  'listen': {'en': 'Listen', 'mr': 'ऐका', 'hi': 'सुनें'},
  'scanTitle': {'en': 'Check your crop', 'mr': 'तुमचे पीक तपासा', 'hi': 'अपनी फसल जाँचें'},
  'scanSub': {
    'en': 'Take a clear photo of one affected leaf in daylight.',
    'mr': 'दिवसाच्या उजेडात एका बाधित पानाचा स्पष्ट फोटो घ्या.',
    'hi': 'दिन की रोशनी में एक प्रभावित पत्ते की साफ़ फोटो लें.'
  },
  'takePhoto': {'en': 'Take or upload photo', 'mr': 'फोटो घ्या / निवडा', 'hi': 'फोटो लें / चुनें'},
  'orTry': {'en': 'Or try a sample', 'mr': 'किंवा नमुना वापरा', 'hi': 'या नमूना आज़माएँ'},
  'analysing': {'en': 'Checking the leaf…', 'mr': 'पान तपासत आहे…', 'hi': 'पत्ता जाँच रहा है…'},
  'confidence': {'en': 'Confidence', 'mr': 'खात्री', 'hi': 'भरोसा'},
  'severity': {'en': 'Severity', 'mr': 'तीव्रता', 'hi': 'गंभीरता'},
  'whatToDoNow': {'en': 'What to do now', 'mr': 'आता काय करावे', 'hi': 'अब क्या करें'},
  'scanAgain': {'en': 'Check another', 'mr': 'दुसरे तपासा', 'hi': 'दूसरा जाँचें'},
  'libTitle': {'en': 'Natural remedies', 'mr': 'नैसर्गिक उपाय', 'hi': 'प्राकृतिक उपाय'},
  'search': {'en': 'Search remedies, pests, crops', 'mr': 'उपाय, कीड, पीक शोधा', 'hi': 'उपाय, कीट, फसल खोजें'},
  'all': {'en': 'All', 'mr': 'सर्व', 'hi': 'सभी'},
  'ingredients': {'en': 'You will need', 'mr': 'साहित्य', 'hi': 'सामग्री'},
  'steps': {'en': 'How to make', 'mr': 'कसे बनवायचे', 'hi': 'कैसे बनाएँ'},
  'use': {'en': 'How to use', 'mr': 'कसे वापरायचे', 'hi': 'कैसे इस्तेमाल करें'},
  'safety': {'en': 'Safety', 'mr': 'सावधानी', 'hi': 'सावधानी'},
  'noResults': {
    'en': 'No remedy found. Try another word or ask Rishi.',
    'mr': 'उपाय सापडला नाही. दुसरा शब्द वापरा किंवा ऋषीला विचारा.',
    'hi': 'उपाय नहीं मिला. दूसरा शब्द आज़माएँ या ऋषि से पूछें.'
  },
  'cost': {'en': 'Cost', 'mr': 'खर्च', 'hi': 'लागत'},
  'marketTitle': {'en': 'Mandi prices', 'mr': 'बाजारभाव', 'hi': 'मंडी भाव'},
  'marketSub': {
    'en': 'Modal price per quintal, last 7 days',
    'mr': 'प्रति क्विंटल सरासरी भाव, मागील ७ दिवस',
    'hi': 'प्रति क्विंटल मॉडल भाव, पिछले 7 दिन'
  },
  'sellAdvice': {'en': 'Selling advice', 'mr': 'विक्री सल्ला', 'hi': 'बिक्री सलाह'},
  'hold': {'en': 'Hold', 'mr': 'थांबा', 'hi': 'रुकें'},
  'sell': {'en': 'Good time to sell', 'mr': 'विक्रीची योग्य वेळ', 'hi': 'बेचने का सही समय'},
  'watch': {'en': 'Watch', 'mr': 'लक्ष ठेवा', 'hi': 'नज़र रखें'},
  'sample': {
    'en': 'Demo build: answers, scans and prices are sample data.',
    'mr': 'डेमो: उत्तरे, तपासणी आणि भाव नमुना माहिती आहे.',
    'hi': 'डेमो: जवाब, जाँच और भाव नमूना डेटा हैं.'
  },
  'voiceSoon': {
    'en': 'Voice playback connects to BHASHINI in the live app.',
    'mr': 'प्रत्यक्ष अॅपमध्ये आवाज BHASHINI द्वारे येईल.',
    'hi': 'असली ऐप में आवाज़ BHASHINI से आएगी.'
  },
  'pendingReview': {'en': 'Pending agronomist review', 'mr': 'तज्ञ तपासणी बाकी', 'hi': 'विशेषज्ञ जाँच बाकी'},
  'reviewed': {'en': 'Agronomist reviewed', 'mr': 'तज्ञांनी तपासले', 'hi': 'विशेषज्ञ द्वारा जाँचा'},
};

String t(String key) {
  final m = _strings[key];
  if (m == null) return key;
  return m[appLang.value] ?? m['en'] ?? key;
}

/// Pick a value from an {'en':..,'mr':..,'hi':..} map.
String tr(Map<String, String> m) => m[appLang.value] ?? m['en'] ?? '';
