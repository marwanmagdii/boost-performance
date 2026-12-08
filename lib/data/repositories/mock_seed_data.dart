import 'package:flutter/material.dart';
import '../models/app_models.dart';

/// All mock dates are relative to DateTime.now() so statuses stay accurate over time.
abstract final class MockSeedData {
  static DateTime get _now => DateTime.now();

  static List<CarModel> cars() => [
        const CarModel(
          id: 'car_1',
          brand: 'Kia',
          model: 'Sportage',
          year: 2023,
          plate: 'س أ ر 4821',
          color: LocalizedText(ar: 'أبيض لؤلؤي', en: 'Pearl White'),
          odometerKm: 45600,
        ),
        const CarModel(
          id: 'car_2',
          brand: 'Hyundai',
          model: 'Elantra',
          year: 2021,
          plate: 'م ن ص 7390',
          color: LocalizedText(ar: 'فضي ميتاليك', en: 'Metallic Silver'),
          odometerKm: 78200,
        ),
      ];

  static List<MaintenanceItem> maintenanceItems() {
    final now = _now;
    return [
      // Kia Sportage 2023 (odometer 45,600)
      // Engine Oil: 36,000 + 10,000 = 46,000 -> 96% used (Due soon / amber). Updating to 46,500 turns it RED (500 km over).
      MaintenanceItem(
        id: 'm_1',
        carId: 'car_1',
        title: const LocalizedText(ar: 'زيت المحرك', en: 'Engine Oil'),
        isEngineOil: true,
        lastServiceKm: 36000,
        lastServiceDate: now.subtract(const Duration(days: 140)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),
      // Brake Pads: 25,400 + 20,000 = 45,400 -> 200 km over (Overdue / red).
      MaintenanceItem(
        id: 'm_2',
        carId: 'car_1',
        title: const LocalizedText(ar: 'تيل الفرامل', en: 'Brake Pads'),
        lastServiceKm: 25400,
        lastServiceDate: now.subtract(const Duration(days: 310)),
        intervalKm: 20000,
        intervalMonths: 18,
      ),
      MaintenanceItem(
        id: 'm_3',
        carId: 'car_1',
        title: const LocalizedText(ar: 'فلتر التكييف', en: 'Cabin Filter'),
        lastServiceKm: 40000,
        lastServiceDate: now.subtract(const Duration(days: 90)),
        intervalKm: 15000,
        intervalMonths: 12,
      ),
      MaintenanceItem(
        id: 'm_4',
        carId: 'car_1',
        title: const LocalizedText(ar: 'تبديل وترصيص الكاوتش', en: 'Tire Rotation'),
        lastServiceKm: 41000,
        lastServiceDate: now.subtract(const Duration(days: 60)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),

      // Hyundai Elantra 2021 (odometer 78,200)
      MaintenanceItem(
        id: 'm_5',
        carId: 'car_2',
        title: const LocalizedText(ar: 'زيت المحرك', en: 'Engine Oil'),
        isEngineOil: true,
        lastServiceKm: 75000,
        lastServiceDate: now.subtract(const Duration(days: 55)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),
      MaintenanceItem(
        id: 'm_6',
        carId: 'car_2',
        title: const LocalizedText(ar: 'تيل الفرامل', en: 'Brake Pads'),
        lastServiceKm: 60000,
        lastServiceDate: now.subtract(const Duration(days: 280)),
        intervalKm: 20000,
        intervalMonths: 18,
      ),
      MaintenanceItem(
        id: 'm_7',
        carId: 'car_2',
        title: const LocalizedText(ar: 'فلتر التكييف', en: 'Cabin Filter'),
        lastServiceKm: 65000,
        lastServiceDate: now.subtract(const Duration(days: 320)),
        intervalKm: 15000,
        intervalMonths: 12,
      ),
      MaintenanceItem(
        id: 'm_8',
        carId: 'car_2',
        title: const LocalizedText(ar: 'تبديل وترصيص الكاوتش', en: 'Tire Rotation'),
        lastServiceKm: 70000,
        lastServiceDate: now.subtract(const Duration(days: 150)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),
    ];
  }

  static List<ProductModel> products() => const [
        // OIL (4)
        ProductModel(
          id: 'p_1',
          name: LocalizedText(ar: 'زيت شل هيلكس ألترا 5W-30', en: 'Shell Helix Ultra 5W-30'),
          benefit: LocalizedText(
            ar: 'محرك أنعم وحماية كاملة لمسافة 10,000 كم في زحمة وحر مصر',
            en: 'Engine runs smoother for 10,000 km even in Cairo summer traffic',
          ),
          category: ProductCategory.oil,
          price: 1650,
          oldPrice: 1850,
          compatibleBrands: ['Kia', 'Hyundai', 'Toyota'],
          variants: [
            ProductVariant(id: 'v_1a', label: LocalizedText(ar: '4 لتر', en: '4 Liters'), stock: 12),
            ProductVariant(id: 'v_1b', label: LocalizedText(ar: '5 لتر', en: '5 Liters'), priceDelta: 350, stock: 6),
            ProductVariant(id: 'v_1c', label: LocalizedText(ar: '1 لتر', en: '1 Liter'), priceDelta: -1150, stock: 0),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'المدى', en: 'Range'), value: LocalizedText(ar: '10,000 كم', en: '10,000 km')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'اللزوجة', en: 'Viscosity'), value: LocalizedText(ar: '5W-30', en: '5W-30')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'التصنيف', en: 'Grade'), value: LocalizedText(ar: 'تخليقي بالكامل', en: 'Full Synthetic')),
            ProductSpec(icon: Icons.thermostat_rounded, label: LocalizedText(ar: 'الحرارة', en: 'Heat'), value: LocalizedText(ar: 'حماية عالية', en: 'High Temp')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'معيار API', en: 'API Standard'): LocalizedText(ar: 'API SP / ILSAC GF-6A', en: 'API SP / ILSAC GF-6A'),
            LocalizedText(ar: 'بلد المنشأ', en: 'Origin'): LocalizedText(ar: 'ألمانيا', en: 'Germany'),
            LocalizedText(ar: 'الضمان', en: 'Authenticity'): LocalizedText(ar: 'أصلي مختوم من Boost Performance', en: 'Sealed Genuine by Boost Performance'),
          },
          icon: Icons.oil_barrel_rounded,
          tintColor: Color(0xFFFFF3E0),
          initial: 'S',
        ),
        ProductModel(
          id: 'p_2',
          name: LocalizedText(ar: 'زيت موبيل 1 إكس 1 5W-40', en: 'Mobil 1 FS X1 5W-40'),
          benefit: LocalizedText(
            ar: 'يقلل استهلاك البنزين ويحافظ على نظافة الموتور مع السفر',
            en: 'Reduces wear and keeps high-mileage engines clean on highway trips',
          ),
          category: ProductCategory.oil,
          price: 1790,
          oldPrice: 1990,
          compatibleBrands: ['Kia', 'Hyundai', 'Nissan', 'MG'],
          variants: [
            ProductVariant(id: 'v_2a', label: LocalizedText(ar: '4 لتر', en: '4 Liters'), stock: 8),
            ProductVariant(id: 'v_2b', label: LocalizedText(ar: '5 لتر', en: '5 Liters'), priceDelta: 400, stock: 5),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'المدى', en: 'Range'), value: LocalizedText(ar: '10,000 كم', en: '10,000 km')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'اللزوجة', en: 'Viscosity'), value: LocalizedText(ar: '5W-40', en: '5W-40')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'التصنيف', en: 'Grade'), value: LocalizedText(ar: 'تخليقي بالكامل', en: 'Full Synthetic')),
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الوقاية', en: 'Protection'), value: LocalizedText(ar: 'مضاد للرواسب', en: 'Anti-Sludge')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'معيار API', en: 'API Standard'): LocalizedText(ar: 'API SN Plus', en: 'API SN Plus'),
            LocalizedText(ar: 'بلد المنشأ', en: 'Origin'): LocalizedText(ar: 'فرنسا', en: 'France'),
          },
          icon: Icons.oil_barrel_rounded,
          tintColor: Color(0xFFE8F1FA),
          initial: 'M',
        ),
        ProductModel(
          id: 'p_3',
          name: LocalizedText(ar: 'زيت كاسترول إيدج 5W-30', en: 'Castrol EDGE 5W-30'),
          benefit: LocalizedText(
            ar: 'ثبات فائق للضغط مع محركات التيربو الحديثة',
            en: 'Stronger oil film under pressure for modern turbo engines',
          ),
          category: ProductCategory.oil,
          price: 1850,
          compatibleBrands: ['Kia', 'Volkswagen', 'Skoda'],
          variants: [
            ProductVariant(id: 'v_3a', label: LocalizedText(ar: '4 لتر', en: '4 Liters'), stock: 10),
            ProductVariant(id: 'v_3b', label: LocalizedText(ar: '5 لتر', en: '5 Liters'), priceDelta: 380, stock: 4),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'المدى', en: 'Range'), value: LocalizedText(ar: '10,000 كم', en: '10,000 km')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'اللزوجة', en: 'Viscosity'), value: LocalizedText(ar: '5W-30', en: '5W-30')),
            ProductSpec(icon: Icons.bolt_rounded, label: LocalizedText(ar: 'التقنية', en: 'Tech'), value: LocalizedText(ar: 'تيتانيوم FST', en: 'Fluid Titanium')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'مناسب لـ', en: 'Best for'), value: LocalizedText(ar: 'تيربو GDI', en: 'Turbo GDI')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'معيار ACEA', en: 'ACEA'): LocalizedText(ar: 'C3 / API SP', en: 'C3 / API SP'),
          },
          icon: Icons.oil_barrel_rounded,
          tintColor: Color(0xFFE8F5E9),
          initial: 'C',
        ),
        ProductModel(
          id: 'p_4',
          name: LocalizedText(ar: 'زيت توتال كوارتز 9000', en: 'TotalEnergies Quartz 9000'),
          benefit: LocalizedText(
            ar: 'تشغيل ناعم في الصباح البارد وحماية يومية اقتصادية',
            en: 'Smooth cold starts and dependable daily engine protection',
          ),
          category: ProductCategory.oil,
          price: 1380,
          compatibleBrands: ['Hyundai', 'Peugeot', 'Citroen'],
          variants: [
            ProductVariant(id: 'v_4a', label: LocalizedText(ar: '4 لتر', en: '4 Liters'), stock: 14),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'المدى', en: 'Range'), value: LocalizedText(ar: '10,000 كم', en: '10,000 km')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'اللزوجة', en: 'Viscosity'), value: LocalizedText(ar: '5W-40', en: '5W-40')),
            ProductSpec(icon: Icons.eco_rounded, label: LocalizedText(ar: 'الاقتصاد', en: 'Economy'), value: LocalizedText(ar: 'توفير بنزين', en: 'Fuel Saver')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الأصل', en: 'Authenticity'), value: LocalizedText(ar: 'أصلي 100%', en: '100% Genuine')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'معيار API', en: 'API'): LocalizedText(ar: 'API SN / CF', en: 'API SN / CF'),
          },
          icon: Icons.oil_barrel_rounded,
          tintColor: Color(0xFFFCE8EB),
          initial: 'T',
        ),

        // FILTERS (4 — 1 sold out!)
        ProductModel(
          id: 'p_5',
          name: LocalizedText(ar: 'فلتر تكييف كربون نشط أصلي', en: 'Active Carbon Cabin Filter'),
          benefit: LocalizedText(
            ar: 'هواء نقي جوه العربية بدون تراب وعوادم الشارع',
            en: 'Fresh cabin air free from Cairo dust, pollen, and exhaust fumes',
          ),
          category: ProductCategory.filters,
          price: 420,
          oldPrice: 490,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_5a', label: LocalizedText(ar: 'كربون نشط', en: 'Active Carbon'), stock: 15),
            ProductVariant(id: 'v_5b', label: LocalizedText(ar: 'قياسي', en: 'Standard'), priceDelta: -90, stock: 9),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.air_rounded, label: LocalizedText(ar: 'التنقية', en: 'Filtration'), value: LocalizedText(ar: 'PM2.5 كربون', en: 'PM2.5 Carbon')),
            ProductSpec(icon: Icons.timer_rounded, label: LocalizedText(ar: 'التركيب', en: 'Install'), value: LocalizedText(ar: 'دقيقتين', en: '2 minutes')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '15,000 كم', en: '15,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المقاس', en: 'Fitment'), value: LocalizedText(ar: 'مطابق للمصنع', en: 'OEM Fit')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'رقم القطعة', en: 'Part Number'): LocalizedText(ar: '97133-L1000', en: '97133-L1000'),
            LocalizedText(ar: 'النوع', en: 'Type'): LocalizedText(ar: 'كربون مضاد للروائح', en: 'Odor-Blocking Carbon'),
          },
          icon: Icons.air_rounded,
          tintColor: Color(0xFFE0F2F1),
          initial: 'F',
        ),
        ProductModel(
          id: 'p_6',
          name: LocalizedText(ar: 'فلتر زيت موبس الأصلي', en: 'Mobis Genuine Oil Filter'),
          benefit: LocalizedText(
            ar: 'يحجز أدق الشوائب ويحمي طلمبة الزيت في كل مشوار',
            en: 'Traps micro-particles to keep engine oil clean between services',
          ),
          category: ProductCategory.filters,
          price: 260,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_6a', label: LocalizedText(ar: 'قطعة واحدة', en: 'Single Pack'), stock: 22),
            ProductVariant(id: 'v_6b', label: LocalizedText(ar: 'عبوة 2 فلتر', en: '2-Pack Save'), priceDelta: 220, stock: 8),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الماركة', en: 'Brand'), value: LocalizedText(ar: 'موبس كوري', en: 'Korea OEM')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '10,000 كم', en: '10,000 km')),
            ProductSpec(icon: Icons.build_rounded, label: LocalizedText(ar: 'الجوان', en: 'Gasket'), value: LocalizedText(ar: 'مرفق', en: 'Included')),
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الصمام', en: 'Valve'), value: LocalizedText(ar: 'مانع ارتجاع', en: 'Anti-Drainback')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'رقم القطعة', en: 'Part Number'): LocalizedText(ar: '26300-35505', en: '26300-35505'),
          },
          icon: Icons.filter_alt_rounded,
          tintColor: Color(0xFFEDE7F6),
          initial: 'M',
        ),
        ProductModel(
          id: 'p_7',
          name: LocalizedText(ar: 'فلتر هواء موتور مان الألماني', en: 'MANN Engine Air Filter'),
          benefit: LocalizedText(
            ar: 'سحب أقوى واستجابة أسرع للبنزين مع حماية من التراب',
            en: 'Sharper throttle response and cleaner airflow on dusty highways',
          ),
          category: ProductCategory.filters,
          price: 490,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_7a', label: LocalizedText(ar: 'قياسي', en: 'Standard'), stock: 9),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.air_rounded, label: LocalizedText(ar: 'التدفق', en: 'Airflow'), value: LocalizedText(ar: 'عالي الكفاءة', en: 'High Flow')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '20,000 كم', en: '20,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الصناعة', en: 'Origin'), value: LocalizedText(ar: 'ألماني', en: 'Germany')),
            ProductSpec(icon: Icons.eco_rounded, label: LocalizedText(ar: 'البنزين', en: 'Fuel'), value: LocalizedText(ar: 'استهلاك متوازن', en: 'Optimal Burn')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الرمز', en: 'Code'): LocalizedText(ar: 'C 28 035', en: 'C 28 035'),
          },
          icon: Icons.air_rounded,
          tintColor: Color(0xFFFFF8E1),
          initial: 'A',
        ),
        // SOLD OUT PRODUCT #1 (for Scenario S8)
        ProductModel(
          id: 'p_8',
          name: LocalizedText(ar: 'فلتر تكييف هيبا بلس مضاد للبكتيريا', en: 'HEPA+ Anti-Allergen Cabin Filter'),
          benefit: LocalizedText(
            ar: 'تنقية طبية 99.5% لحماية الأطفال ومرضى الحساسية',
            en: '99.5% fine-particle filtration ideal for families and allergies',
          ),
          category: ProductCategory.filters,
          price: 590,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_8a', label: LocalizedText(ar: 'هيبا بلس', en: 'HEPA+'), stock: 0),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.health_and_safety_rounded, label: LocalizedText(ar: 'التنقية', en: 'Grade'), value: LocalizedText(ar: 'HEPA 99.5%', en: 'HEPA 99.5%')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '15,000 كم', en: '15,000 km')),
            ProductSpec(icon: Icons.air_rounded, label: LocalizedText(ar: 'الطبقات', en: 'Layers'), value: LocalizedText(ar: '3 طبقات', en: '3-Layer')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المقاس', en: 'Fitment'), value: LocalizedText(ar: 'مطابق للمصنع', en: 'OEM Fit')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التوفر', en: 'Restock'): LocalizedText(ar: 'خلال 5 أيام عمل', en: 'Expected in 5 business days'),
          },
          icon: Icons.air_rounded,
          tintColor: Color(0xFFF3E5F5),
          initial: 'H',
        ),

        // BRAKES (4)
        ProductModel(
          id: 'p_9',
          name: LocalizedText(ar: 'تيل فرامل أمامي سيراميك سانج سين', en: 'Sangsin Ceramic Front Brake Pads'),
          benefit: LocalizedText(
            ar: 'وقوف ثابت وهادي بدون صفارة وبدون تراب أسود على الجنوط',
            en: 'Quiet, confident stopping power with zero black dust on your rims',
          ),
          category: ProductCategory.brakes,
          price: 1450,
          oldPrice: 1650,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_9a', label: LocalizedText(ar: 'أمامي', en: 'Front Set'), stock: 7),
            ProductVariant(id: 'v_9b', label: LocalizedText(ar: 'خلفي', en: 'Rear Set'), priceDelta: -250, stock: 5),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.volume_off_rounded, label: LocalizedText(ar: 'الصوت', en: 'Noise'), value: LocalizedText(ar: 'بدون صفارة', en: 'Squeak-Free')),
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الخامة', en: 'Material'), value: LocalizedText(ar: 'سيراميك', en: 'Ceramic')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '35,000 كم', en: '35,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المنشأ', en: 'Origin'), value: LocalizedText(ar: 'كوريا الجنوبية', en: 'South Korea')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'مقاومة الحرارة', en: 'Heat Rating'): LocalizedText(ar: 'حتى 650 درجة', en: 'Up to 650°C'),
          },
          icon: Icons.album_rounded,
          tintColor: Color(0xFFFDECEA),
          initial: 'B',
        ),
        ProductModel(
          id: 'p_10',
          name: LocalizedText(ar: 'تيل فرامل بوش كوايت كاست', en: 'Bosch QuietCast Brake Pads'),
          benefit: LocalizedText(
            ar: 'استجابة فورية على الطرق السريعة وثبات في الزحمة',
            en: 'Immediate highway bite and smooth pedal feel in stop-and-go traffic',
          ),
          category: ProductCategory.brakes,
          price: 1680,
          compatibleBrands: ['Kia', 'Hyundai', 'Toyota'],
          variants: [
            ProductVariant(id: 'v_10a', label: LocalizedText(ar: 'أمامي', en: 'Front Set'), stock: 6),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الخامة', en: 'Material'), value: LocalizedText(ar: 'سيراميك بلس', en: 'Ceramic+')),
            ProductSpec(icon: Icons.volume_off_rounded, label: LocalizedText(ar: 'العزل', en: 'Shim'), value: LocalizedText(ar: 'متعدد الطبقات', en: 'Multi-Layer')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '40,000 كم', en: '40,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الضمان', en: 'Warranty'), value: LocalizedText(ar: '6 شهور', en: '6 Months')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'العلامة', en: 'Brand'): LocalizedText(ar: 'بوش ألمانيا', en: 'Bosch Germany'),
          },
          icon: Icons.album_rounded,
          tintColor: Color(0xFFE3F2FD),
          initial: 'B',
        ),
        ProductModel(
          id: 'p_11',
          name: LocalizedText(ar: 'زيت فرامل بريمبو DOT 4', en: 'Brembo DOT 4 Brake Fluid'),
          benefit: LocalizedText(
            ar: 'بدال فرامل محكوم ومستقر حتى في النزلات الطويلة',
            en: 'Firm, fade-free brake pedal even on long hot-weather descents',
          ),
          category: ProductCategory.brakes,
          price: 340,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_11a', label: LocalizedText(ar: '500 مل', en: '500 ml'), stock: 18),
            ProductVariant(id: 'v_11b', label: LocalizedText(ar: '1 لتر', en: '1 Liter'), priceDelta: 260, stock: 7),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.thermostat_rounded, label: LocalizedText(ar: 'الغليان', en: 'Boiling Pt'), value: LocalizedText(ar: '260°C', en: '260°C')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'المعيار', en: 'Spec'), value: LocalizedText(ar: 'DOT 4', en: 'DOT 4')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الأنظمة', en: 'Systems'), value: LocalizedText(ar: 'ABS / ESP', en: 'ABS / ESP')),
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الحماية', en: 'Protection'), value: LocalizedText(ar: 'مانع صدأ', en: 'Anti-Corrosion')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التغيير الموصى به', en: 'Recommended'): LocalizedText(ar: 'كل سنتين', en: 'Every 2 years'),
          },
          icon: Icons.water_drop_rounded,
          tintColor: Color(0xFFFFEBEE),
          initial: 'D',
        ),
        ProductModel(
          id: 'p_12',
          name: LocalizedText(ar: 'طنابير فرامل أمامي مهواة', en: 'Vented Front Brake Rotors (Pair)'),
          benefit: LocalizedText(
            ar: 'تمنع رعشة الدريكسيون مع الفرامل وتبرد بسرعة',
            en: 'Eliminates steering shudder under braking with rapid heat dissipation',
          ),
          category: ProductCategory.brakes,
          price: 3200,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_12a', label: LocalizedText(ar: 'طقم أمامي (2)', en: 'Front Pair'), stock: 4),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.ac_unit_rounded, label: LocalizedText(ar: 'التبريد', en: 'Cooling'), value: LocalizedText(ar: 'مهواة', en: 'Vented')),
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الطلاء', en: 'Coating'), value: LocalizedText(ar: 'مضاد للصدأ', en: 'Anti-Rust')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الاتزان', en: 'Balance'), value: LocalizedText(ar: 'مرصصة مصنعياً', en: 'Mill Balanced')),
            ProductSpec(icon: Icons.build_rounded, label: LocalizedText(ar: 'العدد', en: 'Qty'), value: LocalizedText(ar: '2 طنبورة', en: '2 Rotors')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'القطر', en: 'Diameter'): LocalizedText(ar: '305 مم', en: '305 mm'),
          },
          icon: Icons.album_rounded,
          tintColor: Color(0xFFECEFF1),
          initial: 'R',
        ),

        // TIRES (4 — 1 sold out!)
        ProductModel(
          id: 'p_13',
          name: LocalizedText(ar: 'كاوتش ميشلان بريماسي 4', en: 'Michelin Primacy 4 Tire'),
          benefit: LocalizedText(
            ar: 'هدوء ملحوظ على الأسفلت ومسافة فرامل أقصر على المبلل',
            en: 'Whisper-quiet highway ride with shorter wet-road braking distance',
          ),
          category: ProductCategory.tires,
          price: 6850,
          oldPrice: 7300,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_13a', label: LocalizedText(ar: '225/60 R17', en: '225/60 R17'), stock: 8),
            ProductVariant(id: 'v_13b', label: LocalizedText(ar: '205/55 R16', en: '205/55 R16'), priceDelta: -950, stock: 6),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.volume_off_rounded, label: LocalizedText(ar: 'الضوضاء', en: 'Noise'), value: LocalizedText(ar: '68 dB هادي', en: '68 dB Quiet')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'المبلل', en: 'Wet Grip'), value: LocalizedText(ar: 'تقييم A', en: 'Grade A')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Treadlife'), value: LocalizedText(ar: '60,000 كم', en: '60,000 km')),
            ProductSpec(icon: Icons.calendar_today_rounded, label: LocalizedText(ar: 'الإنتاج', en: 'DOT'), value: LocalizedText(ar: 'إنتاج حديث', en: 'Fresh DOT')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الترصيص', en: 'Balancing'): LocalizedText(ar: 'مجاني في فرع Boost Performance', en: 'Free at Boost Performance center'),
          },
          icon: Icons.tire_repair_rounded,
          tintColor: Color(0xFFE8EAF6),
          initial: 'M',
        ),
        ProductModel(
          id: 'p_14',
          name: LocalizedText(ar: 'كاوتش بريدجستون تورانزا T005', en: 'Bridgestone Turanza T005'),
          benefit: LocalizedText(
            ar: 'جوانب قوية تتحمل المطبات وطرق السفر بثبات عالي',
            en: 'Reinforced sidewalls built for Egyptian speed bumps and highways',
          ),
          category: ProductCategory.tires,
          price: 5900,
          compatibleBrands: ['Kia', 'Hyundai', 'Toyota'],
          variants: [
            ProductVariant(id: 'v_14a', label: LocalizedText(ar: '205/55 R16', en: '205/55 R16'), stock: 10),
            ProductVariant(id: 'v_14b', label: LocalizedText(ar: '225/60 R17', en: '225/60 R17'), priceDelta: 650, stock: 4),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'التحمل', en: 'Sidewall'), value: LocalizedText(ar: 'مدعّم XL', en: 'Reinforced')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'التماسك', en: 'Wet Grip'), value: LocalizedText(ar: 'تقييم A', en: 'Grade A')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '55,000 كم', en: '55,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الضمان', en: 'Warranty'), value: LocalizedText(ar: 'سنة ضد العيوب', en: '1-Yr Warranty')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'المنشأ', en: 'Origin'): LocalizedText(ar: 'اليابان / أوروبا', en: 'Japan / EU'),
          },
          icon: Icons.tire_repair_rounded,
          tintColor: Color(0xFFFBE9E7),
          initial: 'B',
        ),
        ProductModel(
          id: 'p_15',
          name: LocalizedText(ar: 'كاوتش هانكوك كينيرجي إيكو 2', en: 'Hankook Kinergy Eco2'),
          benefit: LocalizedText(
            ar: 'قيمة ممتازة وراحة يومية مع توفير في استهلاك الوقود',
            en: 'Great daily comfort and lower rolling resistance for fuel savings',
          ),
          category: ProductCategory.tires,
          price: 4650,
          compatibleBrands: ['Hyundai', 'Kia', 'Nissan'],
          variants: [
            ProductVariant(id: 'v_15a', label: LocalizedText(ar: '205/55 R16', en: '205/55 R16'), stock: 12),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.eco_rounded, label: LocalizedText(ar: 'الوقود', en: 'Fuel'), value: LocalizedText(ar: 'توفير عالي', en: 'Eco Compound')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '50,000 كم', en: '50,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المنشأ', en: 'Origin'), value: LocalizedText(ar: 'كوريا', en: 'Korea')),
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'التماسك', en: 'Grip'), value: LocalizedText(ar: 'تقييم B', en: 'Grade B')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'السرعة', en: 'Speed Index'): LocalizedText(ar: 'V (240 كم/س)', en: 'V (240 km/h)'),
          },
          icon: Icons.tire_repair_rounded,
          tintColor: Color(0xFFE0F7FA),
          initial: 'H',
        ),
        // SOLD OUT PRODUCT #2 (for Scenario S8)
        ProductModel(
          id: 'p_16',
          name: LocalizedText(ar: 'كاوتش كونتيننتال ألترا كونتاكت 6', en: 'Continental UltraContact UC6'),
          benefit: LocalizedText(
            ar: 'ثبات استثنائي في الملفات وهدوء فائق للسيارات العائلية',
            en: 'Confident cornering stability and quiet cabin comfort for SUVs',
          ),
          category: ProductCategory.tires,
          price: 6400,
          compatibleBrands: ['Kia', 'Hyundai'],
          variants: [
            ProductVariant(id: 'v_16a', label: LocalizedText(ar: '225/60 R17', en: '225/60 R17'), stock: 0),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'التماسك', en: 'Grip'), value: LocalizedText(ar: 'تقييم A', en: 'Grade A')),
            ProductSpec(icon: Icons.volume_off_rounded, label: LocalizedText(ar: 'الهدوء', en: 'Noise'), value: LocalizedText(ar: '69 dB', en: '69 dB')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'العمر', en: 'Lifespan'), value: LocalizedText(ar: '55,000 كم', en: '55,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المنشأ', en: 'Origin'), value: LocalizedText(ar: 'ألمانيا', en: 'Germany')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التوفر', en: 'Restock'): LocalizedText(ar: 'الأسبوع القادم', en: 'Arriving next week'),
          },
          icon: Icons.tire_repair_rounded,
          tintColor: Color(0xFFFFFDE7),
          initial: 'C',
        ),

        // ACCESSORIES (4)
        ProductModel(
          id: 'p_17',
          name: LocalizedText(ar: 'مسّاحات بوش أيروتوين الأمامية', en: 'Bosch AeroTwin Wiper Blades'),
          benefit: LocalizedText(
            ar: 'مسح صافي من أول مرة بدون خطوط أو صوت في المطر',
            en: 'Streak-free, silent visibility in winter rain and morning dew',
          ),
          category: ProductCategory.accessories,
          price: 680,
          oldPrice: 790,
          compatibleBrands: ['Kia', 'Hyundai', 'ALL'],
          variants: [
            ProductVariant(id: 'v_17a', label: LocalizedText(ar: 'طقم أمامي (2)', en: 'Front Pair'), stock: 16),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.water_drop_rounded, label: LocalizedText(ar: 'المسح', en: 'Wipe'), value: LocalizedText(ar: 'بدون خطوط', en: 'Streak-Free')),
            ProductSpec(icon: Icons.timer_rounded, label: LocalizedText(ar: 'التركيب', en: 'Install'), value: LocalizedText(ar: 'كبس سريع', en: 'Quick-Clip')),
            ProductSpec(icon: Icons.wb_sunny_rounded, label: LocalizedText(ar: 'الشمس', en: 'UV'), value: LocalizedText(ar: 'مطاط مقاوم', en: 'UV Resistant')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المقاس', en: 'Fit'), value: LocalizedText(ar: '24 + 16 بوصة', en: '24" + 16"')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التركيب', en: 'Adapter'): LocalizedText(ar: 'مناسب لذراع J-Hook', en: 'Fits J-Hook arms'),
          },
          icon: Icons.cleaning_services_rounded,
          tintColor: Color(0xFFE8F5E9),
          initial: 'W',
        ),
        ProductModel(
          id: 'p_18',
          name: LocalizedText(ar: 'منفاخ هواء رقمي محمول للكاوتش', en: 'Digital Portable Tire Inflator'),
          benefit: LocalizedText(
            ar: 'ينفخ الكاوتش في 3 دقايق ويفصل أوتوماتيك عند الضغط المظبوط',
            en: 'Inflates a tire in 3 minutes and auto-stops at your exact PSI',
          ),
          category: ProductCategory.accessories,
          price: 1290,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_18a', label: LocalizedText(ar: '12 فولت سلكي', en: '12V Corded'), stock: 11),
            ProductVariant(id: 'v_18b', label: LocalizedText(ar: 'لاسلكي USB-C', en: 'Cordless USB-C'), priceDelta: 460, stock: 5),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'الضغط', en: 'Max PSI'), value: LocalizedText(ar: '150 PSI', en: '150 PSI')),
            ProductSpec(icon: Icons.flashlight_on_rounded, label: LocalizedText(ar: 'كشاف', en: 'LED'), value: LocalizedText(ar: 'طوارئ ليلي', en: 'Night LED')),
            ProductSpec(icon: Icons.check_circle_rounded, label: LocalizedText(ar: 'الأمان', en: 'Safety'), value: LocalizedText(ar: 'فصل تلقائي', en: 'Auto-Stop')),
            ProductSpec(icon: Icons.work_outline_rounded, label: LocalizedText(ar: 'الحجم', en: 'Size'), value: LocalizedText(ar: 'شنطة قماش', en: 'Carry Bag')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'طول السلك', en: 'Cable'): LocalizedText(ar: '3 متر', en: '3 meters'),
          },
          icon: Icons.compress_rounded,
          tintColor: Color(0xFFE1F5FE),
          initial: 'I',
        ),
        ProductModel(
          id: 'p_19',
          name: LocalizedText(ar: 'منظف دورة بنزين ليكوي مولي', en: 'Liqui Moly Fuel System Cleaner'),
          benefit: LocalizedText(
            ar: 'ينظف الرشاشات ويحسّن السحب ويقلل استهلاك البنزين',
            en: 'Cleans injectors, restores smooth acceleration, and improves mileage',
          ),
          category: ProductCategory.accessories,
          price: 320,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_19a', label: LocalizedText(ar: '300 مل', en: '300 ml'), stock: 25),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.local_gas_station_rounded, label: LocalizedText(ar: 'الاستخدام', en: 'Usage'), value: LocalizedText(ar: 'تفويلة كاملة', en: '1 Full Tank')),
            ProductSpec(icon: Icons.speed_rounded, label: LocalizedText(ar: 'الفعالية', en: 'Effect'), value: LocalizedText(ar: 'كل 5,000 كم', en: 'Every 5,000 km')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المنشأ', en: 'Origin'), value: LocalizedText(ar: 'ألمانيا', en: 'Germany')),
            ProductSpec(icon: Icons.eco_rounded, label: LocalizedText(ar: 'العادم', en: 'Emissions'), value: LocalizedText(ar: 'انبعاثات أقل', en: 'Cleaner Burn')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التوافق', en: 'Engines'): LocalizedText(ar: 'كل محركات البنزين', en: 'All petrol engines'),
          },
          icon: Icons.local_gas_station_rounded,
          tintColor: Color(0xFFFFF3E0),
          initial: 'L',
        ),
        ProductModel(
          id: 'p_20',
          name: LocalizedText(ar: 'حامل موبايل مغناطيسي للتابلوه', en: 'MagLock Dashboard Phone Mount'),
          benefit: LocalizedText(
            ar: 'ثبات صخري على المطبات وتركيب بإيد واحدة للخرايط',
            en: 'Rock-solid grip over speed bumps with effortless one-hand docking',
          ),
          category: ProductCategory.accessories,
          price: 290,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_20a', label: LocalizedText(ar: 'أسود مطفي', en: 'Matte Black'), stock: 19),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.screen_rotation_rounded, label: LocalizedText(ar: 'الدوران', en: 'Rotation'), value: LocalizedText(ar: '360 درجة', en: '360° Swivel')),
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الثبات', en: 'Magnets'), value: LocalizedText(ar: 'N52 قوي', en: 'N52 Strong')),
            ProductSpec(icon: Icons.smartphone_rounded, label: LocalizedText(ar: 'التوافق', en: 'Phones'), value: LocalizedText(ar: 'كل الموبايلات', en: 'Universal')),
            ProductSpec(icon: Icons.build_rounded, label: LocalizedText(ar: 'التثبيت', en: 'Mount'), value: LocalizedText(ar: 'فتحة التكييف', en: 'Air Vent')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'المحتويات', en: 'Box'): LocalizedText(ar: 'حامل + حلقتين معدنيتين', en: 'Mount + 2 metal rings'),
          },
          icon: Icons.smartphone_rounded,
          tintColor: Color(0xFFECEFF1),
          initial: 'P',
        ),
      ];

  static List<CouponModel> coupons() {
    final now = _now;
    return [
      CouponModel(
        code: 'WELCOME10',
        title: const LocalizedText(ar: 'خصم 10% على قطع الغيار والزيوت', en: '10% off parts & engine oil'),
        conditions: const LocalizedText(
          ar: 'للطلبات فوق 800 ج.م • أقصى خصم 400 ج.م',
          en: 'Orders above 800 EGP • Max discount 400 EGP',
        ),
        discountPercent: 10,
        minOrder: 800,
        maxDiscount: 400,
        expiryDate: now.add(const Duration(days: 45)),
        status: CouponStatus.available,
      ),
      CouponModel(
        code: 'OIL15',
        title: const LocalizedText(ar: 'خصم 15% على باقة الصيانة', en: '15% off maintenance bundle'),
        conditions: const LocalizedText(
          ar: 'للطلبات فوق 1,500 ج.م • أقصى خصم 350 ج.م',
          en: 'Orders above 1,500 EGP • Max discount 350 EGP',
        ),
        discountPercent: 15,
        minOrder: 1500,
        maxDiscount: 350,
        expiryDate: now.add(const Duration(days: 30)),
        status: CouponStatus.available,
      ),
      CouponModel(
        code: 'BIG20',
        title: const LocalizedText(ar: 'خصم 20% على الكاوتش والطلبات الكبيرة', en: '20% off tires & big orders'),
        conditions: const LocalizedText(
          ar: 'للطلبات فوق 3,000 ج.م • أقصى خصم 600 ج.م',
          en: 'Orders above 3,000 EGP • Max discount 600 EGP',
        ),
        discountPercent: 20,
        minOrder: 3000,
        maxDiscount: 600,
        expiryDate: now.add(const Duration(days: 60)),
        status: CouponStatus.available,
      ),
      CouponModel(
        code: 'USED50',
        title: const LocalizedText(ar: 'خصم 10% لأول زيارة صيانة', en: '10% off first service visit'),
        conditions: const LocalizedText(
          ar: 'تم استخدامه في فاتورة سابقة',
          en: 'Used on a previous order',
        ),
        discountPercent: 10,
        minOrder: 500,
        maxDiscount: 250,
        expiryDate: now.add(const Duration(days: 20)),
        status: CouponStatus.used,
      ),
      CouponModel(
        code: 'OLD2024',
        title: const LocalizedText(ar: 'عرض الشتاء 12% خصم', en: 'Winter Checkup 12% off'),
        conditions: const LocalizedText(
          ar: 'انتهت صلاحية الكوبون',
          en: 'This promotion has ended',
        ),
        discountPercent: 12,
        minOrder: 600,
        maxDiscount: 300,
        expiryDate: now.subtract(const Duration(days: 15)),
        status: CouponStatus.expired,
      ),
      CouponModel(
        code: 'SUMMER10',
        title: const LocalizedText(ar: 'عرض التكييف 10% خصم', en: 'Summer AC 10% off'),
        conditions: const LocalizedText(
          ar: 'انتهت صلاحية الكوبون',
          en: 'This promotion has ended',
        ),
        discountPercent: 10,
        minOrder: 400,
        maxDiscount: 200,
        expiryDate: now.subtract(const Duration(days: 40)),
        status: CouponStatus.expired,
      ),
    ];
  }

  static List<PointsEntry> pointsHistory() {
    final now = _now;
    return [
      PointsEntry(
        id: 'pt_1',
        title: const LocalizedText(ar: 'صيانة الـ 40,000 كم – فرع التجمع', en: '40,000 km Service – New Cairo'),
        points: 350,
        date: now.subtract(const Duration(days: 4)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_2',
        title: const LocalizedText(ar: 'دعوة صديق (أحمد سامي)', en: 'Friend referral (Ahmed Samy)'),
        points: 250,
        date: now.subtract(const Duration(days: 11)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_3',
        title: const LocalizedText(ar: 'استبدال نقاط في طلب المتجر #RW-1042', en: 'Redeemed on Shop Order #RW-1042'),
        points: 200,
        date: now.subtract(const Duration(days: 16)),
        isEarned: false,
      ),
      PointsEntry(
        id: 'pt_4',
        title: const LocalizedText(ar: 'شراء زيت شل هيلكس وفلتر', en: 'Shell Helix Oil & Filter purchase'),
        points: 180,
        date: now.subtract(const Duration(days: 16)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_5',
        title: const LocalizedText(ar: 'تحديث عداد الكيلومترات الشهري', en: 'Monthly odometer check-in'),
        points: 50,
        date: now.subtract(const Duration(days: 28)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_6',
        title: const LocalizedText(ar: 'دعوة صديق (طارق نبيل)', en: 'Friend referral (Tarek Nabil)'),
        points: 250,
        date: now.subtract(const Duration(days: 38)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_7',
        title: const LocalizedText(ar: 'تبديل وترصيص كاوتش – فرع المعادي', en: 'Tire Rotation – Maadi Branch'),
        points: 120,
        date: now.subtract(const Duration(days: 46)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_8',
        title: const LocalizedText(ar: 'استبدال نقاط في صيانة الفرامل', en: 'Redeemed on Brake Service'),
        points: 150,
        date: now.subtract(const Duration(days: 54)),
        isEarned: false,
      ),
      PointsEntry(
        id: 'pt_9',
        title: const LocalizedText(ar: 'تغيير تيل فرامل أمامي', en: 'Front Brake Pads Replacement'),
        points: 210,
        date: now.subtract(const Duration(days: 54)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_10',
        title: const LocalizedText(ar: 'شراء مسّاحات بوش أيروتوين', en: 'Bosch AeroTwin Wipers purchase'),
        points: 90,
        date: now.subtract(const Duration(days: 72)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_11',
        title: const LocalizedText(ar: 'غيار زيت المحرك – فرع الشيخ زايد', en: 'Engine Oil Change – Sheikh Zayed'),
        points: 200,
        date: now.subtract(const Duration(days: 84)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_12',
        title: const LocalizedText(ar: 'مكافأة الترحيب بانضمامك لـ Boost Performance', en: 'Boost Performance Welcome Bonus'),
        points: 100,
        date: now.subtract(const Duration(days: 95)),
        isEarned: true,
      ),
    ];
  }

  static List<InvoiceModel> invoices() {
    final now = _now;
    return [
      InvoiceModel(
        id: 'inv_1',
        number: 'RW-2026-1048',
        date: now.subtract(const Duration(days: 12)),
        carLabel: 'Kia Sportage 2023',
        type: InvoiceType.service,
        status: InvoiceStatus.paid,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'غيار زيت شل هيلكس 5W-30 (4 لتر)', en: 'Shell Helix 5W-30 Oil Change (4L)'),
            qty: 1,
            unitPrice: 1650,
          ),
          InvoiceLineItem(
            title: LocalizedText(ar: 'فلتر زيت موبس أصلي', en: 'Mobis Genuine Oil Filter'),
            qty: 1,
            unitPrice: 260,
          ),
          InvoiceLineItem(
            title: LocalizedText(ar: 'مصنعية وفحص 25 نقطة', en: 'Labor & 25-Point Inspection'),
            qty: 1,
            unitPrice: 350,
          ),
        ],
        subtotal: 2260,
        discount: 200,
        pointsDiscount: 50,
        shipping: 0,
        total: 2010,
      ),
      InvoiceModel(
        id: 'inv_2',
        number: 'RW-2026-1042',
        date: now.subtract(const Duration(days: 26)),
        carLabel: 'Hyundai Elantra 2021',
        type: InvoiceType.shop,
        status: InvoiceStatus.paid,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'مسّاحات بوش أيروتوين', en: 'Bosch AeroTwin Wipers'),
            qty: 1,
            unitPrice: 680,
          ),
          InvoiceLineItem(
            title: LocalizedText(ar: 'منظف دورة بنزين ليكوي مولي', en: 'Liqui Moly Fuel Cleaner'),
            qty: 2,
            unitPrice: 320,
          ),
        ],
        subtotal: 1320,
        discount: 0,
        pointsDiscount: 20,
        shipping: 60,
        total: 1360,
      ),
      InvoiceModel(
        id: 'inv_3',
        number: 'RW-2026-1035',
        date: now.subtract(const Duration(days: 41)),
        carLabel: 'Kia Sportage 2023',
        type: InvoiceType.service,
        status: InvoiceStatus.unpaid,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'ضبط زوايا وترصيص 4 عجلات', en: '4-Wheel Alignment & Balancing'),
            qty: 1,
            unitPrice: 650,
          ),
        ],
        subtotal: 650,
        discount: 0,
        pointsDiscount: 0,
        shipping: 0,
        total: 650,
      ),
      InvoiceModel(
        id: 'inv_4',
        number: 'RW-2026-1019',
        date: now.subtract(const Duration(days: 63)),
        carLabel: 'Hyundai Elantra 2021',
        type: InvoiceType.shop,
        status: InvoiceStatus.refunded,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'حامل موبايل مغناطيسي', en: 'MagLock Phone Mount'),
            qty: 1,
            unitPrice: 290,
          ),
        ],
        subtotal: 290,
        discount: 0,
        pointsDiscount: 0,
        shipping: 60,
        total: 350,
      ),
    ];
  }

  static List<DocumentModel> documents() {
    final now = _now;
    return [
      // Expired document
      DocumentModel(
        id: 'doc_1',
        type: DocumentType.insurance,
        number: 'INS-EG-994201',
        issueDate: now.subtract(const Duration(days: 380)),
        expiryDate: now.subtract(const Duration(days: 15)),
        carId: 'car_1',
        hasPhoto: true,
        remind30: true,
        remind14: true,
        remind7: true,
      ),
      // Expiring soon (in 18 days)
      DocumentModel(
        id: 'doc_2',
        type: DocumentType.carLicense,
        number: 'LIC-CA-48219',
        issueDate: now.subtract(const Duration(days: 347)),
        expiryDate: now.add(const Duration(days: 18)),
        carId: 'car_1',
        hasPhoto: false, // Missing photo for Zeigarnik nudge
        remind30: true,
        remind14: true,
        remind7: true,
      ),
      // Valid
      DocumentModel(
        id: 'doc_3',
        type: DocumentType.drivingLicense,
        number: 'DL-298041201',
        issueDate: now.subtract(const Duration(days: 500)),
        expiryDate: now.add(const Duration(days: 920)),
        carId: null,
        hasPhoto: true,
        remind30: true,
        remind14: false,
        remind7: true,
      ),
      // Valid
      DocumentModel(
        id: 'doc_4',
        type: DocumentType.carLicense,
        number: 'LIC-GZ-73902',
        issueDate: now.subtract(const Duration(days: 120)),
        expiryDate: now.add(const Duration(days: 245)),
        carId: 'car_2',
        hasPhoto: true,
        remind30: true,
        remind14: true,
        remind7: true,
      ),
    ];
  }

  static List<NewsArticle> newsArticles() {
    final now = _now;
    return [
      NewsArticle(
        id: 'n_1',
        title: const LocalizedText(
          ar: 'خصم 15% على باقة صيانة الصيف وفحص التكييف مجاناً',
          en: '15% off Summer Service Bundle + Free AC Check',
        ),
        summary: const LocalizedText(
          ar: 'جهّز عربيتك لحر الصيف مع فحص دورة التبريد وشحن الفريون في جميع فروع Boost Performance.',
          en: 'Get ready for Cairo heat with a full cooling-system check and AC inspection at all Boost Performance branches.',
        ),
        body: const LocalizedText(
          ar: 'يشمل العرض تغيير زيت المحرك التخليقي بالكامل وفلتر الزيت وفلتر التكييف الكربوني مع فحص مجاني لـ 25 نقطة أساسية في السيارة.\n\nاحجز معادك من خلال التطبيق في فرع التجمع الخامس أو المعادي أو الشيخ زايد واستفد من خصم 15% طوال الشهر مع كسب نقاط المكافآت تلقائياً.',
          en: 'The bundle includes full synthetic engine oil, genuine oil filter, active-carbon cabin filter, and a complimentary 25-point safety inspection.\n\nBook your slot directly in the app at our New Cairo, Maadi, or Sheikh Zayed branches to claim 15% off plus automatic Boost Performance reward points.',
        ),
        category: NewsCategory.offers,
        date: now.subtract(const Duration(days: 2)),
        tintColor: const Color(0xFFFCE8EB),
        icon: Icons.local_offer_rounded,
        isFeatured: true,
      ),
      NewsArticle(
        id: 'n_2',
        title: const LocalizedText(
          ar: 'إزاي تعرف إن تيل الفرامل محتاج تغيير قبل ما يبوظ الطنابير؟',
          en: '5 early signs your brake pads need replacement',
        ),
        summary: const LocalizedText(
          ar: 'أصوات بسيطة أو اهتزاز خفيف في البدال ممكن يوفرلك آلاف الجنيهات لو لحقتهم بدري.',
          en: 'Spotting light squealing or longer stopping distance early can save your brake rotors.',
        ),
        body: const LocalizedText(
          ar: '1. صوت صفارة خفيف مع الضغط على الفرامل.\n2. زيادة مسافة الوقوف على الطرق السريعة.\n3. اهتزاز بسيط في الدريكسيون عند الفرملة.\n4. سمك التيل أقل من 3 مم.\n5. إضاءة لمبة تحذير الفرامل في التابلوه.\n\nفحص الفرامل في Boost Performance مجاني مع أي غيار زيت.',
          en: '1. Subtle squealing when slowing down.\n2. Longer stopping distance on highways.\n3. Light steering vibration under braking.\n4. Pad thickness under 3 mm.\n5. Brake warning indicator on the dashboard.\n\nBrake inspection is complimentary with every oil change at Boost Performance.',
        ),
        category: NewsCategory.tips,
        date: now.subtract(const Duration(days: 5)),
        tintColor: const Color(0xFFFFF3E0),
        icon: Icons.lightbulb_outline_rounded,
      ),
      NewsArticle(
        id: 'n_3',
        title: const LocalizedText(
          ar: 'افتتاح فرع Boost Performance الجديد في الشيخ زايد بخدمة الصيانة السريعة',
          en: 'New Boost Performance Express Service Branch opens in Sheikh Zayed',
        ),
        summary: const LocalizedText(
          ar: 'غيار زيت وفحص كامل في 35 دقيقة فقط مع استراحة مكيفة وواي فاي مجاني.',
          en: 'Oil change and 25-point check completed in 35 minutes while you relax in our lounge.',
        ),
        body: const LocalizedText(
          ar: 'يسعدنا افتتاح أحدث فروع Boost Performance في قلب الشيخ زايد على محور 26 يوليو. يضم الفرع 6 حارات صيانة سريعة وأحدث أجهزة ضبط الزوايا بالليزر.\n\nيمكنك الحجز الآن من قسم جراجي > احجز خدمة.',
          en: 'We are thrilled to open our newest Boost Performance branch in Sheikh Zayed off the 26th of July Corridor, featuring 6 express bays and laser wheel alignment.\n\nBook your visit now via Garage > Book service.',
        ),
        category: NewsCategory.serviceCenter,
        date: now.subtract(const Duration(days: 9)),
        tintColor: const Color(0xFFE8F1FA),
        icon: Icons.storefront_rounded,
      ),
      NewsArticle(
        id: 'n_4',
        title: const LocalizedText(
          ar: 'ليه مهم تغير زيت المحرك بالمدة الزمنية حتى لو ممشيتش كتير؟',
          en: 'Why engine oil expires by time even on low-mileage cars',
        ),
        summary: const LocalizedText(
          ar: 'المشاوير القصيرة والزحمة بتأكسد الزيت حتى لو العداد لسه مخلصش 10,000 كم.',
          en: 'Short city trips and traffic oxidize oil additives even before hitting 10,000 km.',
        ),
        body: const LocalizedText(
          ar: 'كتير من ملاك العربيات بيعتمدوا على عداد الكيلومترات بس، لكن الزيت بيتأثر بالرطوبة والحرارة مع الوقت. عشان كده تطبيق Boost Performance بيحسبلك الأقرب بين الكيلومترات والشهور عشان الموتور يفضل في أفضل حالة.',
          en: 'Many drivers only watch kilometers, but moisture and heat break down oil additives over months. That is why Boost Performance automatically tracks whichever comes first — distance or time.',
        ),
        category: NewsCategory.tips,
        date: now.subtract(const Duration(days: 14)),
        tintColor: const Color(0xFFE8F5E9),
        icon: Icons.oil_barrel_rounded,
      ),
      NewsArticle(
        id: 'n_5',
        title: const LocalizedText(
          ar: 'شحن مجاني من المتجر للطلبات فوق 1,500 ج.م داخل القاهرة والجيزة',
          en: 'Free delivery on shop orders over 1,500 EGP in Greater Cairo',
        ),
        summary: const LocalizedText(
          ar: 'اطلب زيوتك وفلاترك الأصلية وتوصلك لحد باب البيت مع إمكانية الدفع عند الاستلام.',
          en: 'Order genuine oils and filters to your doorstep with Cash on Delivery available.',
        ),
        body: const LocalizedText(
          ar: 'كل المنتجات في متجر Boost Performance أصلية ومضمونة 100% وشاملة ضريبة القيمة المضافة بدون أي مصاريف مخفية. اطلب بـ 1,500 ج.م أو أكتر واستمتع بشحن مجاني فوري.',
          en: 'Every part in the Boost Performance shop is 100% genuine with 14% VAT already included in the displayed price. Spend 1,500 EGP or more to unlock instant free shipping.',
        ),
        category: NewsCategory.offers,
        date: now.subtract(const Duration(days: 20)),
        tintColor: const Color(0xFFE0F2F1),
        icon: Icons.local_shipping_rounded,
      ),
      NewsArticle(
        id: 'n_6',
        title: const LocalizedText(
          ar: 'مواعيد عمل فروع Boost Performance الجديدة من السبت للخميس',
          en: 'Updated Boost Performance branch hours: Sat – Thu, 9 AM to 8 PM',
        ),
        summary: const LocalizedText(
          ar: 'مدينا ساعات العمل المسائية عشان تقدر تعمل صيانتك بعد الشغل بكل راحة.',
          en: 'Extended evening hours so you can drop by comfortably after work.',
        ),
        body: const LocalizedText(
          ar: 'بناءً على اقتراحات عملائنا، جميع فروع Boost Performance تعمل الآن من الساعة 9 صباحاً حتى 8 مساءً من السبت إلى الخميس.',
          en: 'Based on your feedback, all Boost Performance service centers now operate from 9:00 AM to 8:00 PM, Saturday through Thursday.',
        ),
        category: NewsCategory.serviceCenter,
        date: now.subtract(const Duration(days: 27)),
        tintColor: const Color(0xFFEDE7F6),
        icon: Icons.schedule_rounded,
      ),
    ];
  }

  static List<NotificationItem> notifications() {
    final now = _now;
    return [
      NotificationItem(
        id: 'notif_1',
        title: const LocalizedText(
          ar: 'تيل الفرامل متأخر 200 كم',
          en: 'Brake Pads overdue by 200 km',
        ),
        subtitle: const LocalizedText(
          ar: 'Kia Sportage 2023 • احجز فحص سريع في جراجي',
          en: 'Kia Sportage 2023 • Check schedule in Garage',
        ),
        date: now.subtract(const Duration(hours: 3)),
        targetRoute: '/garage',
        icon: Icons.warning_amber_rounded,
        tone: NotificationTone.danger,
      ),
      NotificationItem(
        id: 'notif_2',
        title: const LocalizedText(
          ar: 'وثيقة التأمين منتهية',
          en: 'Car Insurance policy expired',
        ),
        subtitle: const LocalizedText(
          ar: 'Kia Sportage 2023 • جدّد البيانات في المستندات',
          en: 'Kia Sportage 2023 • Update renewal in Documents',
        ),
        date: now.subtract(const Duration(days: 1)),
        targetRoute: '/documents',
        icon: Icons.description_outlined,
        tone: NotificationTone.danger,
      ),
      NotificationItem(
        id: 'notif_3',
        title: const LocalizedText(
          ar: 'تم إصدار فاتورة #RW-2026-1048',
          en: 'Invoice #RW-2026-1048 is ready',
        ),
        subtitle: const LocalizedText(
          ar: 'صيانة Kia Sportage • 2,010 ج.م (مدفوعة)',
          en: 'Kia Sportage Service • 2,010 EGP (Paid)',
        ),
        date: now.subtract(const Duration(days: 12)),
        targetRoute: '/invoices/inv_1',
        icon: Icons.receipt_long_rounded,
        tone: NotificationTone.success,
        isRead: true,
      ),
    ];
  }
}
