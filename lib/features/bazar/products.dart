class Product {
  const Product(this.id, this.emoji, this.bn, this.en);
  final String id;
  final String emoji;
  final String bn;
  final String en;

  String name(String lang) => lang == 'bn' ? bn : en;
}

const kProducts = <Product>[
  // সবচেয়ে বেশি লাগে
  Product('rice', '🍚', 'চাল', 'Rice'),
  Product('chicken', '🐔', 'মুরগি', 'Chicken'),
  Product('fish', '🐟', 'মাছ', 'Fish'),
  Product('oil', '🛢️', 'তেল', 'Oil'),
  Product('potato', '🥔', 'আলু', 'Potato'),
  Product('onion', '🧅', 'পেঁয়াজ', 'Onion'),
  Product('chili', '🌶️', 'কাঁচা মরিচ', 'Green chili'),
  Product('egg', '🥚', 'ডিম', 'Egg'),
  Product('dal', '🥣', 'ডাল', 'Lentils'),
  Product('garlic', '🧄', 'রসুন', 'Garlic'),
  Product('ginger', '🫚', 'আদা', 'Ginger'),
  Product('salt', '🧂', 'লবণ', 'Salt'),
  Product('beef', '🥩', 'গরুর মাংস', 'Beef'),

  // মসলা
  Product('spice', '🌿', 'মসলা', 'Spices'),
  Product('chili_powder', '🔴', 'মরিচ গুঁড়া', 'Chili powder'),
  Product('turmeric', '🟡', 'হলুদ গুঁড়া', 'Turmeric powder'),
  Product('cumin', '🌰', 'জিরা', 'Cumin'),
  Product('coriander', '🌱', 'ধনিয়া গুঁড়া', 'Coriander powder'),
  Product('garam_masala', '🍂', 'গরম মসলা', 'Garam masala'),

  // সবজি
  Product('tomato', '🍅', 'টমেটো', 'Tomato'),
  Product('brinjal', '🍆', 'বেগুন', 'Brinjal'),
  Product('shak', '🍃', 'শাক', 'Leafy greens'),
  Product('veg', '🥗', 'সবজি', 'Vegetables'),
  Product('cauliflower', '🥦', 'ফুলকপি', 'Cauliflower'),
  Product('cabbage', '🥬', 'বাঁধাকপি', 'Cabbage'),
  Product('carrot', '🥕', 'গাজর', 'Carrot'),
  Product('cucumber', '🥒', 'শসা', 'Cucumber'),
  Product('pumpkin', '🎃', 'মিষ্টিকুমড়া', 'Pumpkin'),
  Product('lemon', '🍋', 'লেবু', 'Lemon'),

  // মুদি ও অন্যান্য
  Product('milk', '🥛', 'দুধ', 'Milk'),
  Product('flour', '🌾', 'আটা/ময়দা', 'Flour'),
  Product('sugar', '🥄', 'চিনি', 'Sugar'),
  Product('tea', '🍵', 'চা পাতা', 'Tea'),
  Product('bread', '🍞', 'পাউরুটি', 'Bread'),
  Product('banana', '🍌', 'কলা', 'Banana'),
  Product('biscuit', '🍪', 'বিস্কুট', 'Biscuit'),
  Product('dishwash', '🧽', 'ডিশ ওয়াশ', 'Dish wash'),
];

Product productById(String id) => kProducts.firstWhere((p) => p.id == id);

/// বাংলা বা ইংরেজি নাম মিলিয়ে পণ্য খোঁজে (না পেলে null)।
Product? productByName(String name) {
  final n = name.trim().toLowerCase();
  for (final p in kProducts) {
    if (p.bn == name.trim() || p.en.toLowerCase() == n) return p;
  }
  return null;
}
