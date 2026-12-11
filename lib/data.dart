// Sample data for the demo. In production this comes from the Sangam
// knowledge base (PostgreSQL + pgvector) through the FastAPI backend.
// All practice records here are sample content pending agronomist review.

import 'package:flutter/material.dart';

typedef L = Map<String, String>;

class Practice {
  final String id;
  final L name;
  final String category;
  final IconData icon;
  final L summary;
  final String source;
  final List<String> crops;
  final List<String> targets;
  final List<L> ingredients;
  final List<L> steps;
  final L use;
  final L safety;
  final String cost;
  final bool reviewed;
  const Practice({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.summary,
    required this.source,
    required this.crops,
    required this.targets,
    required this.ingredients,
    required this.steps,
    required this.use,
    required this.safety,
    required this.cost,
    this.reviewed = false,
  });
}

const categories = <String, L>{
  'soil': {'en': 'Soil health', 'mr': 'माती आरोग्य', 'hi': 'मिट्टी सेहत'},
  'pest': {'en': 'Pest control', 'mr': 'कीड नियंत्रण', 'hi': 'कीट नियंत्रण'},
  'disease': {'en': 'Disease', 'mr': 'रोग', 'hi': 'रोग'},
  'seed': {'en': 'Seed care', 'mr': 'बीज प्रक्रिया', 'hi': 'बीज उपचार'},
  'water': {'en': 'Water', 'mr': 'पाणी', 'hi': 'पानी'},
};

const practices = <Practice>[
  Practice(
    id: 'SG-0001',
    name: {'en': 'Jeevamrut', 'mr': 'जीवामृत', 'hi': 'जीवामृत'},
    category: 'soil',
    icon: Icons.grass,
    summary: {
      'en': 'Fermented microbial culture that wakes up soil life.',
      'mr': 'मातीतील जीवजंतू वाढवणारे आंबवलेले मिश्रण.',
      'hi': 'मिट्टी के जीवाणु बढ़ाने वाला किण्वित घोल.'
    },
    source: 'Natural farming practice (Maharashtra, Karnataka)',
    crops: ['all'],
    targets: ['soil', 'yield'],
    ingredients: [
      {'en': 'Desi cow dung, 10 kg', 'mr': 'देशी गायीचे शेण, १० किलो', 'hi': 'देसी गाय का गोबर, 10 किलो'},
      {'en': 'Cow urine, 5–10 litres', 'mr': 'गोमूत्र, ५–१० लिटर', 'hi': 'गोमूत्र, 5–10 लीटर'},
      {'en': 'Jaggery, 2 kg', 'mr': 'गूळ, २ किलो', 'hi': 'गुड़, 2 किलो'},
      {'en': 'Pulse flour (besan), 2 kg', 'mr': 'डाळीचे पीठ (बेसन), २ किलो', 'hi': 'दाल का आटा (बेसन), 2 किलो'},
      {'en': 'A handful of soil from the farm bund', 'mr': 'बांधावरील मूठभर माती', 'hi': 'मेड़ की मुट्ठी भर मिट्टी'},
      {'en': 'Water, 200 litres', 'mr': 'पाणी, २०० लिटर', 'hi': 'पानी, 200 लीटर'},
    ],
    steps: [
      {'en': 'Mix everything in a drum kept in shade.', 'mr': 'सर्व साहित्य सावलीतील ड्रममध्ये मिसळा.', 'hi': 'सब कुछ छाँव में रखे ड्रम में मिलाएँ.'},
      {'en': 'Stir clockwise twice a day.', 'mr': 'दिवसातून दोनदा घड्याळाच्या दिशेने ढवळा.', 'hi': 'दिन में दो बार घड़ी की दिशा में चलाएँ.'},
      {'en': 'Ready in 2 to 7 days.', 'mr': '२ ते ७ दिवसांत तयार.', 'hi': '2 से 7 दिन में तैयार.'},
    ],
    use: {
      'en': '200 litres per acre with irrigation water, every 15 days.',
      'mr': 'दर १५ दिवसांनी पाण्यासोबत २०० लिटर प्रति एकर.',
      'hi': 'हर 15 दिन, सिंचाई के साथ 200 लीटर प्रति एकड़.'
    },
    safety: {
      'en': 'Use within 7 days. Wear gloves while mixing.',
      'mr': '७ दिवसांत वापरा. मिसळताना हातमोजे घाला.',
      'hi': '7 दिन के भीतर इस्तेमाल करें. मिलाते समय दस्ताने पहनें.'
    },
    cost: '₹60–100 / acre',
    reviewed: true,
  ),
  Practice(
    id: 'SG-0002',
    name: {'en': 'Neemastra', 'mr': 'निमास्त्र', 'hi': 'नीमास्त्र'},
    category: 'pest',
    icon: Icons.eco,
    summary: {
      'en': 'Neem leaf brew against aphids, jassids and whitefly.',
      'mr': 'मावा, तुडतुडे आणि पांढऱ्या माशीवर कडुनिंबाचे द्रावण.',
      'hi': 'माहू, जैसिड और सफ़ेद मक्खी के लिए नीम का घोल.'
    },
    source: 'Natural farming practice',
    crops: ['tomato', 'chilli', 'cotton', 'brinjal'],
    targets: ['aphid', 'whitefly', 'jassid', 'sucking pests'],
    ingredients: [
      {'en': 'Crushed neem leaves, 5 kg', 'mr': 'कुटलेली कडुनिंबाची पाने, ५ किलो', 'hi': 'कुटी नीम पत्तियाँ, 5 किलो'},
      {'en': 'Cow urine, 5 litres', 'mr': 'गोमूत्र, ५ लिटर', 'hi': 'गोमूत्र, 5 लीटर'},
      {'en': 'Cow dung, 1 kg', 'mr': 'शेण, १ किलो', 'hi': 'गोबर, 1 किलो'},
      {'en': 'Water, 100 litres', 'mr': 'पाणी, १०० लिटर', 'hi': 'पानी, 100 लीटर'},
    ],
    steps: [
      {'en': 'Soak all ingredients together in a drum.', 'mr': 'सर्व साहित्य ड्रममध्ये भिजवा.', 'hi': 'सारी सामग्री ड्रम में भिगोएँ.'},
      {'en': 'Cover and keep 24–48 hours, stirring twice a day.', 'mr': 'झाकून २४–४८ तास ठेवा, दिवसातून दोनदा ढवळा.', 'hi': 'ढककर 24–48 घंटे रखें, दिन में दो बार चलाएँ.'},
      {'en': 'Filter through a cloth.', 'mr': 'कापडाने गाळून घ्या.', 'hi': 'कपड़े से छान लें.'},
    ],
    use: {
      'en': 'Spray undiluted on leaves, both sides, in the evening.',
      'mr': 'संध्याकाळी पानांच्या दोन्ही बाजूंवर न मिसळता फवारा.',
      'hi': 'शाम को पत्तियों के दोनों ओर बिना मिलाए छिड़कें.'
    },
    safety: {
      'en': 'Do not spray before rain or in strong sun.',
      'mr': 'पावसापूर्वी किंवा कडक उन्हात फवारू नका.',
      'hi': 'बारिश से पहले या तेज़ धूप में न छिड़कें.'
    },
    cost: '₹0–50 / acre',
    reviewed: true,
  ),
  Practice(
    id: 'SG-0003',
    name: {'en': 'Sour buttermilk spray', 'mr': 'आंबट ताकाची फवारणी', 'hi': 'खट्टी छाछ का छिड़काव'},
    category: 'disease',
    icon: Icons.water_drop,
    summary: {
      'en': 'Traditional spray for fungal leaf spots and powdery mildew.',
      'mr': 'बुरशीजन्य ठिपके आणि भुरी रोगावर पारंपरिक फवारणी.',
      'hi': 'फफूंद के धब्बे और चूर्णिल आसिता के लिए पारंपरिक छिड़काव.'
    },
    source: 'Traditional practice, Tamil Nadu and Maharashtra',
    crops: ['tomato', 'chilli', 'grape', 'onion'],
    targets: ['early blight', 'leaf spot', 'powdery mildew', 'fungus'],
    ingredients: [
      {'en': 'Buttermilk soured 5–7 days, 5 litres', 'mr': '५–७ दिवस आंबवलेले ताक, ५ लिटर', 'hi': '5–7 दिन खट्टी की छाछ, 5 लीटर'},
      {'en': 'Water, 100 litres', 'mr': 'पाणी, १०० लिटर', 'hi': 'पानी, 100 लीटर'},
    ],
    steps: [
      {'en': 'Keep buttermilk in a covered pot until sour.', 'mr': 'ताक झाकून आंबट होईपर्यंत ठेवा.', 'hi': 'छाछ को ढककर खट्टी होने तक रखें.'},
      {'en': 'Mix with water and filter.', 'mr': 'पाण्यात मिसळून गाळा.', 'hi': 'पानी में मिलाकर छान लें.'},
    ],
    use: {
      'en': 'Spray on affected plants every 7 days, 2–3 times.',
      'mr': 'बाधित झाडांवर दर ७ दिवसांनी, २–३ वेळा फवारा.',
      'hi': 'प्रभावित पौधों पर हर 7 दिन, 2–3 बार छिड़कें.'
    },
    safety: {
      'en': 'Test on a few plants first; strong mixes can scorch tender leaves.',
      'mr': 'आधी काही झाडांवर चाचणी घ्या; जास्त तीव्र द्रावण कोवळी पाने जाळू शकते.',
      'hi': 'पहले कुछ पौधों पर आज़माएँ; तेज़ घोल नई पत्तियाँ जला सकता है.'
    },
    cost: '₹30–60 / acre',
  ),
  Practice(
    id: 'SG-0004',
    name: {'en': 'Beejamrut', 'mr': 'बीजामृत', 'hi': 'बीजामृत'},
    category: 'seed',
    icon: Icons.spa,
    summary: {
      'en': 'Seed and seedling dip that protects against soil-borne disease.',
      'mr': 'मातीतून होणाऱ्या रोगांपासून बीज व रोपांचे संरक्षण.',
      'hi': 'मिट्टी जनित रोगों से बीज और पौध की सुरक्षा.'
    },
    source: 'Natural farming practice',
    crops: ['all'],
    targets: ['seed', 'damping off', 'wilt'],
    ingredients: [
      {'en': 'Cow dung, 5 kg', 'mr': 'शेण, ५ किलो', 'hi': 'गोबर, 5 किलो'},
      {'en': 'Cow urine, 5 litres', 'mr': 'गोमूत्र, ५ लिटर', 'hi': 'गोमूत्र, 5 लीटर'},
      {'en': 'Lime (chuna), 50 g', 'mr': 'चुना, ५० ग्रॅम', 'hi': 'चूना, 50 ग्राम'},
      {'en': 'A handful of soil', 'mr': 'मूठभर माती', 'hi': 'मुट्ठी भर मिट्टी'},
      {'en': 'Water, 20 litres', 'mr': 'पाणी, २० लिटर', 'hi': 'पानी, 20 लीटर'},
    ],
    steps: [
      {'en': 'Tie dung in a cloth and hang it in the water overnight.', 'mr': 'शेण कापडात बांधून रात्रभर पाण्यात टांगा.', 'hi': 'गोबर कपड़े में बाँधकर रात भर पानी में लटकाएँ.'},
      {'en': 'Squeeze the bag, add urine, lime and soil, stir.', 'mr': 'पिशवी पिळा, गोमूत्र, चुना व माती घालून ढवळा.', 'hi': 'पोटली निचोड़ें, गोमूत्र, चूना और मिट्टी डालकर चलाएँ.'},
    ],
    use: {
      'en': 'Coat seeds, dry in shade and sow. Dip seedling roots before transplanting.',
      'mr': 'बियांना लावा, सावलीत वाळवा व पेरा. लावणीपूर्वी रोपांची मुळे बुडवा.',
      'hi': 'बीजों पर लगाएँ, छाँव में सुखाकर बोएँ. रोपाई से पहले पौध की जड़ें डुबोएँ.'
    },
    safety: {'en': 'Use within 48 hours.', 'mr': '४८ तासांत वापरा.', 'hi': '48 घंटे के भीतर इस्तेमाल करें.'},
    cost: '₹20 / acre',
    reviewed: true,
  ),
  Practice(
    id: 'SG-0005',
    name: {'en': 'Agniastra', 'mr': 'अग्निअस्त्र', 'hi': 'अग्निअस्त्र'},
    category: 'pest',
    icon: Icons.local_fire_department,
    summary: {
      'en': 'Strong brew for stem borers, fruit borers and caterpillars.',
      'mr': 'खोडकिडा, फळ पोखरणारी अळी व अळ्यांसाठी तीव्र द्रावण.',
      'hi': 'तना छेदक, फल छेदक और इल्लियों के लिए तेज़ घोल.'
    },
    source: 'Natural farming practice',
    crops: ['brinjal', 'tomato', 'chilli', 'cotton'],
    targets: ['borer', 'caterpillar', 'fruit borer'],
    ingredients: [
      {'en': 'Cow urine, 10 litres', 'mr': 'गोमूत्र, १० लिटर', 'hi': 'गोमूत्र, 10 लीटर'},
      {'en': 'Crushed neem leaves, 2 kg', 'mr': 'कुटलेली कडुनिंबाची पाने, २ किलो', 'hi': 'कुटी नीम पत्तियाँ, 2 किलो'},
      {'en': 'Green chilli paste, 500 g', 'mr': 'हिरव्या मिरचीचा ठेचा, ५०० ग्रॅम', 'hi': 'हरी मिर्च का पेस्ट, 500 ग्राम'},
      {'en': 'Garlic paste, 500 g', 'mr': 'लसूण ठेचा, ५०० ग्रॅम', 'hi': 'लहसुन पेस्ट, 500 ग्राम'},
    ],
    steps: [
      {'en': 'Boil everything until it reduces a little; cool for 48 hours.', 'mr': 'सर्व उकळा, थोडे आटू द्या; ४८ तास थंड करा.', 'hi': 'सब उबालें, थोड़ा कम होने दें; 48 घंटे ठंडा करें.'},
      {'en': 'Filter through a cloth.', 'mr': 'कापडाने गाळा.', 'hi': 'कपड़े से छानें.'},
    ],
    use: {
      'en': '2–3 litres in 100 litres of water. Spray in the evening.',
      'mr': '१०० लिटर पाण्यात २–३ लिटर. संध्याकाळी फवारा.',
      'hi': '100 लीटर पानी में 2–3 लीटर. शाम को छिड़कें.'
    },
    safety: {
      'en': 'Irritates eyes and skin. Wear a mask, gloves and full sleeves.',
      'mr': 'डोळे व त्वचेला जळजळ होते. मास्क, हातमोजे व पूर्ण बाह्यांचे कपडे घाला.',
      'hi': 'आँख और त्वचा में जलन. मास्क, दस्ताने और पूरी बाँह के कपड़े पहनें.'
    },
    cost: '₹80–120 / acre',
  ),
  Practice(
    id: 'SG-0006',
    name: {'en': 'Zai pits', 'mr': 'झाई खड्डे', 'hi': 'ज़ाई गड्ढे'},
    category: 'water',
    icon: Icons.blur_circular,
    summary: {
      'en': 'Small manure-filled pits that catch rain on dry, hard land.',
      'mr': 'कोरड्या कठीण जमिनीत पावसाचे पाणी धरणारे खताने भरलेले छोटे खड्डे.',
      'hi': 'सूखी सख़्त ज़मीन पर बारिश रोकने वाले खाद भरे छोटे गड्ढे.'
    },
    source: 'Traditional practice, West Africa (Sahel)',
    crops: ['millet', 'sorghum', 'pulses'],
    targets: ['drought', 'water', 'hard soil'],
    ingredients: [
      {'en': 'Compost or FYM, 1–2 handfuls per pit', 'mr': 'कंपोस्ट/शेणखत, प्रति खड्डा १–२ मूठ', 'hi': 'कम्पोस्ट/गोबर खाद, प्रति गड्ढा 1–2 मुट्ठी'},
    ],
    steps: [
      {'en': 'Dig pits 20–30 cm wide and 10–15 cm deep, about 80 cm apart.', 'mr': '२०–३० सेमी रुंद, १०–१५ सेमी खोल खड्डे, सुमारे ८० सेमी अंतरावर.', 'hi': '20–30 सेमी चौड़े, 10–15 सेमी गहरे गड्ढे, लगभग 80 सेमी दूरी पर.'},
      {'en': 'Put manure in each pit and pile the soil on the downhill side.', 'mr': 'प्रत्येक खड्ड्यात खत टाका आणि माती उताराच्या बाजूला ठेवा.', 'hi': 'हर गड्ढे में खाद डालें और मिट्टी ढलान की ओर रखें.'},
    ],
    use: {
      'en': 'Dig before the rains; sow seeds in the pits after first rain.',
      'mr': 'पावसापूर्वी खणा; पहिल्या पावसानंतर खड्ड्यात पेरा.',
      'hi': 'बारिश से पहले खोदें; पहली बारिश के बाद गड्ढों में बोएँ.'
    },
    safety: {'en': 'None special.', 'mr': 'विशेष सावधानी नाही.', 'hi': 'कोई विशेष सावधानी नहीं.'},
    cost: 'Labour only',
  ),
];

Practice practiceById(String id) => practices.firstWhere((p) => p.id == id);

class Diagnosis {
  final L crop;
  final L disease;
  final double confidence;
  final L severity;
  final Color tone;
  final L cause;
  final List<L> actions;
  final String practiceId;
  const Diagnosis({
    required this.crop,
    required this.disease,
    required this.confidence,
    required this.severity,
    required this.tone,
    required this.cause,
    required this.actions,
    required this.practiceId,
  });
}

const diagnoses = <Diagnosis>[
  Diagnosis(
    crop: {'en': 'Tomato', 'mr': 'टोमॅटो', 'hi': 'टमाटर'},
    disease: {'en': 'Early blight', 'mr': 'लवकर येणारा करपा', 'hi': 'अगेती झुलसा'},
    confidence: 0.91,
    severity: {'en': 'Moderate', 'mr': 'मध्यम', 'hi': 'मध्यम'},
    tone: Color(0xFFE08A1E),
    cause: {
      'en': 'Fungus (Alternaria). Brown spots with rings, starting on lower leaves.',
      'mr': 'बुरशी (अल्टरनेरिया). खालच्या पानांवर वर्तुळाकार तपकिरी ठिपके.',
      'hi': 'फफूंद (अल्टरनेरिया). निचली पत्तियों पर छल्लेदार भूरे धब्बे.'
    },
    actions: [
      {'en': 'Pick off and burn the spotted lower leaves.', 'mr': 'ठिपके असलेली खालची पाने काढून जाळा.', 'hi': 'धब्बेदार निचली पत्तियाँ तोड़कर जला दें.'},
      {'en': 'Spray sour buttermilk every 7 days.', 'mr': 'दर ७ दिवसांनी आंबट ताक फवारा.', 'hi': 'हर 7 दिन खट्टी छाछ छिड़कें.'},
      {'en': 'Water at the base, not on leaves.', 'mr': 'पानांवर नव्हे, खोडाजवळ पाणी द्या.', 'hi': 'पत्तियों पर नहीं, जड़ में पानी दें.'},
    ],
    practiceId: 'SG-0003',
  ),
  Diagnosis(
    crop: {'en': 'Chilli', 'mr': 'मिरची', 'hi': 'मिर्च'},
    disease: {'en': 'Aphids and whitefly', 'mr': 'मावा व पांढरी माशी', 'hi': 'माहू और सफ़ेद मक्खी'},
    confidence: 0.86,
    severity: {'en': 'Early stage', 'mr': 'सुरुवातीची अवस्था', 'hi': 'शुरुआती अवस्था'},
    tone: Color(0xFF3F8F3A),
    cause: {
      'en': 'Sucking insects under the leaves. They can spread leaf curl virus.',
      'mr': 'पानांखाली रस शोषणारे कीटक. ते पर्णगुच्छ विषाणू पसरवू शकतात.',
      'hi': 'पत्तियों के नीचे रस चूसने वाले कीट. ये पत्ती मोड़ वायरस फैला सकते हैं.'
    },
    actions: [
      {'en': 'Spray Neemastra on both sides of leaves.', 'mr': 'पानांच्या दोन्ही बाजूंवर निमास्त्र फवारा.', 'hi': 'पत्तियों के दोनों ओर नीमास्त्र छिड़कें.'},
      {'en': 'Hang 10 yellow sticky traps per acre.', 'mr': 'एकरी १० पिवळे चिकट सापळे लावा.', 'hi': 'प्रति एकड़ 10 पीले चिपचिपे जाल लगाएँ.'},
      {'en': 'Remove plants with curled leaves early.', 'mr': 'पाने गुंडाळलेली झाडे लवकर काढा.', 'hi': 'मुड़ी पत्तियों वाले पौधे जल्दी हटाएँ.'},
    ],
    practiceId: 'SG-0002',
  ),
  Diagnosis(
    crop: {'en': 'Brinjal', 'mr': 'वांगी', 'hi': 'बैंगन'},
    disease: {'en': 'Shoot and fruit borer', 'mr': 'शेंडा व फळ पोखरणारी अळी', 'hi': 'तना और फल छेदक'},
    confidence: 0.78,
    severity: {'en': 'High', 'mr': 'जास्त', 'hi': 'ज़्यादा'},
    tone: Color(0xFFC8402E),
    cause: {
      'en': 'Caterpillar bores into tender shoots and fruit, which wilt and rot.',
      'mr': 'अळी कोवळे शेंडे व फळे पोखरते, ते सुकतात व सडतात.',
      'hi': 'इल्ली नई टहनियों और फलों में घुसती है, जो मुरझाकर सड़ते हैं.'
    },
    actions: [
      {'en': 'Cut and destroy wilted shoots and holed fruit weekly.', 'mr': 'सुकलेले शेंडे व छिद्र असलेली फळे दर आठवड्याला कापून नष्ट करा.', 'hi': 'मुरझाई टहनियाँ और छेद वाले फल हर हफ़्ते काटकर नष्ट करें.'},
      {'en': 'Spray Agniastra in the evening.', 'mr': 'संध्याकाळी अग्निअस्त्र फवारा.', 'hi': 'शाम को अग्निअस्त्र छिड़कें.'},
      {'en': 'Set 5 pheromone traps per acre.', 'mr': 'एकरी ५ कामगंध सापळे लावा.', 'hi': 'प्रति एकड़ 5 फेरोमोन जाल लगाएँ.'},
    ],
    practiceId: 'SG-0005',
  ),
];

class MandiItem {
  final L crop;
  final String market;
  final List<int> prices; // last 7 days, ₹/quintal
  final String advice; // sell | hold | watch
  final L reason;
  const MandiItem(this.crop, this.market, this.prices, this.advice, this.reason);
}

const mandi = <MandiItem>[
  MandiItem({'en': 'Onion', 'mr': 'कांदा', 'hi': 'प्याज़'}, 'Lasalgaon', [1720, 1760, 1810, 1790, 1850, 1900, 1940], 'sell', {
    'en': 'Up 13% this week. Arrivals expected to rise next week.',
    'mr': 'या आठवड्यात १३% वाढ. पुढील आठवड्यात आवक वाढण्याची शक्यता.',
    'hi': 'इस हफ़्ते 13% ऊपर. अगले हफ़्ते आवक बढ़ने की संभावना.'
  }),
  MandiItem({'en': 'Tomato', 'mr': 'टोमॅटो', 'hi': 'टमाटर'}, 'Narayangaon', [1600, 1540, 1480, 1450, 1400, 1380, 1350], 'hold', {
    'en': 'Falling for 7 days. Many farms in the area are harvesting now.',
    'mr': '७ दिवस घसरण. परिसरात सध्या मोठी काढणी सुरू आहे.',
    'hi': '7 दिन से गिरावट. इलाक़े में अभी बहुत कटाई हो रही है.'
  }),
  MandiItem({'en': 'Soybean', 'mr': 'सोयाबीन', 'hi': 'सोयाबीन'}, 'Latur', [4420, 4400, 4450, 4430, 4460, 4440, 4470], 'watch', {
    'en': 'Steady. Close to the support price.',
    'mr': 'स्थिर. हमीभावाच्या जवळ.',
    'hi': 'स्थिर. समर्थन मूल्य के पास.'
  }),
  MandiItem({'en': 'Tur (pigeon pea)', 'mr': 'तूर', 'hi': 'अरहर (तूर)'}, 'Akola', [7050, 7100, 7080, 7150, 7200, 7180, 7250], 'watch', {
    'en': 'Slowly rising. Check again in a week.',
    'mr': 'हळूहळू वाढ. आठवड्याने पुन्हा पहा.',
    'hi': 'धीरे-धीरे बढ़त. एक हफ़्ते बाद फिर देखें.'
  }),
  MandiItem({'en': 'Cotton', 'mr': 'कापूस', 'hi': 'कपास'}, 'Jalgaon', [7300, 7280, 7250, 7260, 7220, 7200, 7190], 'hold', {
    'en': 'Slightly down. Store dry if you can.',
    'mr': 'थोडी घसरण. शक्य असल्यास कोरडे साठवा.',
    'hi': 'थोड़ी गिरावट. हो सके तो सूखा भंडारण करें.'
  }),
];

/// Canned advisor answers, matched by keyword. In production this is the
/// RAG pipeline: retrieve validated Sangam records, then generate with citations.
class Answer {
  final List<String> keywords;
  final L text;
  final String? practiceId;
  const Answer(this.keywords, this.text, this.practiceId);
}

const answers = <Answer>[
  Answer(['spot', 'blight', 'करपा', 'ठिपके', 'धब्बे', 'झुलसा', 'fungus', 'बुरशी', 'फफूंद'], {
    'en': 'Brown spots with rings on lower tomato leaves usually mean early blight, a fungus. Remove the spotted leaves, water at the base, and spray sour buttermilk (5 L in 100 L water) every 7 days. If spots reach the fruit, send me a photo from the Scan tab.',
    'mr': 'टोमॅटोच्या खालच्या पानांवर वर्तुळाकार तपकिरी ठिपके म्हणजे बहुधा लवकर येणारा करपा (बुरशी). ठिपके असलेली पाने काढा, खोडाजवळ पाणी द्या आणि दर ७ दिवसांनी आंबट ताक (१०० लिटर पाण्यात ५ लिटर) फवारा. फळांवर ठिपके दिसल्यास तपासा टॅबमधून फोटो पाठवा.',
    'hi': 'टमाटर की निचली पत्तियों पर छल्लेदार भूरे धब्बे आमतौर पर अगेती झुलसा (फफूंद) होते हैं. धब्बेदार पत्तियाँ हटाएँ, जड़ में पानी दें और हर 7 दिन खट्टी छाछ (100 लीटर पानी में 5 लीटर) छिड़कें. फल पर धब्बे दिखें तो जाँचें टैब से फोटो भेजें.'
  }, 'SG-0003'),
  Answer(['aphid', 'whitefly', 'pest', 'insect', 'मावा', 'माशी', 'कीड', 'माहू', 'मक्खी', 'कीट'], {
    'en': 'For aphids and whitefly, spray Neemastra in the evening on both sides of the leaves. It costs almost nothing to make: 5 kg neem leaves, 5 L cow urine and 1 kg dung in 100 L water, kept 24–48 hours. Add yellow sticky traps to catch whitefly.',
    'mr': 'मावा व पांढऱ्या माशीसाठी संध्याकाळी पानांच्या दोन्ही बाजूंवर निमास्त्र फवारा. खर्च जवळपास शून्य: ५ किलो कडुनिंबाची पाने, ५ लिटर गोमूत्र व १ किलो शेण १०० लिटर पाण्यात, २४–४८ तास ठेवा. पांढऱ्या माशीसाठी पिवळे चिकट सापळे लावा.',
    'hi': 'माहू और सफ़ेद मक्खी के लिए शाम को पत्तियों के दोनों ओर नीमास्त्र छिड़कें. बनाने में लगभग कोई ख़र्च नहीं: 5 किलो नीम पत्ती, 5 लीटर गोमूत्र और 1 किलो गोबर 100 लीटर पानी में, 24–48 घंटे रखें. सफ़ेद मक्खी के लिए पीले चिपचिपे जाल लगाएँ.'
  }, 'SG-0002'),
  Answer(['soil', 'fertil', 'yield', 'माती', 'खत', 'मिट्टी', 'खाद', 'उत्पादन'], {
    'en': 'To bring life back to your soil, apply Jeevamrut: 200 L per acre with irrigation every 15 days. Keep the soil covered with crop residue (mulch) so it holds moisture. Most farmers see softer, darker soil within one season.',
    'mr': 'मातीत पुन्हा जीव आणण्यासाठी जीवामृत द्या: दर १५ दिवसांनी पाण्यासोबत एकरी २०० लिटर. ओलावा टिकवण्यासाठी माती पिकांच्या अवशेषांनी (आच्छादन) झाकून ठेवा.',
    'hi': 'मिट्टी में फिर से जान लाने के लिए जीवामृत दें: हर 15 दिन सिंचाई के साथ 200 लीटर प्रति एकड़. नमी बचाने के लिए मिट्टी को फसल अवशेष (मल्च) से ढककर रखें.'
  }, 'SG-0001'),
  Answer(['price', 'sell', 'onion', 'भाव', 'विक्री', 'कांदा', 'बेच', 'प्याज़', 'प्याज'], {
    'en': 'Onion at Lasalgaon is ₹1,940 per quintal today, up 13% this week. Arrivals usually rise in the coming days, so this is a good window to sell part of your stock. Open the Market tab for other crops.',
    'mr': 'लासलगावला आज कांदा ₹१,९४० प्रति क्विंटल, या आठवड्यात १३% वाढ. पुढील दिवसांत आवक वाढते, म्हणून काही माल आता विकणे योग्य. इतर पिकांसाठी बाजार टॅब पहा.',
    'hi': 'लासलगाँव में आज प्याज़ ₹1,940 प्रति क्विंटल, इस हफ़्ते 13% ऊपर. आने वाले दिनों में आवक बढ़ती है, इसलिए कुछ माल अभी बेचना ठीक है. बाकी फसलों के लिए बाज़ार टैब देखें.'
  }, null),
];

const fallbackAnswer = <String, String>{
  'en': "I don't have a checked answer for that yet. I've noted your question for our agronomy team. Meanwhile, you can call the Kisan Call Centre on 1800-180-1551 (free).",
  'mr': 'याचे तपासलेले उत्तर अजून माझ्याकडे नाही. तुमचा प्रश्न आमच्या कृषी तज्ञांकडे नोंदवला आहे. तोपर्यंत किसान कॉल सेंटर 1800-180-1551 (मोफत) वर फोन करा.',
  'hi': 'इसका जाँचा हुआ जवाब अभी मेरे पास नहीं है. आपका सवाल हमारी कृषि टीम को भेज दिया है. तब तक किसान कॉल सेंटर 1800-180-1551 (निःशुल्क) पर फ़ोन करें.'
};

const suggestions = <L>[
  {'en': 'Brown spots on tomato leaves', 'mr': 'टोमॅटोच्या पानांवर तपकिरी ठिपके', 'hi': 'टमाटर की पत्तियों पर भूरे धब्बे'},
  {'en': 'How to stop aphids on chilli?', 'mr': 'मिरचीवरील मावा कसा थांबवायचा?', 'hi': 'मिर्च पर माहू कैसे रोकें?'},
  {'en': 'How to improve my soil?', 'mr': 'माझी माती कशी सुधारू?', 'hi': 'अपनी मिट्टी कैसे सुधारें?'},
  {'en': 'Should I sell onion now?', 'mr': 'आता कांदा विकू का?', 'hi': 'क्या अभी प्याज़ बेचूँ?'},
];
