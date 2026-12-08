import 'package:flutter/material.dart';
import '../models/app_models.dart';

/// All mock dates are relative to DateTime.now() so statuses stay accurate over time.
/// Tailored to Boost Performance (@boost_performance11) — Egypt's car styling, protection & accessories shop.
abstract final class MockSeedData {
  static DateTime get _now => DateTime.now();

  static List<CarModel> cars() => [
        const CarModel(
          id: 'car_1',
          brand: 'Volkswagen',
          model: 'Golf MK7',
          year: 2023,
          plate: 'س أ ر 4821',
          color: LocalizedText(ar: 'أبيض لؤلؤي', en: 'Pearl White'),
          odometerKm: 45600,
        ),
        const CarModel(
          id: 'car_2',
          brand: 'Mercedes-Benz',
          model: 'C180 AMG',
          year: 2022,
          plate: 'م ن ص 7390',
          color: LocalizedText(ar: 'رمادي ميتاليك', en: 'Selenite Gray'),
          odometerKm: 38200,
        ),
      ];

  static List<MaintenanceItem> maintenanceItems() {
    final now = _now;
    return [
      MaintenanceItem(
        id: 'm_1',
        carId: 'car_1',
        title: const LocalizedText(ar: 'صيانة فيلم حماية XPEL PPF', en: 'XPEL PPF Inspection & Top-Coat'),
        isEngineOil: true,
        lastServiceKm: 36000,
        lastServiceDate: now.subtract(const Duration(days: 140)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),
      MaintenanceItem(
        id: 'm_2',
        carId: 'car_1',
        title: const LocalizedText(ar: 'فحص كاليبرات 3M والفرامل', en: '3M Reflective Calipers & Brakes Check'),
        lastServiceKm: 25400,
        lastServiceDate: now.subtract(const Duration(days: 310)),
        intervalKm: 20000,
        intervalMonths: 18,
      ),
      MaintenanceItem(
        id: 'm_3',
        carId: 'car_1',
        title: const LocalizedText(ar: 'فحص بطارية Mutlu / Varta', en: 'Mutlu / Varta Battery Health Check'),
        lastServiceKm: 40000,
        lastServiceDate: now.subtract(const Duration(days: 90)),
        intervalKm: 15000,
        intervalMonths: 12,
      ),
      MaintenanceItem(
        id: 'm_4',
        carId: 'car_1',
        title: const LocalizedText(ar: 'ضبط زوايا وترصيص', en: 'Wheel Alignment & Balancing'),
        lastServiceKm: 41000,
        lastServiceDate: now.subtract(const Duration(days: 60)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),
      MaintenanceItem(
        id: 'm_5',
        carId: 'car_2',
        title: const LocalizedText(ar: 'صيانة فيلم حماية XPEL PPF', en: 'XPEL PPF Inspection & Top-Coat'),
        isEngineOil: true,
        lastServiceKm: 35000,
        lastServiceDate: now.subtract(const Duration(days: 55)),
        intervalKm: 10000,
        intervalMonths: 6,
      ),
      MaintenanceItem(
        id: 'm_6',
        carId: 'car_2',
        title: const LocalizedText(ar: 'فحص كاليبرات 3M العاكسة', en: '3M Reflective Calipers Check'),
        lastServiceKm: 20000,
        lastServiceDate: now.subtract(const Duration(days: 280)),
        intervalKm: 20000,
        intervalMonths: 18,
      ),
    ];
  }

  static List<ProductModel> products() => const [
        // 3M REFLECTIVE BRAKE CALIPERS (brakes) — Signature Boost Performance product (327+ posts)
        ProductModel(
          id: 'p_9',
          name: LocalizedText(ar: 'كاليبرات 3M العاكسة الأمريكية (Brembo / AMG / M)', en: '3M American Reflective Brake Calipers'),
          benefit: LocalizedText(
            ar: 'بديل آمن ومقاوم للحرارة للرش — متاح 6 ألوان مع غسيل وسيشن تصوير في عروض Boost Friday',
            en: 'Heat-resistant 3M reflective finish without painting — AMG, Brembo, BMW M & RS styles',
          ),
          category: ProductCategory.brakes,
          price: 1200,
          oldPrice: 1500,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_9a', label: LocalizedText(ar: 'أحمر Brembo عاكس', en: 'Reflective Red Brembo'), stock: 18),
            ProductVariant(id: 'v_9b', label: LocalizedText(ar: 'أصفر AMG عاكس', en: 'Reflective Yellow AMG'), stock: 14),
            ProductVariant(id: 'v_9c', label: LocalizedText(ar: 'أزرق BMW M عاكس', en: 'Reflective Blue BMW M'), stock: 10),
            ProductVariant(id: 'v_9d', label: LocalizedText(ar: 'أخضر / برتقالي / فضي RS', en: 'Neon / Orange / Silver RS'), priceDelta: 150, stock: 8),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.local_fire_department_rounded, label: LocalizedText(ar: 'الحرارة', en: 'Heat'), value: LocalizedText(ar: 'مقاوم للحرارة', en: 'Heat-Proof')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الخامة', en: 'Material'), value: LocalizedText(ar: '3M أمريكي', en: '3M USA')),
            ProductSpec(icon: Icons.palette_rounded, label: LocalizedText(ar: 'الألوان', en: 'Colors'), value: LocalizedText(ar: '6 ألوان عاكسة', en: '6 Reflective')),
            ProductSpec(icon: Icons.timer_rounded, label: LocalizedText(ar: 'التركيب', en: 'Install'), value: LocalizedText(ar: '45 دقيقة', en: '45 min')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'العلامات المتاحة', en: 'Styles'): LocalizedText(ar: 'AMG • Brembo • BMW M • RS • GTI', en: 'AMG • Brembo • BMW M • RS • GTI'),
            LocalizedText(ar: 'التوافق', en: 'Compatibility'): LocalizedText(ar: 'مرسيدس، أودي، جولف، سكودا، بيجو وجميع السيارات', en: 'Mercedes, Audi, VW Golf, Skoda, Peugeot & all models'),
            LocalizedText(ar: 'ميزة إضافية', en: 'Bonus'): LocalizedText(ar: 'لا يؤثر على ضمان التوكيل أو دهان الكاليبر الأصلي', en: 'Zero paint damage & 100% removable'),
          },
          icon: Icons.disc_full_rounded,
          tintColor: Color(0xFFFDECEC),
          initial: '3M',
        ),
        ProductModel(
          id: 'p_10',
          name: LocalizedText(ar: 'باقة Boost Friday كاليبرات + غسيل وسيشن تصوير', en: 'Boost Friday Caliper Bundle + Wash & Photoshoot'),
          benefit: LocalizedText(
            ar: 'تركيب طقم كاليبرات 3M كامل مع غسيل فوم ومعطر وسيشن تصوير احترافي في المركز',
            en: 'Full 4-wheel 3M reflective caliper install bundled with wash, air freshener & pro photoshoot',
          ),
          category: ProductCategory.brakes,
          price: 1450,
          oldPrice: 1950,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_10a', label: LocalizedText(ar: 'طقم 4 عجلات كامل', en: 'Full 4-Wheel Set'), stock: 9),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.camera_alt_rounded, label: LocalizedText(ar: 'التصوير', en: 'Media'), value: LocalizedText(ar: 'سيشن مجاني', en: 'Free Shoot')),
            ProductSpec(icon: Icons.local_car_wash_rounded, label: LocalizedText(ar: 'الغسيل', en: 'Wash'), value: LocalizedText(ar: 'فوم مجاني', en: 'Free Wash')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الضمان', en: 'Warranty'), value: LocalizedText(ar: 'ثبات فائق', en: 'High-Bond')),
            ProductSpec(icon: Icons.star_rounded, label: LocalizedText(ar: 'الأكثر طلباً', en: 'Top Seller'), value: LocalizedText(ar: '+327 تركيب', en: '327+ Installs')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الحجز', en: 'Booking'): LocalizedText(ar: '01101179922 / 01101189922', en: '01101179922 / 01101189922'),
          },
          icon: Icons.auto_awesome_rounded,
          tintColor: Color(0xFFEBF4FC),
          initial: 'BF',
        ),

        // PPF & WRAPPING (oil) — XPEL PPF, Vinyl Wrap, Black Roof, 3M Tint
        ProductModel(
          id: 'p_1',
          name: LocalizedText(ar: 'فيلم حماية XPEL PPF أصلي (معالجة ذاتية)', en: 'XPEL Genuine Paint Protection Film (PPF)'),
          benefit: LocalizedText(
            ar: 'حماية أصلية ضد الخدوش والزفت والاصفرار — لا تغامر بفيلم رخيص يبوظ دهان عربيتك',
            en: 'Authentic self-healing XPEL film protecting factory paint from rock chips, yellowing & peeling',
          ),
          category: ProductCategory.oil,
          price: 18500,
          oldPrice: 21500,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_1a', label: LocalizedText(ar: 'باقة أمامية (كبوت + اكصدام + رفارف)', en: 'Front Package'), stock: 8),
            ProductVariant(id: 'v_1b', label: LocalizedText(ar: 'سيارة كاملة لامع / مطفي', en: 'Full Body Gloss / Matte'), priceDelta: 34000, stock: 5),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.shield_rounded, label: LocalizedText(ar: 'الماركة', en: 'Brand'), value: LocalizedText(ar: 'XPEL أصلي', en: 'Genuine XPEL')),
            ProductSpec(icon: Icons.auto_fix_high_rounded, label: LocalizedText(ar: 'المعالجة', en: 'Healing'), value: LocalizedText(ar: 'ذاتي بالحرارة', en: 'Self-Healing')),
            ProductSpec(icon: Icons.wb_sunny_rounded, label: LocalizedText(ar: 'الاصفرار', en: 'UV'), value: LocalizedText(ar: 'مضاد للاصفرار', en: 'Anti-Yellow')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الضمان', en: 'Warranty'), value: LocalizedText(ar: 'ضمان رسمي', en: 'Official')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التركيب', en: 'Installation'): LocalizedText(ar: 'قص كمبيوتر بدون كاتر على الدهان', en: 'Precision install with zero paint-blade risk'),
            LocalizedText(ar: 'الفرع', en: 'Branch'): LocalizedText(ar: '17 شارع المقريزي، مصر الجديدة', en: '17 Al-Maqrizi St., Heliopolis'),
          },
          icon: Icons.shield_rounded,
          tintColor: Color(0xFFEBF4FC),
          initial: 'XP',
        ),
        ProductModel(
          id: 'p_2',
          name: LocalizedText(ar: 'رابينج سقف أسود بانوراما + عازل حراري 3M', en: 'Gloss Black Roof Wrap + 3M Thermal Tint'),
          benefit: LocalizedText(
            ar: 'لوك بانوراما رياضي للسقف مع عزل حراري أمريكي 3M يحمي التابلوه ويقلل حرارة الصيف',
            en: 'Sleek panoramic gloss black roof wrap paired with 3M heat-rejection cabin tint',
          ),
          category: ProductCategory.oil,
          price: 4800,
          oldPrice: 5600,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_2a', label: LocalizedText(ar: 'سقف أسود + عازل 3M', en: 'Roof Wrap + 3M Tint'), stock: 12),
            ProductVariant(id: 'v_2b', label: LocalizedText(ar: 'سقف أسود بانوراما فقط', en: 'Black Roof Only'), priceDelta: -2100, stock: 15),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.thermostat_rounded, label: LocalizedText(ar: 'العزل', en: 'Heat Cut'), value: LocalizedText(ar: '3M أصلي', en: '3M Thermal')),
            ProductSpec(icon: Icons.layers_rounded, label: LocalizedText(ar: 'التشطيب', en: 'Finish'), value: LocalizedText(ar: 'لامع بانوراما', en: 'Gloss Black')),
            ProductSpec(icon: Icons.timer_rounded, label: LocalizedText(ar: 'المدة', en: 'Time'), value: LocalizedText(ar: 'ساعتان', en: '2 hours')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الإزالة', en: 'Removal'), value: LocalizedText(ar: 'آمن على البوية', en: 'Paint-Safe')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الألوان', en: 'Options'): LocalizedText(ar: 'متاح أيضاً رابينج تغيير لون كامل للسيارة', en: 'Full color-change vinyl wraps also available'),
          },
          icon: Icons.layers_rounded,
          tintColor: Color(0xFFE8EEF5),
          initial: '3M',
        ),

        // AMBIENT LIGHTING & 130W LED HEADLIGHTS (filters) — 143+ ambient posts + 130W LED Black Friday hero
        ProductModel(
          id: 'p_5',
          name: LocalizedText(ar: 'طقم ليدات 130W فائق الإضاءة (ضمان سنة)', en: '130W High-Output LED Headlights Kit'),
          benefit: LocalizedText(
            ar: 'بطل عروض Boost Friday — رؤية ليلية حادة على الطرق السريعة بدون تشتيت مع ضمان استبدال سنة',
            en: 'Boost Friday bestseller — razor-sharp highway cutoff with 1-year warranty (BOGO during Boost Friday)',
          ),
          category: ProductCategory.filters,
          price: 2550,
          oldPrice: 3100,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_5a', label: LocalizedText(ar: 'طقم H7 / H4 / H11 / 9005', en: 'H7 / H4 / H11 / 9005'), stock: 22),
            ProductVariant(id: 'v_5b', label: LocalizedText(ar: 'عرض Boost Friday (طقمين)', en: 'Boost Friday Duo Pack'), priceDelta: 1950, stock: 7),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.light_mode_rounded, label: LocalizedText(ar: 'القدرة', en: 'Power'), value: LocalizedText(ar: '130W حقيقي', en: '130W Output')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الضمان', en: 'Warranty'), value: LocalizedText(ar: 'ضمان سنة', en: '1-Year')),
            ProductSpec(icon: Icons.flash_on_rounded, label: LocalizedText(ar: 'التوصيل', en: 'Fit'), value: LocalizedText(ar: 'فيشة بفيشة', en: 'Plug & Play')),
            ProductSpec(icon: Icons.local_shipping_rounded, label: LocalizedText(ar: 'الشحن', en: 'Shipping'), value: LocalizedText(ar: 'لكل مصر', en: 'All Egypt')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'لون الإضاءة', en: 'Color Temp'): LocalizedText(ar: 'أبيض ناصع 6000K', en: 'Crisp White 6000K'),
            LocalizedText(ar: 'التبريد', en: 'Cooling'): LocalizedText(ar: 'مروحة تيربو + جسم ألومنيوم', en: 'High-RPM fan + aluminum heatsink'),
          },
          icon: Icons.light_mode_rounded,
          tintColor: Color(0xFFFFF7E6),
          initial: 'LD',
        ),
        ProductModel(
          id: 'p_6',
          name: LocalizedText(ar: 'إضاءة محيطية GPNE Dynamic 64 لون (فيشة بفيشة)', en: 'GPNE Dynamic 64-Color Ambient Lighting Kit'),
          benefit: LocalizedText(
            ar: 'تحكم من الموبايل وتفاعل مع الموسيقى بدون تقطيع ضفيرة — تشطيب مصنع على BMW ومرسيدس وجاجوار',
            en: 'Plug-and-play 64-color RGB with music-sync & app control — zero wire cutting, OEM look',
          ),
          category: ProductCategory.filters,
          price: 4200,
          oldPrice: 4900,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_6a', label: LocalizedText(ar: 'GPNE Dynamic (18 قطعة)', en: 'GPNE Dynamic (18 pcs)'), stock: 11),
            ProductVariant(id: 'v_6b', label: LocalizedText(ar: 'GPNE Crystal + فتحات تيربين', en: 'GPNE Crystal + Turbine Vents'), priceDelta: 2300, stock: 6),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.color_lens_rounded, label: LocalizedText(ar: 'الألوان', en: 'Colors'), value: LocalizedText(ar: '64 لون RGB', en: '64-Color RGB')),
            ProductSpec(icon: Icons.music_note_rounded, label: LocalizedText(ar: 'الموسيقى', en: 'Sync'), value: LocalizedText(ar: 'تفاعل صوتي', en: 'Music Sync')),
            ProductSpec(icon: Icons.smartphone_rounded, label: LocalizedText(ar: 'التحكم', en: 'Control'), value: LocalizedText(ar: 'تطبيق موبايل', en: 'Mobile App')),
            ProductSpec(icon: Icons.cable_rounded, label: LocalizedText(ar: 'التركيب', en: 'Install'), value: LocalizedText(ar: 'فيشة بفيشة', en: 'Plug & Play')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الأمان', en: 'Safety'): LocalizedText(ar: 'لا يؤثر على ضفيرة السيارة أو الضمان', en: 'Zero wire splicing — preserves factory harness'),
            LocalizedText(ar: 'السيارات المجربة', en: 'Proven On'): LocalizedText(ar: 'جاجوار، BMW، هيونداي، هوندا، بيجو ومرسيدس', en: 'Jaguar, BMW, Hyundai, Honda, Peugeot & Mercedes'),
          },
          icon: Icons.flare_rounded,
          tintColor: Color(0xFFEDE7F6),
          initial: 'GP',
        ),

        // SCREENS & WIRELESS CARPLAY (tires) — Exact posted Boost Performance prices!
        ProductModel(
          id: 'p_13',
          name: LocalizedText(ar: 'شاشة XMAX أندرويد كاملة بالفريم والكاميرا', en: 'XMAX Android Screen + Frame & Camera'),
          benefit: LocalizedText(
            ar: 'شاشة XMAX عالية الوضوح مع CarPlay وAndroid Auto وفريم مطابق للتابلوه — تركيب احترافي في المركز',
            en: 'Crisp XMAX Android head unit including custom dash frame & backup camera support',
          ),
          category: ProductCategory.tires,
          price: 3000,
          oldPrice: 3600,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_13a', label: LocalizedText(ar: 'فئة Standard بالفريم (3,000 ج.م)', en: 'Standard + Frame (3,000 EGP)'), stock: 10),
            ProductVariant(id: 'v_13b', label: LocalizedText(ar: 'فئة Pro QLED بالفريم (5,000 ج.م)', en: 'Pro QLED + Frame (5,000 EGP)'), priceDelta: 2000, stock: 7),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.tv_rounded, label: LocalizedText(ar: 'الفريم', en: 'Frame'), value: LocalizedText(ar: 'شامل الفريم', en: 'Included')),
            ProductSpec(icon: Icons.videocam_rounded, label: LocalizedText(ar: 'الكاميرا', en: 'Camera'), value: LocalizedText(ar: 'دعم كاميرا خلفية', en: 'Rear Cam Ready')),
            ProductSpec(icon: Icons.wifi_rounded, label: LocalizedText(ar: 'الاتصال', en: 'Smart'), value: LocalizedText(ar: 'CarPlay / Auto', en: 'CarPlay / Auto')),
            ProductSpec(icon: Icons.local_shipping_rounded, label: LocalizedText(ar: 'الشحن', en: 'Delivery'), value: LocalizedText(ar: 'شحن لكل مصر', en: 'All Egypt')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الماركات المتاحة', en: 'Brands'): LocalizedText(ar: 'XMAX • SK Vision • Winca', en: 'XMAX • SK Vision • Winca'),
            LocalizedText(ar: 'التوجيه', en: 'Support'): LocalizedText(ar: 'تركيب فوري في فرع المقريزي أو شحن مع فيديو شرح', en: 'In-shop install or nationwide shipping with tutorial'),
          },
          icon: Icons.tablet_android_rounded,
          tintColor: Color(0xFFEBF4FC),
          initial: 'XM',
        ),
        ProductModel(
          id: 'p_14',
          name: LocalizedText(ar: 'بوكس Apple CarPlay & Android Auto لاسلكي', en: 'Wireless Apple CarPlay / Android Auto Box'),
          benefit: LocalizedText(
            ar: 'حوّل الكاربلاي السلكي للاسلكي في ثواني أو شغّل YouTube وNetflix على شاشة عربيتك الأصلية',
            en: 'Convert wired CarPlay to instant wireless (1,350 EGP) or upgrade to full screen mirroring (1,850 EGP)',
          ),
          category: ProductCategory.tires,
          price: 1350,
          oldPrice: 1650,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_14a', label: LocalizedText(ar: 'تحويل لاسلكي (1,350 ج.م)', en: 'Cable-to-Wireless (1,350 EGP)'), stock: 16),
            ProductVariant(id: 'v_14b', label: LocalizedText(ar: 'نسخة Screen Mirroring (1,850 ج.م)', en: 'Screen Mirroring Pro (1,850 EGP)'), priceDelta: 500, stock: 11),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.wifi_tethering_rounded, label: LocalizedText(ar: 'الاتصال', en: 'Link'), value: LocalizedText(ar: '5GHz سريع', en: '5GHz Fast')),
            ProductSpec(icon: Icons.usb_rounded, label: LocalizedText(ar: 'التشغيل', en: 'Setup'), value: LocalizedText(ar: 'USB فوري', en: 'Plug & Go')),
            ProductSpec(icon: Icons.apple_rounded, label: LocalizedText(ar: 'الأنظمة', en: 'OS'), value: LocalizedText(ar: 'iOS + Android', en: 'iOS + Android')),
            ProductSpec(icon: Icons.local_shipping_rounded, label: LocalizedText(ar: 'الشحن', en: 'Ship'), value: LocalizedText(ar: 'لكل المحافظات', en: 'Nationwide')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الميزة', en: 'Highlight'): LocalizedText(ar: 'لا يحتاج فك الشاشة الأصلية أو أي تعديل', en: 'No dashboard disassembly required'),
          },
          icon: Icons.cast_connected_rounded,
          tintColor: Color(0xFFE0F7FA),
          initial: 'CP',
        ),

        // BODY KITS & BATTERIES (accessories) — 30% Body Kits Dept + Viral Carbon Wheel + Exact Battery Prices!
        ProductModel(
          id: 'p_17',
          name: LocalizedText(ar: 'طارة كاربون فايبر هاند ميد (Batman Carbon)', en: 'Handmade Carbon-Fiber Batman Steering Wheel'),
          benefit: LocalizedText(
            ar: 'كاربون فايبر أصلي هاند ميد مع قبضة رياضية — واحدة من أكثر تعديلات Boost Performance طلباً',
            en: 'Bespoke handmade carbon-fiber sport steering wheel — our iconic viral custom build',
          ),
          category: ProductCategory.accessories,
          price: 11500,
          oldPrice: 13800,
          compatibleBrands: ['Volkswagen', 'Mercedes-Benz', 'BMW', 'Audi', 'Skoda'],
          variants: [
            ProductVariant(id: 'v_17a', label: LocalizedText(ar: 'كاربون لامع + تطريز أحمر', en: 'Gloss Carbon + Red Stitch'), stock: 4),
            ProductVariant(id: 'v_17b', label: LocalizedText(ar: 'كاربون + ألكانتارا + شريط أزرق', en: 'Carbon + Alcantara + Blue Stripe'), priceDelta: 1200, stock: 3),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.sports_motorsports_rounded, label: LocalizedText(ar: 'الخامة', en: 'Build'), value: LocalizedText(ar: 'كاربون أصلي', en: 'Real Carbon')),
            ProductSpec(icon: Icons.handyman_rounded, label: LocalizedText(ar: 'التصنيع', en: 'Craft'), value: LocalizedText(ar: 'هاند ميد', en: 'Handmade')),
            ProductSpec(icon: Icons.security_rounded, label: LocalizedText(ar: 'الإيرباج', en: 'Airbag'), value: LocalizedText(ar: 'متوافق 100%', en: 'OEM Airbag')),
            ProductSpec(icon: Icons.local_offer_rounded, label: LocalizedText(ar: 'القسم', en: 'Dept'), value: LocalizedText(ar: 'خصم بودي كيت', en: 'Styling Dept')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'التركيب', en: 'Install'): LocalizedText(ar: 'تركيب متكامل مع أزرار الطارة الأصلية', en: 'Full OEM steering controls retained'),
          },
          icon: Icons.sports_motorsports_rounded,
          tintColor: Color(0xFFECEFF1),
          initial: 'CF',
        ),
        ProductModel(
          id: 'p_18',
          name: LocalizedText(ar: 'بودي كيت Golf MK5/MK6/MK7 + شكمانات Valve-Tronic', en: 'Golf MK5/MK6/MK7 Body Kit & Carbon Exhaust Tips'),
          benefit: LocalizedText(
            ar: 'خصم 30% بمناسبة افتتاح قسم البودي كيت — اكصدامات، سبويلرات، شبكات أمامية ومخارج كاربون',
            en: '30% Body Kits department launch offer — sport bumpers, spoilers, grilles & valve-tronic carbon tips',
          ),
          category: ProductCategory.accessories,
          price: 7900,
          oldPrice: 11200,
          compatibleBrands: ['Volkswagen', 'Audi', 'Mercedes-Benz', 'BMW', 'Skoda'],
          variants: [
            ProductVariant(id: 'v_18a', label: LocalizedText(ar: 'اكصدام رياضي + شبكة', en: 'Sport Bumper + Grille'), stock: 6),
            ProductVariant(id: 'v_18b', label: LocalizedText(ar: 'شكمان Valve-Tronic + مخارج كاربون', en: 'Valve-Tronic + Carbon Tips'), priceDelta: -1400, stock: 9),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.local_offer_rounded, label: LocalizedText(ar: 'العرض', en: 'Promo'), value: LocalizedText(ar: 'خصم 30%', en: '30% Launch Off')),
            ProductSpec(icon: Icons.directions_car_rounded, label: LocalizedText(ar: 'المقاس', en: 'Fitment'), value: LocalizedText(ar: 'مطابق للمصنع', en: 'Direct Fit')),
            ProductSpec(icon: Icons.build_rounded, label: LocalizedText(ar: 'الخامة', en: 'Material'), value: LocalizedText(ar: 'PP / كاربون', en: 'OEM PP / Carbon')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'المعرض', en: 'Show'), value: LocalizedText(ar: 'Auto Tech', en: 'Auto Tech')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'الموديلات', en: 'Models'): LocalizedText(ar: 'Golf MK5/6/7، مرسيدس، BMW، أودي والمزيد', en: 'Golf MK5/6/7, Mercedes, BMW, Audi & more'),
          },
          icon: Icons.directions_car_filled_rounded,
          tintColor: Color(0xFFEBF4FC),
          initial: 'BK',
        ),
        ProductModel(
          id: 'p_19',
          name: LocalizedText(ar: 'بطارية Mutlu تركي أصلية (ضمان استبدال 12 شهر)', en: 'Mutlu Turkish Battery (12-Month Warranty)'),
          benefit: LocalizedText(
            ar: 'أداء تشغيل قوي في الصيف والشتاء مع ضمان استبدال فوري 12 شهر وسعر Boost Performance الحصري',
            en: 'Reliable Turkish Mutlu battery at 2,450 EGP with 12-month direct replacement warranty',
          ),
          category: ProductCategory.accessories,
          price: 2450,
          oldPrice: 2750,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_19a', label: LocalizedText(ar: '60 أمبير (2,450 ج.م)', en: '60Ah (2,450 EGP)'), stock: 16),
            ProductVariant(id: 'v_19b', label: LocalizedText(ar: '70 أمبير', en: '70Ah'), priceDelta: 450, stock: 10),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.battery_charging_full_rounded, label: LocalizedText(ar: 'الضمان', en: 'Warranty'), value: LocalizedText(ar: '12 شهر استبدال', en: '12-Mo Swap')),
            ProductSpec(icon: Icons.public_rounded, label: LocalizedText(ar: 'المنشأ', en: 'Origin'), value: LocalizedText(ar: 'تركيا', en: 'Turkey')),
            ProductSpec(icon: Icons.bolt_rounded, label: LocalizedText(ar: 'التشغيل', en: 'Crank'), value: LocalizedText(ar: 'تدوير فوري', en: 'High CCA')),
            ProductSpec(icon: Icons.build_rounded, label: LocalizedText(ar: 'التركيب', en: 'Install'), value: LocalizedText(ar: 'مجاني بالفرع', en: 'Free In-Shop')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'ماركات أخرى', en: 'Also Available'): LocalizedText(ar: 'Varta • Bosch • GM • ACDelco', en: 'Varta • Bosch • GM • ACDelco'),
          },
          icon: Icons.battery_charging_full_rounded,
          tintColor: Color(0xFFECFDF3),
          initial: 'MT',
        ),
        ProductModel(
          id: 'p_20',
          name: LocalizedText(ar: 'بطارية Varta Dynamic SLI D43 الألمانية', en: 'Varta Dynamic SLI D43 Battery'),
          benefit: LocalizedText(
            ar: 'اعتمادية ألمانية فائقة للسيارات الحديثة والإضافات الكهربائية والشاشات والإضاءة المحيطية',
            en: 'German-engineered Varta Dynamic SLI D43 at 2,999 EGP — ideal for cars with ambient lighting & screens',
          ),
          category: ProductCategory.accessories,
          price: 2999,
          oldPrice: 3350,
          compatibleBrands: ['ALL'],
          variants: [
            ProductVariant(id: 'v_20a', label: LocalizedText(ar: 'D43 – 60Ah (2,999 ج.م)', en: 'D43 – 60Ah (2,999 EGP)'), stock: 12),
          ],
          keySpecs: [
            ProductSpec(icon: Icons.battery_std_rounded, label: LocalizedText(ar: 'الموديل', en: 'Model'), value: LocalizedText(ar: 'Dynamic D43', en: 'Dynamic D43')),
            ProductSpec(icon: Icons.verified_rounded, label: LocalizedText(ar: 'الجودة', en: 'Quality'), value: LocalizedText(ar: 'تكنولوجيا ألمانية', en: 'German Tech')),
            ProductSpec(icon: Icons.bolt_rounded, label: LocalizedText(ar: 'الشبكة', en: 'Grid'), value: LocalizedText(ar: 'PowerFrame', en: 'PowerFrame')),
            ProductSpec(icon: Icons.local_shipping_rounded, label: LocalizedText(ar: 'التوصيل', en: 'Ship'), value: LocalizedText(ar: 'شحن لكل مصر', en: 'All Egypt')),
          ],
          fullSpecs: {
            LocalizedText(ar: 'مناسب لـ', en: 'Ideal For'): LocalizedText(ar: 'السيارات المجهزة بشاشات وإضاءة محيطية وليدات', en: 'Cars equipped with Android screens, LEDs & ambient kits'),
          },
          icon: Icons.battery_full_rounded,
          tintColor: Color(0xFFEBF4FC),
          initial: 'VT',
        ),
      ];

  static List<CouponModel> coupons() {
    final now = _now;
    return [
      CouponModel(
        code: 'BOOST30',
        title: const LocalizedText(
          ar: 'خصم 30% على قسم البودي كيت والسبويلرات',
          en: '30% off Body Kits, Spoilers & Exhausts',
        ),
        conditions: const LocalizedText(
          ar: 'بمناسبة افتتاح قسم البودي كيت • للطلبات فوق 3,000 ج.م',
          en: 'Body Kits dept launch promo • Orders above 3,000 EGP',
        ),
        discountPercent: 30,
        minOrder: 3000,
        maxDiscount: 2500,
        expiryDate: now.add(const Duration(days: 45)),
        status: CouponStatus.available,
      ),
      CouponModel(
        code: 'CALIPER15',
        title: const LocalizedText(
          ar: 'خصم 15% على كاليبرات 3M العاكسة + غسيل مجاني',
          en: '15% off 3M Reflective Calipers + Free Wash',
        ),
        conditions: const LocalizedText(
          ar: 'شامل سيشن تصوير ومعطر • للطلبات فوق 1,000 ج.م',
          en: 'Includes photoshoot & freshener • Min order 1,000 EGP',
        ),
        discountPercent: 15,
        minOrder: 1000,
        maxDiscount: 400,
        expiryDate: now.add(const Duration(days: 30)),
        status: CouponStatus.available,
      ),
      CouponModel(
        code: 'XPEL20',
        title: const LocalizedText(
          ar: 'خصم 20% على أفلام الحماية XPEL والرابينج',
          en: '20% off XPEL PPF & Full Vinyl Wrapping',
        ),
        conditions: const LocalizedText(
          ar: 'في فرع المقريزي مصر الجديدة • للطلبات فوق 4,000 ج.م',
          en: 'At Heliopolis Al-Maqrizi branch • Min order 4,000 EGP',
        ),
        discountPercent: 20,
        minOrder: 4000,
        maxDiscount: 3500,
        expiryDate: now.add(const Duration(days: 60)),
        status: CouponStatus.available,
      ),
      CouponModel(
        code: 'AMBIENT10',
        title: const LocalizedText(
          ar: 'خصم 10% على إضاءة GPNE المحيطية 64 لون',
          en: '10% off GPNE 64-Color Ambient Lighting',
        ),
        conditions: const LocalizedText(
          ar: 'تم استخدامه في فاتورة سابقة',
          en: 'Used on a previous install',
        ),
        discountPercent: 10,
        minOrder: 2000,
        maxDiscount: 500,
        expiryDate: now.add(const Duration(days: 20)),
        status: CouponStatus.used,
      ),
      CouponModel(
        code: 'LED2025',
        title: const LocalizedText(
          ar: 'عرض Boost Friday على ليدات 130W',
          en: 'Boost Friday 130W LED Headlights Promo',
        ),
        conditions: const LocalizedText(
          ar: 'انتهت صلاحية العرض الموسمي',
          en: 'Seasonal campaign has ended',
        ),
        discountPercent: 25,
        minOrder: 2000,
        maxDiscount: 700,
        expiryDate: now.subtract(const Duration(days: 15)),
        status: CouponStatus.expired,
      ),
    ];
  }

  static List<PointsEntry> pointsHistory() {
    final now = _now;
    return [
      PointsEntry(
        id: 'pt_1',
        title: const LocalizedText(ar: 'تركيب كاليبرات 3M العاكسة – فرع المقريزي', en: '3M Reflective Calipers – Heliopolis'),
        points: 350,
        date: now.subtract(const Duration(days: 4)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_2',
        title: const LocalizedText(ar: 'دعوة صديق لـ Boost Performance (أحمد سامي)', en: 'Friend referral (Ahmed Samy)'),
        points: 250,
        date: now.subtract(const Duration(days: 11)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_3',
        title: const LocalizedText(ar: 'استبدال نقاط في طلب المتجر #BP-1042', en: 'Redeemed on Shop Order #BP-1042'),
        points: 200,
        date: now.subtract(const Duration(days: 16)),
        isEarned: false,
      ),
      PointsEntry(
        id: 'pt_4',
        title: const LocalizedText(ar: 'شراء ليدات 130W وبوكس CarPlay لاسلكي', en: '130W LED Kit & Wireless CarPlay Box'),
        points: 390,
        date: now.subtract(const Duration(days: 16)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_5',
        title: const LocalizedText(ar: 'تركيب إضاءة محيطية GPNE Dynamic 64 لون', en: 'GPNE Dynamic 64-Color Ambient Install'),
        points: 420,
        date: now.subtract(const Duration(days: 38)),
        isEarned: true,
      ),
      PointsEntry(
        id: 'pt_6',
        title: const LocalizedText(ar: 'مكافأة الانضمام لنادي Boost Club', en: 'Boost Club Welcome Bonus'),
        points: 100,
        date: now.subtract(const Duration(days: 70)),
        isEarned: true,
      ),
    ];
  }

  static List<InvoiceModel> invoices() {
    final now = _now;
    return [
      InvoiceModel(
        id: 'inv_1',
        number: 'BP-2026-1048',
        date: now.subtract(const Duration(days: 12)),
        carLabel: 'Volkswagen Golf MK7 2023',
        type: InvoiceType.service,
        status: InvoiceStatus.paid,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'كاليبرات 3M العاكسة (أحمر Brembo)', en: '3M Reflective Calipers (Red Brembo)'),
            qty: 1,
            unitPrice: 1200,
          ),
          InvoiceLineItem(
            title: LocalizedText(ar: 'طقم ليدات 130W (ضمان سنة)', en: '130W LED Headlights Kit (1-Yr Warranty)'),
            qty: 1,
            unitPrice: 2550,
          ),
        ],
        subtotal: 3750,
        discount: 350,
        pointsDiscount: 50,
        shipping: 0,
        total: 3350,
      ),
      InvoiceModel(
        id: 'inv_2',
        number: 'BP-2026-1042',
        date: now.subtract(const Duration(days: 26)),
        carLabel: 'Mercedes-Benz C180 AMG 2022',
        type: InvoiceType.shop,
        status: InvoiceStatus.paid,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'بوكس CarPlay لاسلكي (Screen Mirroring)', en: 'Wireless CarPlay Box (Screen Mirroring)'),
            qty: 1,
            unitPrice: 1850,
          ),
          InvoiceLineItem(
            title: LocalizedText(ar: 'بطارية Mutlu تركي (ضمان 12 شهر)', en: 'Mutlu Turkish Battery (12-Mo Warranty)'),
            qty: 1,
            unitPrice: 2450,
          ),
        ],
        subtotal: 4300,
        discount: 0,
        pointsDiscount: 200,
        shipping: 0,
        total: 4100,
      ),
      InvoiceModel(
        id: 'inv_3',
        number: 'BP-2026-1035',
        date: now.subtract(const Duration(days: 41)),
        carLabel: 'Volkswagen Golf MK7 2023',
        type: InvoiceType.service,
        status: InvoiceStatus.unpaid,
        items: const [
          InvoiceLineItem(
            title: LocalizedText(ar: 'شاشة XMAX أندرويد بالفريم والكاميرا', en: 'XMAX Android Screen + Frame & Camera'),
            qty: 1,
            unitPrice: 3000,
          ),
        ],
        subtotal: 3000,
        discount: 0,
        pointsDiscount: 0,
        shipping: 0,
        total: 3000,
      ),
    ];
  }

  static List<DocumentModel> documents() {
    final now = _now;
    return [
      DocumentModel(
        id: 'doc_1',
        type: DocumentType.insurance,
        number: 'XPEL-WR-994201',
        issueDate: now.subtract(const Duration(days: 380)),
        expiryDate: now.subtract(const Duration(days: 15)),
        carId: 'car_1',
        hasPhoto: true,
        remind30: true,
        remind14: true,
        remind7: true,
      ),
      DocumentModel(
        id: 'doc_2',
        type: DocumentType.carLicense,
        number: 'LIC-CA-48219',
        issueDate: now.subtract(const Duration(days: 347)),
        expiryDate: now.add(const Duration(days: 18)),
        carId: 'car_1',
        hasPhoto: false,
        remind30: true,
        remind14: true,
        remind7: true,
      ),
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
    ];
  }

  static List<NewsArticle> newsArticles() {
    final now = _now;
    return [
      NewsArticle(
        id: 'n_1',
        title: const LocalizedText(
          ar: 'عروض Boost Friday: ليدات 130W وكاليبرات 3M العاكسة بـ 6 ألوان',
          en: 'Boost Friday Deals: 130W LED Headlights & 6-Color 3M Calipers',
        ),
        summary: const LocalizedText(
          ar: 'أقوى عروض السنة في Boost Performance مع غسيل فوم وسيشن تصوير مجاني وضمان سنة على الليدات.',
          en: 'Our biggest deals of the year — 130W LEDs at 2,550 EGP (1-yr warranty) & Brembo caliper bundles with free wash and photoshoot.',
        ),
        body: const LocalizedText(
          ar: 'استمتع بعروض Boost Friday الحصرية في فرعنا بـ 17 شارع المقريزي مصر الجديدة أو عبر الشحن لجميع محافظات مصر.\n\n• ليدات 130W أصلية بضمان سنة (2,550 ج.م وعرض طقم + طقم مجاناً في البلاك فرايداي)\n• كاليبرات 3M العاكسة 6 ألوان مع غسيل وسيشن تصوير ومعطر مجاني\n• للحجز والاستفسار: 01101179922 / 01101189922.',
          en: 'Claim exclusive Boost Friday deals at 17 Al-Maqrizi St., Heliopolis or order with nationwide Egypt shipping.\n\n• 130W LED headlights with 1-year warranty (2,550 EGP & Boost Friday BOGO)\n• 6-color 3M reflective Brembo/AMG calipers with free wash, air freshener & photoshoot\n• Call or WhatsApp: 01101179922 / 01101189922.',
        ),
        category: NewsCategory.offers,
        date: now.subtract(const Duration(days: 2)),
        tintColor: const Color(0xFFFDECEC),
        icon: Icons.local_offer_rounded,
        isFeatured: true,
      ),
      NewsArticle(
        id: 'n_2',
        title: const LocalizedText(
          ar: 'ليه فيلم الحماية الرخيص بيبوظ دهان عربيتك؟ الفرق الحقيقي مع XPEL',
          en: 'Why cheap PPF ruins factory paint — real XPEL comparison',
        ),
        summary: const LocalizedText(
          ar: 'شوف اللي حصل مع الأفلام المقلدة بعد شهور قليلة من الشمس وليه XPEL الأصلي بيحافظ على قيمة عربيتك.',
          en: 'Real shop proof showing how low-grade films yellow, crack, and peel — and why genuine XPEL protects your paint.',
        ),
        body: const LocalizedText(
          ar: 'الأفلام الرخيصة بتصفر وتتشقق في شمس مصر وتلزق في الورنيش الأصلي لدرجة إن إزالتها بتشيل الدهان معها.\n\nفي Boost Performance بنشتغل بأفلام XPEL الأصلية ذاتية المعالجة بالحرارة مع تركيب احترافي يحفظ دهان عربيتك زي ما خرجت من المصنع.',
          en: 'Cheap protection film yellows, cracks in Egypt’s summer heat, and bonds aggressively to clear coat.\n\nAt Boost Performance we install authentic self-healing XPEL PPF so your factory paint stays spotless and safe to remove years later.',
        ),
        category: NewsCategory.tips,
        date: now.subtract(const Duration(days: 5)),
        tintColor: const Color(0xFFEBF4FC),
        icon: Icons.shield_rounded,
      ),
      NewsArticle(
        id: 'n_3',
        title: const LocalizedText(
          ar: 'افتتاح قسم البودي كيت بخصم 30% + مشاركتنا في معرض Auto Tech',
          en: 'Body Kits Department launches with 30% Off + Auto Tech Showcase',
        ),
        summary: const LocalizedText(
          ar: 'اكصدامات Golf MK5/6/7، سبويلرات، شبكات، فوانيس معدلة، وشكمانات Valve-Tronic بمخارج كاربون.',
          en: 'Explore sport bumpers, grilles, custom headlights, handmade carbon steering wheels & valve-tronic exhausts.',
        ),
        body: const LocalizedText(
          ar: 'بعد مشاركتنا المميزة في معرض Auto Tech، أطلقنا قسم البودي كيت المتكامل بخصم 30% على التجهيزات الخارجية.\n\nاستخدم كود BOOST30 من قسم المكافآت أو احجز معاينة لعربيتك في فرع مصر الجديدة.',
          en: 'Following our Auto Tech exhibition showcase, our dedicated Body Kits department is now live with 30% launch savings.\n\nApply code BOOST30 in Rewards or book an in-shop fitment at our Heliopolis branch.',
        ),
        category: NewsCategory.serviceCenter,
        date: now.subtract(const Duration(days: 9)),
        tintColor: const Color(0xFFE8EEF5),
        icon: Icons.storefront_rounded,
      ),
      NewsArticle(
        id: 'n_4',
        title: const LocalizedText(
          ar: 'شاشات XMAX أندرويد وبوكس CarPlay لاسلكي — شحن لكل محافظات مصر',
          en: 'XMAX Android Screens (3,000 EGP) & Wireless CarPlay Boxes — Nationwide Shipping',
        ),
        summary: const LocalizedText(
          ar: 'شاشات XMAX شاملة الفريم (3,000 و5,000 ج.م) وبوكس CarPlay اللاسلكي (1,350 و1,850 ج.م) مع شحن فوري.',
          en: 'XMAX screens with frame at 3,000 / 5,000 EGP and Wireless CarPlay boxes at 1,350 / 1,850 EGP shipped across Egypt.',
        ),
        body: const LocalizedText(
          ar: 'كل الشاشات والأجهزة الكهربائية في Boost Performance بتيجي بتركيب فيشة بفيشة بدون تقطيع ضفيرة، مع فيديوهات شرح خطوة بخطوة وخدمة شحن سريعة لجميع محافظات مصر.',
          en: 'Every XMAX, SK Vision, and Winca screen plus GPNE ambient kit installs plug-and-play with zero wire cutting — available in-shop or shipped anywhere in Egypt.',
        ),
        category: NewsCategory.offers,
        date: now.subtract(const Duration(days: 14)),
        tintColor: const Color(0xFFECFDF3),
        icon: Icons.local_shipping_rounded,
      ),
    ];
  }

  static List<NotificationItem> notifications() {
    final now = _now;
    return [
      NotificationItem(
        id: 'notif_1',
        title: const LocalizedText(
          ar: 'كود BOOST30 متاح الآن — خصم 30% على البودي كيت',
          en: 'BOOST30 is live — 30% off Body Kits',
        ),
        subtitle: const LocalizedText(
          ar: 'فعّل الكود من قسم المكافآت قبل انتهاء العرض',
          en: 'Apply it in Rewards before the launch promo ends',
        ),
        date: now.subtract(const Duration(hours: 2)),
        targetRoute: '/rewards',
        icon: Icons.local_offer_rounded,
        tone: NotificationTone.success,
      ),
      NotificationItem(
        id: 'notif_2',
        title: const LocalizedText(
          ar: 'عرض Boost Friday: ليدات 130W بـ 2,550 ج.م بضمان سنة',
          en: 'Boost Friday: 130W LED Kit at 2,550 EGP (1-Yr Warranty)',
        ),
        subtitle: const LocalizedText(
          ar: 'متاح التركيب في المقريزي أو الشحن لكل المحافظات',
          en: 'In-shop install in Heliopolis or nationwide shipping',
        ),
        date: now.subtract(const Duration(days: 1)),
        targetRoute: '/shop',
        icon: Icons.bolt_rounded,
        tone: NotificationTone.warning,
      ),
      NotificationItem(
        id: 'notif_3',
        title: const LocalizedText(
          ar: 'تم إصدار فاتورة #BP-2026-1048',
          en: 'Invoice #BP-2026-1048 is ready',
        ),
        subtitle: const LocalizedText(
          ar: 'كاليبرات 3M + ليدات 130W • 3,350 ج.م (مدفوعة)',
          en: '3M Calipers + 130W LEDs • 3,350 EGP (Paid)',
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
