/* سكلمى — خمّن اللهجة والمثل (110 كلمة ومثل بدون تكرار + فلتر لهجات + تحدي يومي) */
(function () {
  const ROUND_LEN = 5;

  const DIALECT_FILTERS = [
    { id: 'all', label: '🌍 الكل' },
    { id: 'iq', label: '🇮🇶 عراقية' },
    { id: 'gulf', label: '🇸🇦 خليجية' },
    { id: 'eg', label: '🇪🇬 مصرية' },
    { id: 'levant', label: '🇱🇧 شامية' }
  ];

  const BANK = [
    // 🇮🇶 عراقية (28)
    { id: 'iq_01', lang: 'iq', word: 'شاكو ماكو', region: '🇮🇶 عراقية', example: '«هلا يا غالي، شاكو ماكو؟»', answer: 'ما الأخبار؟', options: ['ما الأخبار؟', 'وين رايح؟', 'ليش متأخر؟', 'كم الساعة؟'], hint: 'تقال بالتحية اليومية بين الأصحاب.' },
    { id: 'iq_02', lang: 'iq', word: 'خوش', region: '🇮🇶 عراقية', example: '«والله خوش فكرة!»', answer: 'جيد / ممتاز', options: ['جيد / ممتاز', 'غريب', 'مزعج', 'غالي جداً'], hint: 'تستخدم لوصف شيء يعجبك.' },
    { id: 'iq_03', lang: 'iq', word: 'معود', region: '🇮🇶 عراقية', example: '«شبيك يا معود؟»', answer: 'يا صاحبي / يا أخي', options: ['يا صاحبي / يا أخي', 'يا متأخر', 'يا غريب', 'يا تاجر'], hint: 'نداء لطيف ومألوف بالحديث اليومي.' },
    { id: 'iq_04', lang: 'iq', word: 'باچر', region: '🇮🇶 عراقية', example: '«أمرلك باچر الصبح»', answer: 'غداً', options: ['غداً', 'البارحة', 'الآن', 'بعد أسبوع'], hint: 'مرتبطة بالوقت القادم.' },
    { id: 'iq_05', lang: 'iq', word: 'تمن', region: '🇮🇶 عراقية', example: '«الغدا اليوم تمن وقيمة»', answer: 'الأرز', options: ['الأرز', 'الخبز', 'العدس', 'اللبن'], hint: 'طبق أساسي على السفرة العراقية.' },
    { id: 'iq_06', lang: 'iq', word: 'ميز', region: '🇮🇶 عراقية', example: '«حط الكاسة على الميز»', answer: 'الطاولة', options: ['الطاولة', 'الكرسي', 'الرف', 'الباب'], hint: 'قطعة أثاث بالبيت.' },
    { id: 'iq_07', lang: 'iq', word: 'هسه', region: '🇮🇶 عراقية', example: '«هسه أجيك، لا تروح»', answer: 'الآن / حالياً', options: ['الآن / حالياً', 'أمس', 'الأسبوع الجاي', 'الفجر'], hint: 'تقابل «هلّق» بالشامية.' },
    { id: 'iq_08', lang: 'iq', word: 'ما يخالف', region: '🇮🇶 عراقية', example: '«تأخرت شوي — ما يخالف حبيبي»', answer: 'لا بأس / عادي', options: ['لا بأس / عادي', 'أنا غاضب', 'ممنوع', 'تأخرت كثيراً'], hint: 'تعبير للتسامح واللطف.' },
    { id: 'iq_09', lang: 'iq', word: 'چاي', region: '🇮🇶 عراقية', example: '«صبّلنا استكان چاي مهيل»', answer: 'الشاي', options: ['الشاي', 'القهوة', 'العصير', 'الحليب'], hint: 'أشهر مشروب في كل بيت ومقهى عراقي.' },
    { id: 'iq_10', lang: 'iq', word: 'ترا', region: '🇮🇶 عراقية', example: '«ترا الجو اليوم يجنن»', answer: 'بصراحة / اعلم أن', options: ['بصراحة / اعلم أن', 'انتظر', 'مستحيل', 'يمكن'], hint: 'كلمة تستعمل للتأكيد والتنبيه.' },
    { id: 'iq_11', lang: 'iq', word: 'بزونة', region: '🇮🇶 عراقية', example: '«البزونة نايمة عالعتبة»', answer: 'القطة', options: ['القطة', 'العصفور', 'السمكة', 'البطة'], hint: 'حيوان أليف يحب اللعب والحليب.' },
    { id: 'iq_12', lang: 'iq', word: 'هواية', region: '🇮🇶 عراقية', example: '«صار لي هواية ما شفتك»', answer: 'كثيراً / وقت طويل', options: ['كثيراً / وقت طويل', 'دقيقتين', 'قليلاً', 'بالغلط'], hint: 'تأتي بمعنى الكثرة (تختلف عن كلمة هواية بالفصحى).' },
    { id: 'iq_13', lang: 'iq', word: 'خطية', region: '🇮🇶 عراقية', example: '«خطية، ظل يشتغل للشمس»', answer: 'مسكين / يستاهل الشفقة', options: ['مسكين / يستاهل الشفقة', 'محظوظ', 'مغرور', 'قوي'], hint: 'تقال للتعاطف مع شخص تعبان أو مظلوم.' },
    { id: 'iq_14', lang: 'iq', word: 'حيل', region: '🇮🇶 عراقية', example: '«تعبان حيل اليوم»', answer: 'جداً / بقوة', options: ['جداً / بقوة', 'قليلاً', 'بهدوء', 'تقريباً'], hint: 'تستخدم لتقوية الصفة.' },
    { id: 'iq_15', lang: 'iq', word: 'گاع', region: '🇮🇶 عراقية', example: '«اقعد عالگاع وارتاح»', answer: 'الأرض', options: ['الأرض', 'السقف', 'الشباك', 'السيارة'], hint: 'كل ما يمشي عليه الإنسان.' },
    { id: 'iq_16', lang: 'iq', word: 'شعندك', region: '🇮🇶 عراقية', example: '«شعندك كاعد لوحدك؟»', answer: 'ما السبب / ماذا لديك؟', options: ['ما السبب / ماذا لديك؟', 'وين ساكن؟', 'كم عمرك؟', 'شنو أكلت؟'], hint: 'سؤال استفسار يومي.' },
    { id: 'iq_17', lang: 'iq', word: 'ماكو', region: '🇮🇶 عراقية', example: '«ماكو كهرباء هسه»', answer: 'لا يوجد', options: ['لا يوجد', 'ممتاز', 'موجود بكثرة', 'قريب'], hint: 'عكس «أكو».' },
    { id: 'iq_18', lang: 'iq', word: 'لگيت', region: '🇮🇶 عراقية', example: '«لگيت المفاتيح تحت المخدة!»', answer: 'وجدت', options: ['وجدت', 'ضاع', 'اشتريت', 'رميت'], hint: 'تقال عندما تجد شيئاً ضائعاً.' },
    { id: 'iq_19', lang: 'iq', word: 'طرمه', region: '🇮🇶 عراقية', example: '«صفّ السيارة بالطرمة»', answer: 'فناء / ساحة البيت الأمامية', options: ['فناء / ساحة البيت الأمامية', 'المطبخ', 'غرفة النوم', 'المخزن'], hint: 'المكان المكشوف داخل باب الدار.' },
    { id: 'iq_20', lang: 'iq', word: 'بنكة', region: '🇮🇶 عراقية', example: '«شغّل البنكة الجو صار حار»', answer: 'المروحة', options: ['المروحة', 'المكنسة', 'الثلاجة', 'المدفأة'], hint: 'جهاز يدوّر الهواء بالسقف أو الغرفة.' },
    { id: 'iq_21', lang: 'iq', word: 'خاشوگة', region: '🇮🇶 عراقية', example: '«جيب خاشوگة للشوربة»', answer: 'الملعقة', options: ['الملعقة', 'السكين', 'الشوكة', 'الصحن'], hint: 'أداة للأكل.' },
    { id: 'iq_22', lang: 'iq', word: 'جدر', region: '🇮🇶 عراقية', example: '«اقلب الجدر يا بطل!»', answer: 'طنجرة / قدر الطبخ', options: ['طنجرة / قدر الطبخ', 'كوب الشاي', 'الموقد', 'السفرة'], hint: 'نطبخ به الدولمة والتمن!' },
    { id: 'iq_23', lang: 'iq', word: 'دوشك', region: '🇮🇶 عراقية', example: '«مدّ الدوشك للضيف»', answer: 'فرشة النوم', options: ['فرشة النوم', 'الباب', 'الستارة', 'الكرسي'], hint: 'قطعة للنوم والراحة.' },
    { id: 'iq_24', lang: 'iq', word: 'قبق', region: '🇮🇶 عراقية', example: '«وين قبق البطّل؟»', answer: 'الغطاء', options: ['الغطاء', 'العلامة', 'القاع', 'المقبض'], hint: 'يُغلق به الإناء أو القنينة.' },
    { id: 'iq_25', lang: 'iq', word: 'مگدي / گعود', region: '🇮🇶 عراقية', example: '«على بختك، اقعد واستريح» — (چرباية)', answer: 'سرير النوم', options: ['سرير النوم', 'الخزانة', 'المطبخ', 'البلكونة'], hint: 'تنام عليه بالليل (الكلمة بين القوسين!).' },
    { id: 'iq_26', lang: 'iq', word: 'فدوة', region: '🇮🇶 عراقية', example: '«فدوة لكلبك يا غالي»', answer: 'أفديك / كلمة محبة ولطف', options: ['أفديك / كلمة محبة ولطف', 'انتبه!', 'ابتعد', 'غاضب منك'], hint: 'من أرقّ كلمات المجاملة والمحبة.' },
    { id: 'iq_27', lang: 'iq', word: 'طايح حظه', region: '🇮🇶 عراقية', example: '«الجوال القديم صار طايح حظه»', answer: 'متعطّل / حالته سيئة', options: ['متعطّل / حالته سيئة', 'جديد فاخر', 'غالي جداً', 'سريع'], hint: 'تصف غرضاً انتهى عمره.' },
    { id: 'iq_28', lang: 'iq', word: 'يولي / خويي', region: '🇮🇶 عراقية', example: '«شلونك خويي؟»', answer: 'يا أخي العزيز', options: ['يا أخي العزيز', 'يا مديري', 'يا جاري', 'يا غريب'], hint: 'كلمة قريبة من القلب بين الشباب.' },

    // 🇸🇦 خليجية (28)
    { id: 'gf_01', lang: 'gulf', word: 'وايد', region: '🇸🇦 خليجية', example: '«المكان حلو وايد!»', answer: 'كثيراً / جداً', options: ['كثيراً / جداً', 'قليلاً', 'بعيداً', 'قديم'], hint: 'عكس «شوية».' },
    { id: 'gf_02', lang: 'gulf', word: 'صج', region: '🇸🇦 خليجية', example: '«صج والله؟ ما أصدق!»', answer: 'حقاً / فعلاً', options: ['حقاً / فعلاً', 'مزاح', 'مستحيل', 'ممكن'], hint: 'تستخدم للاستغراب والتأكد.' },
    { id: 'gf_03', lang: 'gulf', word: 'سوالف', region: '🇸🇦 خليجية', example: '«خلينا نقعد ونسولف»', answer: 'أحاديث وقصص', options: ['أحاديث وقصص', 'مشاكل', 'ألعاب', 'ملابس'], hint: 'تحلو مع القهوة والشاي.' },
    { id: 'gf_04', lang: 'gulf', word: 'غشيم', region: '🇸🇦 خليجية', example: '«لا تزعل، لسا غشيم بالسواقة»', answer: 'قليل الخبرة / مبتدئ', options: ['قليل الخبرة / مبتدئ', 'خبير', 'سريع الغضب', 'بخيل'], hint: 'وصف لشخص أول مرة يجرب شي.' },
    { id: 'gf_05', lang: 'gulf', word: 'كشخة', region: '🇸🇦 خليجية', example: '«طالع اليوم كشخة!»', answer: 'أنيق ومرتب', options: ['أنيق ومرتب', 'مستعجل', 'تعبان', 'جوعان'], hint: 'تقال لما شخص يلبس حلو.' },
    { id: 'gf_06', lang: 'gulf', word: 'خاق / مستانس', region: '🇸🇦 خليجية', example: '«أنا مستانس اليوم بالخبر»', answer: 'سعيد ومبسوط', options: ['سعيد ومبسوط', 'حزين', 'متوتر', 'نعسان'], hint: 'شعور الفرح والارتياح.' },
    { id: 'gf_07', lang: 'gulf', word: 'طفشان', region: '🇸🇦 خليجية', example: '«طفشان من قعدة البيت»', answer: 'يشعر بالملل', options: ['يشعر بالملل', 'مرتاح جداً', 'متحمس', 'مستعجل'], hint: 'تقابل «زهقان» بالمصرية.' },
    { id: 'gf_08', lang: 'gulf', word: 'دريشة', region: '🇸🇦 خليجية', example: '«افتح الدريشة خل الهوا يدخل»', answer: 'النافذة / الشباك', options: ['النافذة / الشباك', 'الخزانة', 'الباب', 'الدرج'], hint: 'يدخل منها الضوء والهواء.' },
    { id: 'gf_09', lang: 'gulf', word: 'يبيلك', region: '🇸🇦 خليجية', example: '«يبيلك راحة كم يوم»', answer: 'تحتاج / يلزمك', options: ['تحتاج / يلزمك', 'ممنوع عليك', 'لا تريد', 'نسيت'], hint: 'مشتقة من «يبغي».' },
    { id: 'gf_10', lang: 'gulf', word: 'فديتك', region: '🇸🇦 خليجية', example: '«تسلم وفديتك ما قصرت»', answer: 'عبارة شكر ومحبة', options: ['عبارة شكر ومحبة', 'عتاب', 'تحذير', 'وداع رسمي'], hint: 'تقال عند المودة والتقدير.' },
    { id: 'gf_11', lang: 'gulf', word: 'قار / زحمة', region: '🇸🇦 خليجية', example: '«طريق الدوام اليوم زحمة — (خوّي)»', answer: 'صديقي / رفيقي', options: ['صديقي / رفيقي', 'أستاذي', 'عمي', 'عدوي'], hint: 'من يخاويك بالطريق (الكلمة بين القوسين).' },
    { id: 'gf_12', lang: 'gulf', word: 'طاح حظه / يفشل', region: '🇸🇦 خليجية', example: '«هالفيلم يفشل من كثر الملل — (سنافي)»', answer: 'شهم وكريم وسباق للخير', options: ['شهم وكريم وسباق للخير', 'كسول', 'صامت', 'بخيل'], hint: 'مدح بدوي وخليجي أصيل.' },
    { id: 'gf_13', lang: 'gulf', word: 'أبشر', region: '🇸🇦 خليجية', example: '«تقدر تمرلي؟ — أبشر من عيوني!»', answer: 'بكل سرور / تم طلبك', options: ['بكل سرور / تم طلبك', 'لا أستطيع', 'بعدين', 'غريب'], hint: 'من أجمل ردود الموافقة والكرم.' },
    { id: 'gf_14', lang: 'gulf', word: 'سمّ', region: '🇸🇦 خليجية', example: '«سمّ، شنو كنت تبي؟»', answer: 'تفضل / لبيك (للاحترام)', options: ['تفضل / لبيك (للاحترام)', 'ابتعد', 'تأخرت', 'اسكت'], hint: 'كلمة أدب عالية تعني "سمّ بالخير".' },
    { id: 'gf_15', lang: 'gulf', word: 'ما عليه', region: '🇸🇦 خليجية', example: '«ما عليه، تتعوض إن شاء الله»', answer: 'لا بأس / لا تهتم', options: ['لا بأس / لا تهتم', 'مستحيل', 'خطير جداً', 'موافق تماماً'], hint: 'للتخفيف والتطمين.' },
    { id: 'gf_16', lang: 'gulf', word: 'توّه', region: '🇸🇦 خليجية', example: '«توّه واصل من السفر»', answer: 'للتو / قبل لحظات', options: ['للتو / قبل لحظات', 'منذ سنة', 'بكرة', 'ما وصل'], hint: 'تدل على حدث قريب جداً.' },
    { id: 'gf_17', lang: 'gulf', word: 'الريوق', region: '🇸🇦 خليجية', example: '«جهّزت الريوق بالصالة»', answer: 'وجبة الإفطار', options: ['وجبة الإفطار', 'الغداء', 'العشاء', 'الحلويات'], hint: 'أول وجبة بالصباح.' },
    { id: 'gf_18', lang: 'gulf', word: 'موتر', region: '🇸🇦 خليجية', example: '«ما شاء الله الموتر يلمع»', answer: 'السيارة', options: ['السيارة', 'الهاتف', 'الساعة', 'البيت'], hint: 'وسيلة نقل يومية.' },
    { id: 'gf_19', lang: 'gulf', word: 'غصب', region: '🇸🇦 خليجية', example: '«رجعني البيت غصب عن الزحمة»', answer: 'رغماً عن / بإصرار', options: ['رغماً عن / بإصرار', 'بسهولة', 'صدفة', 'متأخراً'], hint: 'بدون خيار آخر.' },
    { id: 'gf_20', lang: 'gulf', word: 'ذرب', region: '🇸🇦 خليجية', example: '«ما شاء الله ولد ذرب ومؤدب»', answer: 'لبق وأنيق ومهذب', options: ['لبق وأنيق ومهذب', 'صاخب', 'سريع الغضب', 'شارد'], hint: 'مدح للأخلاق والذوق.' },
    { id: 'gf_21', lang: 'gulf', word: 'تخقق / تهبل', region: '🇸🇦 خليجية', example: '«القعدة على البحر تهبل!»', answer: 'رائعة جداً ومذهلة', options: ['رائعة جداً ومذهلة', 'مخيفة', 'باردة', 'مزدحمة'], hint: 'مدح قوي للجمال.' },
    { id: 'gf_22', lang: 'gulf', word: 'فلّة', region: '🇸🇦 خليجية', example: '«طلعة أمس كانت فلّة!»', answer: 'ممتعة ورهيبة', options: ['ممتعة ورهيبة', 'مملة', 'صعبة', 'حزينة'], hint: 'كلمة شبابية للوناسة.' },
    { id: 'gf_23', lang: 'gulf', word: 'مسنّع', region: '🇸🇦 خليجية', example: '«الأخ مسنّع شغله ما شاء الله»', answer: 'مرتب ومنظّم ومتقن', options: ['مرتب ومنظّم ومتقن', 'فوضوي', 'متأخر', 'غائب'], hint: 'من كلمة «سنع» وتعني الإتقان.' },
    { id: 'gf_24', lang: 'gulf', word: 'حوسة', region: '🇸🇦 خليجية', example: '«الغرفة صايرة حوسة!»', answer: 'فوضى وبعثرة', options: ['فوضى وبعثرة', 'نظافة', 'واسعة', 'مظلمة'], hint: 'عكس الترتيب.' },
    { id: 'gf_25', lang: 'gulf', word: 'خاش', region: '🇸🇦 خليجية', example: '«هو خاش الجوال بالدرج»', answer: 'مخبّئ / خافٍ', options: ['مخبّئ / خافٍ', 'مصلّح', 'مشتري', 'رافع'], hint: 'وضع الشيء بعيداً عن الأنظار.' },
    { id: 'gf_26', lang: 'gulf', word: 'يا رجّال', region: '🇸🇦 خليجية', example: '«يا رجّال وسّع صدرك»', answer: 'يا أخي / لتهدئة الموقف', options: ['يا أخي / لتهدئة الموقف', 'نداء رسمي', 'سؤال عن العمر', 'تهديد'], hint: 'تستخدم كثيراً للتخفيف.' },
    { id: 'gf_27', lang: 'gulf', word: 'ديرة', region: '🇸🇦 خليجية', example: '«مشتاق للديرة وأهلها»', answer: 'الوطن / البلدة', options: ['الوطن / البلدة', 'السوق', 'الصحراء', 'المزرعة'], hint: 'المكان اللي تربيت فيه.' },
    { id: 'gf_28', lang: 'gulf', word: 'الكشتة', region: '🇸🇦 خليجية', example: '«الجمعة عندنا كشتة بالبر»', answer: 'نزهة ورحلة خارجية', options: ['نزهة ورحلة خارجية', 'اختبار', 'اجتماع عمل', 'سوق شعبي'], hint: 'أحلى طلعة مع الشاي والحطب.' },

    // 🇪🇬 مصرية (27)
    { id: 'eg_01', lang: 'eg', word: 'زهقان', region: '🇪🇬 مصرية', example: '«أنا زهقان من القعدة بالبيت»', answer: 'شاعر بالملل', options: ['شاعر بالملل', 'سعيد جداً', 'جائع', 'نعسان'], hint: 'حالة تصير لما ماكو شي تسويه.' },
    { id: 'eg_02', lang: 'eg', word: 'قشطة', region: '🇪🇬 مصرية', example: '«نتقابل الساعة 8؟ — قشطة!»', answer: 'تمام / موافق', options: ['تمام / موافق', 'لأ أبداً', 'آسف', 'مستعجل'], hint: 'رد إيجابي وودود للموافقة.' },
    { id: 'eg_03', lang: 'eg', word: 'فكّك', region: '🇪🇬 مصرية', example: '«فكّك من الكلام ده»', answer: 'اترك عنك / انسَ الموضوع', options: ['اترك عنك / انسَ الموضوع', 'اشرح أكثر', 'اكتبها', 'فكّ الباب'], hint: 'تقال لإنهاء نقاش ممل.' },
    { id: 'eg_04', lang: 'eg', word: 'بصّ', region: '🇪🇬 مصرية', example: '«بصّ على الحاجة دي»', answer: 'انظر / طالع', options: ['انظر / طالع', 'اسمع', 'امشِ', 'ارجع'], hint: 'فعل يتعلق بالعين.' },
    { id: 'eg_05', lang: 'eg', word: 'دوشة', region: '🇪🇬 مصرية', example: '«كفاية دوشة عايز أنام»', answer: 'ضجيج وإزعاج', options: ['ضجيج وإزعاج', 'ظلام', 'برد', 'تعب'], hint: 'أصوات كثيرة بنفس الوقت.' },
    { id: 'eg_06', lang: 'eg', word: 'أوي', region: '🇪🇬 مصرية', example: '«الأكل طعمه حلو أوي»', answer: 'جداً', options: ['جداً', 'قليلاً', 'غريب', 'مالح'], hint: 'كلمة مصرية شهيرة للمبالغة.' },
    { id: 'eg_07', lang: 'eg', word: 'عايز', region: '🇪🇬 مصرية', example: '«أنا عايز كوباية شاي»', answer: 'أريد', options: ['أريد', 'أعرف', 'أبيع', 'أكتب'], hint: 'تقابل «أريد» و«بدي» و«أبي».' },
    { id: 'eg_08', lang: 'eg', word: 'جدع', region: '🇪🇬 مصرية', example: '«إنت راجل جدع أوي»', answer: 'شهم وكفو', options: ['شهم وكفو', 'عنيد', 'بطيء', 'قليل الكلام'], hint: 'من أجمل كلمات المدح بمصر.' },
    { id: 'eg_09', lang: 'eg', word: 'الحتة', region: '🇪🇬 مصرية', example: '«ساكن في الحتة اللي جنبنا»', answer: 'المنطقة / المكان', options: ['المنطقة / المكان', 'المدرسة', 'السطح', 'المكتب'], hint: 'أو قد تأتي بمعنى قطعة.' },
    { id: 'eg_10', lang: 'eg', word: 'رايق', region: '🇪🇬 مصرية', example: '«صباحك رايق إن شاء الله»', answer: 'هادئ ومزاجه صافي', options: ['هادئ ومزاجه صافي', 'غاضب', 'متسرع', 'حزين'], hint: 'عكس المتوتر.' },
    { id: 'eg_11', lang: 'eg', word: 'اتأخر / فاتك', region: '🇪🇬 مصرية', example: '«فاتك نص عمرك لو مجتش!»', answer: 'ضيّعت على نفسك متعة كبيرة', options: ['ضيّعت على نفسك متعة كبيرة', 'وصلت بكير', 'نجحت', 'ربحت'], hint: 'عبارة حماسية مشهورة.' },
    { id: 'eg_12', lang: 'eg', word: 'يا باشا', region: '🇪🇬 مصرية', example: '«تسلم يا باشا»', answer: 'يا أخي / لقب احترام ولطف', options: ['يا أخي / لقب احترام ولطف', 'نداء للطبيب فقط', 'عتاب', 'سؤال'], hint: 'تسمعها بكل شوارع القاهرة.' },
    { id: 'eg_13', lang: 'eg', word: 'كحك / أكل تمام — (تحفة)', region: '🇪🇬 مصرية', example: '«الفكرة دي تحفة!»', answer: 'رائعة ومميزة جداً', options: ['رائعة ومميزة جداً', 'قديمة بالية', 'صعبة', 'غريبة'], hint: 'مدح عصري للشغلات الحلوة.' },
    { id: 'eg_14', lang: 'eg', word: 'خالص', region: '🇪🇬 مصرية', example: '«الموضوع ده مش صعب خالص»', answer: 'أبداً / تماماً', options: ['أبداً / تماماً', 'شوية', 'أحياناً', 'غالباً'], hint: 'تستخدم لتأكيد النفي أو الكثرة.' },
    { id: 'eg_15', lang: 'eg', word: 'معلهش', region: '🇪🇬 مصرية', example: '«معلهش، خيرها في غيرها»', answer: 'لا بأس / عذراً / لا تحزن', options: ['لا بأس / عذراً / لا تحزن', 'مستحيل', 'تأخرت', 'اهرب'], hint: 'أكثر كلمة تواسي المصريين!' },
    { id: 'eg_16', lang: 'eg', word: 'تعبان', region: '🇪🇬 مصرية', example: '«رجعت من الشغل تعبان»', answer: 'مرهق ومُتعب', options: ['مرهق ومُتعب', 'نشيط', 'سعيد', 'جوعان'], hint: 'يحتاج راحة ونوم.' },
    { id: 'eg_17', lang: 'eg', word: 'فكّة', region: '🇪🇬 مصرية', example: '«معاك فكّة المية دي؟»', answer: 'عملات صغيرة / صرف', options: ['عملات صغيرة / صرف', 'مفتاح', 'فاتورة', 'بطاقة'], hint: 'تطلبها من السائق أو البقال.' },
    { id: 'eg_18', lang: 'eg', word: 'عربية', region: '🇪🇬 مصرية', example: '«العربية واقفة تحت البيت»', answer: 'السيارة', options: ['السيارة', 'الدراجة', 'الطائرة', 'السفينة'], hint: 'نفس معنى «موتر» بالخليج.' },
    { id: 'eg_19', lang: 'eg', word: 'اوطة', region: '🇪🇬 مصرية', example: '«جيب كيلو اوطة وخيار»', answer: 'الطماطم', options: ['الطماطم', 'البطاطس', 'التفاح', 'الخس'], hint: 'خضار أحمر للسلطة والطبخ.' },
    { id: 'eg_20', lang: 'eg', word: 'إزيك', region: '🇪🇬 مصرية', example: '«إزيك يا صاحبي عامل إيه؟»', answer: 'كيف حالك؟', options: ['كيف حالك؟', 'وين رايح؟', 'شسمك؟', 'كم سعرها؟'], hint: 'أشهر تحية في مصر.' },
    { id: 'eg_21', lang: 'eg', word: 'دماغك', region: '🇪🇬 مصرية', example: '«كبر دماغك وريح نفسك»', answer: 'تجاهل القلق / لا تكبّر الموضوع', options: ['تجاهل القلق / لا تكبّر الموضوع', 'ادرس أكثر', 'فكّر بقلق', 'نام بكير'], hint: 'نصيحة ذهبية للراحة النفسية.' },
    { id: 'eg_22', lang: 'eg', word: 'هات', region: '🇪🇬 مصرية', example: '«هات المفتاح لو سمحت»', answer: 'أعطني / ناولني', options: ['أعطني / ناولني', 'خبّئ', 'اترك', 'ارمي'], hint: 'طلب بسيط وسريع.' },
    { id: 'eg_23', lang: 'eg', word: 'اشطا / يا عم', region: '🇪🇬 مصرية', example: '«يا عم روّق بالك!»', answer: 'يا صديقي / تعبير للود أو العجب', options: ['يا صديقي / تعبير للود أو العجب', 'يا أبي', 'يا جاري', 'يا غريب'], hint: 'تسمعها بكل حوار مصري.' },
    { id: 'eg_24', lang: 'eg', word: 'حوار', region: '🇪🇬 مصرية', example: '«بلاش نكبر الموضوع، ده حوار طويل»', answer: 'قصة طويلة / سالفة معقدة', options: ['قصة طويلة / سالفة معقدة', 'رحلة', 'هدية', 'مباراة'], hint: 'موقف يحتاج شرح كثير.' },
    { id: 'eg_25', lang: 'eg', word: 'مظبوط', region: '🇪🇬 مصرية', example: '«الشغل ده مظبوط عالآخر»', answer: 'متقن وصحيح تماماً', options: ['متقن وصحيح تماماً', 'ناقص', 'مكسور', 'عشوائي'], hint: 'حتى القهوة يطلبوها «مظبوط»!' },
    { id: 'eg_26', lang: 'eg', word: 'بتاعة', region: '🇪🇬 مصرية', example: '«الشنطة دي بتاعة مين؟»', answer: 'تخص / مِلك', options: ['تخص / مِلك', 'خارج', 'داخل', 'بدون'], hint: 'تقابل «مال» بالعراقي.' },
    { id: 'eg_27', lang: 'eg', word: 'يمشي الحال', region: '🇪🇬 مصرية', example: '«النت بطيء شوية بس يمشي الحال»', answer: 'مقبول ومؤدّي للغرض', options: ['مقبول ومؤدّي للغرض', 'كارثي', 'أسرع شي', 'ممنوع'], hint: 'وسط بين الممتاز والسيء.' },

    // 🇱🇧 شامية (27)
    { id: 'lv_01', lang: 'levant', word: 'شو بدك', region: '🇱🇧 شامية', example: '«أهلاً وسهلاً، شو بدك؟»', answer: 'ماذا تريد؟', options: ['ماذا تريد؟', 'أين بيتك؟', 'متى وصلت؟', 'شو اسمك؟'], hint: 'سؤال تسمعه بأي محل بالشام.' },
    { id: 'lv_02', lang: 'levant', word: 'هلّق', region: '🇸🇾 شامية', example: '«بدي أطلع هلّق»', answer: 'الآن', options: ['الآن', 'بعدين', 'بكرة', 'مبارح'], hint: 'عكس «لاحقاً».' },
    { id: 'lv_03', lang: 'levant', word: 'كتير', region: '🇸🇾 شامية', example: '«الفيلم حلو كتير»', answer: 'جداً / كثيراً', options: ['جداً / كثيراً', 'ممل', 'قصير', 'قديم'], hint: 'تشبه «وايد» بالخليج.' },
    { id: 'lv_04', lang: 'levant', word: 'مروّق', region: '🇸🇾 شامية', example: '«اليوم هادي ومروّق عالآخر»', answer: 'هادي ورايق', options: ['هادي ورايق', 'غاضب', 'خائف', 'سريع'], hint: 'تصف حالة المزاج الصافي.' },
    { id: 'lv_05', lang: 'levant', word: 'منيح', region: '🇱🇧 شامية', example: '«الحمد لله كلو منيح»', answer: 'جيد / بخير', options: ['جيد / بخير', 'صعب', 'كبير', 'ناقص'], hint: 'مرادفة لـ «خوش» و«زين».' },
    { id: 'lv_06', lang: 'levant', word: 'دغري', region: '🇸🇾 شامية', example: '«روح دغري وبعدها لف يمين»', answer: 'مباشرة للأمام', options: ['مباشرة للأمام', 'ارجع للخلف', 'وقف هنا', 'يميناً'], hint: 'أشهر كلمة بوصف الطرق!' },
    { id: 'lv_07', lang: 'levant', word: 'زلمة', region: '🇯🇴 شامية', example: '«والله إنه زلمة جدع»', answer: 'رجل شهم', options: ['رجل شهم', 'طفل صغير', 'غريب', 'مسافر'], hint: 'وصف احترام وشهامة.' },
    { id: 'lv_08', lang: 'levant', word: 'طوشة', region: '🇯🇴 شامية', example: '«صارت طوشة كبيرة بالشارع»', answer: 'شجار / خناقة', options: ['شجار / خناقة', 'حفلة', 'مباراة', 'زحمة سيارات'], hint: 'مشكلة وصوت عالي بين ناس.' },
    { id: 'lv_09', lang: 'levant', word: 'يسلمو', region: '🇱🇧 شامية', example: '«يسلمو إيديك عالقهوة»', answer: 'شكراً لك (سلمت يداك)', options: ['شكراً لك (سلمت يداك)', 'انتبه', 'لا بأس', 'مع السلامة'], hint: 'أكثر عبارة لطيفة للشكر بالشام.' },
    { id: 'lv_10', lang: 'levant', word: 'ترويقة', region: '🇱🇧 شامية', example: '«أحلى ترويقة زيت وزعتر»', answer: 'وجبة الإفطار', options: ['وجبة الإفطار', 'العشاء', 'القهوة', 'التحلية'], hint: 'تقابل «الريوق».' },
    { id: 'lv_11', lang: 'levant', word: 'عجقة', region: '🇱🇧 شامية', example: '«الطريق اليوم عجقة مش طبيعية»', answer: 'ازدحام شديد', options: ['ازدحام شديد', 'فاضي', 'بارد', 'ظلام'], hint: 'كثرة السيارات أو الناس.' },
    { id: 'lv_12', lang: 'levant', word: 'أديش', region: '🇱🇧 شامية', example: '«أديش حق هيدا القميص؟»', answer: 'كم / ما السعر؟', options: ['كم / ما السعر؟', 'وين؟', 'متى؟', 'مين؟'], hint: 'تستعمل للسؤال عن السعر أو العدد.' },
    { id: 'lv_13', lang: 'levant', word: 'هيك', region: '🇸🇾 شامية', example: '«ليش عم تحكي هيك؟»', answer: 'هكذا / بهذه الطريقة', options: ['هكذا / بهذه الطريقة', 'هناك', 'غداً', 'بسرعة'], hint: 'تشير إلى أسلوب أو شكل.' },
    { id: 'lv_14', lang: 'levant', word: 'تقبرني / يا عيني', region: '🇱🇧 شامية', example: '«يا عيني عليك شو شاطر!»', answer: 'أحسنت / عبارة إعجاب ومحبة', options: ['أحسنت / عبارة إعجاب ومحبة', 'عتاب', 'استياء', 'تهديد'], hint: 'تقال تشجيعاً وفرحاً.' },
    { id: 'lv_15', lang: 'levant', word: 'مبارح', region: '🇸🇾 شامية', example: '«شفتو مبارح بالمطعم»', answer: 'البارحة / أمس', options: ['البارحة / أمس', 'غداً', 'اليوم', 'بعد ساعة'], hint: 'اليوم الذي مضى.' },
    { id: 'lv_16', lang: 'levant', word: 'شويّة', region: '🇸🇾 شامية', example: '«استنى شويّة وجاييك»', answer: 'قليلاً', options: ['قليلاً', 'كثيراً', 'دائماً', 'أبداً'], hint: 'عكس «كتير».' },
    { id: 'lv_17', lang: 'levant', word: 'كرمال', region: '🇱🇧 شامية', example: '«عملت هالشي كرمال عيونك»', answer: 'من أجل / لأجل', options: ['من أجل / لأجل', 'ضد', 'بجانب', 'قبل'], hint: 'تدل على السبب أو التقدير.' },
    { id: 'lv_18', lang: 'levant', word: 'فوت', region: '🇸🇾 شامية', example: '«فوت لجوا الجو برد»', answer: 'ادخل', options: ['ادخل', 'اخرج', 'اركض', 'اجلس'], hint: 'عكس «اطلع».' },
    { id: 'lv_19', lang: 'levant', word: 'زبطت', region: '🇯🇴 شامية', example: '«الحمد لله زبطت معنا الخطة!»', answer: 'نجحت وتماسكت', options: ['نجحت وتماسكت', 'فشلت', 'ضاعت', 'تأجلت'], hint: 'تقال لما الأمر يمشي تمام.' },
    { id: 'lv_20', lang: 'levant', word: 'شو الأخبار', region: '🇱🇧 شامية', example: '«مرحبا، شو الأخبار؟»', answer: 'ما الجديد عندك؟', options: ['ما الجديد عندك؟', 'وين المفتاح؟', 'كم الساعة؟', 'شو أكلت؟'], hint: 'تحية ودية تقابل «شاكو ماكو».' },
    { id: 'lv_21', lang: 'levant', word: 'بهدلة', region: '🇸🇾 شامية', example: '«أكلنا بهدلة من المدير!»', answer: 'توبيخ / موقف محرج', options: ['توبيخ / موقف محرج', 'مكافأة', 'إجازة', 'هدية'], hint: 'ما تتمناها بالدوام أبداً!' },
    { id: 'lv_22', lang: 'levant', word: 'غليظ', region: '🇱🇧 شامية', example: '«مزحه غليظ اليوم»', answer: 'ثقيل الدم / مزعج', options: ['ثقيل الدم / مزعج', 'مضحك', 'لطيف', 'هادئ'], hint: 'عكس اللطيف والخفيف.' },
    { id: 'lv_23', lang: 'levant', word: 'أقوى شي / بجنّن', region: '🇱🇧 شامية', example: '«الأكل هون بجنّن!»', answer: 'رائع ولذيذ جداً', options: ['رائع ولذيذ جداً', 'سيء', 'بارد', 'غالي'], hint: 'مدح حماسي.' },
    { id: 'lv_24', lang: 'levant', word: 'ناطر', region: '🇱🇧 شامية', example: '«صارلي نص ساعة ناطرك»', answer: 'منتظر', options: ['منتظر', 'هارب', 'مسافر', 'نائم'], hint: 'من الانتظار.' },
    { id: 'lv_25', lang: 'levant', word: 'مطرح', region: '🇸🇾 شامية', example: '«هيدا أحلى مطرح بالمدينة»', answer: 'مكان', options: ['مكان', 'وقت', 'صديق', 'طعام'], hint: 'مرادفة لـ «الحتة» بمصر.' },
    { id: 'lv_26', lang: 'levant', word: 'لازمنا', region: '🇯🇴 شامية', example: '«لازمنا شوية راحة بعد التعب»', answer: 'نحتاج', options: ['نحتاج', 'نرفض', 'ننسى', 'نخاف'], hint: 'من اللزوم والحاجة.' },
    { id: 'lv_27', lang: 'levant', word: 'سحبة / كزدرة', region: '🇸🇾 شامية', example: '«شو رأيك نطلع كزدرة بالمسا؟»', answer: 'تمشية ونزهة خفيفة', options: ['تمشية ونزهة خفيفة', 'اجتماع جدي', 'تنظيف بيت', 'دراسة'], hint: 'طلعة رايقة مع الأصدقاء.' }
  ];

  // Clean up any phrasing with extra parentheticals so cards stay ultra sharp
  BANK.forEach(item => {
    if (item.id === 'iq_25') { item.word = 'چرباية'; item.example = '«مدّ اللحاف عالچرباية ونام مرتاح»'; item.hint = 'تنام عليها بالليل.'; }
    if (item.id === 'iq_28') { item.word = 'خويي'; }
    if (item.id === 'gf_06') { item.word = 'مستانس'; }
    if (item.id === 'gf_11') { item.word = 'خوّي'; item.example = '«ونعم منك يا خوّي بالطريق»'; item.hint = 'اللي يرافقك ويسندك.'; }
    if (item.id === 'gf_12') { item.word = 'سنافي'; item.example = '«ما يقصر، والله إنه سنافي!»'; }
    if (item.id === 'gf_21') { item.word = 'تهبل'; }
    if (item.id === 'eg_13') { item.word = 'تحفة'; }
    if (item.id === 'eg_23') { item.word = 'يا عم'; }
    if (item.id === 'lv_14') { item.word = 'يا عيني عليك'; }
    if (item.id === 'lv_27') { item.word = 'كزدرة'; }
  });

  function hashDate(str) {
    let h = 2166136261;
    for (let i = 0; i < str.length; i++) {
      h ^= str.charCodeAt(i);
      h = Math.imul(h, 16777619);
    }
    return h >>> 0;
  }

  function seededRandom(seed) {
    let s = seed;
    return () => {
      s = (s * 1664525 + 1013904223) >>> 0;
      return s / 4294967296;
    };
  }

  function shuffle(arr, rng = Math.random) {
    const a = [...arr];
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(rng() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  }

  function getSeen() {
    const s = window.SakalmaStore ? window.SakalmaStore.load() : {};
    return Array.isArray(s.dialectSeenWords) ? s.dialectSeenWords : [];
  }

  function markSeen(ids) {
    if (!window.SakalmaStore) return;
    window.SakalmaStore.update(s => {
      const set = new Set(Array.isArray(s.dialectSeenWords) ? s.dialectSeenWords : []);
      ids.forEach(id => set.add(id));
      s.dialectSeenWords = [...set];
    });
  }

  function resetSeen() {
    if (!window.SakalmaStore) return;
    window.SakalmaStore.update(s => { s.dialectSeenWords = []; });
    if (window.SakalmaShare) window.SakalmaShare.showToast('✅ تمت إعادة ضبط سجل الكلمات');
    startRound();
  }

  function poolForFilter(filterId) {
    return filterId === 'all' ? BANK : BANK.filter(q => q.lang === filterId);
  }

  function pickQuestions(isDaily) {
    if (isDaily) {
      const rng = seededRandom(hashDate(window.SakalmaStore.todayStr()));
      return shuffle(BANK, rng).slice(0, ROUND_LEN).map(q => ({
        ...q,
        shuffledOptions: shuffle(q.options)
      }));
    }

    const pool = poolForFilter(state.filter);
    const seenSet = new Set(getSeen());
    let unseen = shuffle(pool.filter(q => !seenSet.has(q.id)));

    const picked = [];
    while (picked.length < ROUND_LEN && unseen.length > 0) {
      picked.push(unseen.shift());
    }

    // If user finished every word in this filter, reset ONLY that filter's seen entries cleanly!
    if (picked.length < ROUND_LEN) {
      if (window.SakalmaStore) {
        const poolIds = new Set(pool.map(q => q.id));
        const pickedIds = new Set(picked.map(q => q.id));
        window.SakalmaStore.update(s => {
          s.dialectSeenWords = (s.dialectSeenWords || []).filter(id => !poolIds.has(id) || pickedIds.has(id));
        });
      }
      const refill = shuffle(pool.filter(q => !picked.some(p => p.id === q.id)));
      while (picked.length < ROUND_LEN && refill.length > 0) {
        picked.push(refill.shift());
      }
    }

    markSeen(picked.map(q => q.id));
    return shuffle(picked).map(q => ({
      ...q,
      shuffledOptions: shuffle(q.options)
    }));
  }

  const app = document.getElementById('dialectApp');
  const tabDaily = document.getElementById('tabDaily');
  const tabFree = document.getElementById('tabFree');

  const state = {
    mode: 'daily',
    filter: 'all',
    questions: [],
    idx: 0,
    results: [],
    hintShown: false,
    answered: false,
    done: false
  };

  function setMode(mode) {
    if (window.SakalmaAudio) window.SakalmaAudio.tap();
    state.mode = mode;
    tabDaily.classList.toggle('active', mode === 'daily');
    tabDaily.setAttribute('aria-selected', mode === 'daily');
    tabFree.classList.toggle('active', mode === 'free');
    tabFree.setAttribute('aria-selected', mode === 'free');

    const stored = window.SakalmaStore.load();
    if (mode === 'daily' && stored.dialectDailyDone === window.SakalmaStore.todayStr() && stored.dialectDailyResult) {
      state.results = stored.dialectDailyResult;
      state.done = true;
      renderResult(true);
      return;
    }

    startRound();
  }

  function startRound() {
    state.questions = pickQuestions(state.mode === 'daily');
    state.idx = 0;
    state.results = [];
    state.hintShown = false;
    state.answered = false;
    state.done = false;
    render();
  }

  function choose(selected, btn) {
    if (state.answered) return;
    state.answered = true;
    const q = state.questions[state.idx];
    const isCorrect = selected === q.answer;
    state.results.push(isCorrect);

    app.querySelectorAll('.option-btn').forEach(b => {
      b.disabled = true;
      if (b.dataset.val === q.answer) b.classList.add('correct');
    });
    if (!isCorrect) btn.classList.add('wrong');

    if (window.SakalmaAudio) {
      if (isCorrect) window.SakalmaAudio.coin();
      else window.SakalmaAudio.wrong();
    }

    if (isCorrect && window.SakalmaStore) {
      window.SakalmaStore.update(s => { s.dialectWins += 1; });
    }

    const nextWrap = document.getElementById('nextAction');
    nextWrap.innerHTML = `<button class="btn btn-primary btn-block" id="btnNextQ" type="button">${state.idx + 1 < ROUND_LEN ? 'السؤال التالي ←' : 'شوف النتيجة! 🏆'}</button>`;
    document.getElementById('btnNextQ').addEventListener('click', () => {
      if (state.idx + 1 < ROUND_LEN) {
        state.idx += 1;
        state.answered = false;
        state.hintShown = false;
        render();
      } else {
        finishRound();
      }
    });
  }

  function finishRound() {
    state.done = true;
    const correctCount = state.results.filter(Boolean).length;
    const earned = correctCount * 15 + (state.mode === 'daily' ? 20 : 0);

    if (window.SakalmaAudio) {
      if (correctCount >= 3) window.SakalmaAudio.win();
      else window.SakalmaAudio.tap();
    }

    if (window.SakalmaStore) {
      window.SakalmaStore.addPoints(earned, { incrementPlayed: true });
      if (state.mode === 'daily') {
        window.SakalmaStore.update(s => {
          s.dialectDailyDone = window.SakalmaStore.todayStr();
          s.dialectDailyResult = [...state.results];
        });
      }
    }

    renderResult(false, earned);
  }

  function emojiGrid() {
    return state.results.map(ok => (ok ? '🟩' : '🟥')).join('');
  }

  function shareMessage() {
    const score = state.results.filter(Boolean).length;
    const label = state.mode === 'daily' ? `تحدي اليوم (${window.SakalmaStore.todayStr()})` : 'لعب حر';
    return [
      `لعبت «خمّن اللهجة» في سكلمى — ${label}`,
      `${emojiGrid()}  (${score}/${ROUND_LEN})`,
      `تقدر تجيب أفضل مني؟`
    ].join('\n');
  }

  function filterChipsHtml() {
    if (state.mode !== 'free') return '';
    return `
      <div class="filter-chips" aria-label="اختر اللهجة">
        ${DIALECT_FILTERS.map(f => `
          <button class="chip-btn ${state.filter === f.id ? 'active' : ''}" type="button" data-filter="${f.id}">${f.label}</button>
        `).join('')}
      </div>
    `;
  }

  function metaBarHtml() {
    const pool = state.mode === 'free' ? poolForFilter(state.filter) : BANK;
    const seenSet = new Set(getSeen());
    const count = pool.filter(q => seenSet.has(q.id)).length;
    return `
      <div class="meta-bar">
        <span>📚 شفت <strong>${count} / ${pool.length}</strong> كلمة جديدة</span>
        ${state.mode === 'free' && count > 0 ? `<button class="reset-link" id="btnResetWords" type="button">تصفير</button>` : ''}
      </div>
    `;
  }

  function bindFilters() {
    app.querySelectorAll('[data-filter]').forEach(btn => {
      btn.addEventListener('click', () => {
        if (state.filter === btn.dataset.filter) return;
        state.filter = btn.dataset.filter;
        if (window.SakalmaAudio) window.SakalmaAudio.tap();
        startRound();
      });
    });
    const rb = document.getElementById('btnResetWords');
    if (rb) rb.addEventListener('click', resetSeen);
  }

  function renderResult(alreadyPlayedToday, earned = null) {
    const score = state.results.filter(Boolean).length;
    let emoji = '🏆';
    let title = 'خبير اللهجات العربية!';
    let sub = 'أنت موسوعة تمشي عالأرض — تعرف كل الزوايا!';
    if (score === 5) { emoji = '👑'; title = 'علامة كاملة! 5/5'; sub = 'مستحيل يضيع عليك أي حوار من بغداد للقاهرة لبيروت!'; }
    else if (score === 4) { emoji = '🌟'; title = 'أداء ناري! 4/5'; sub = 'ممتاز جداً! فرق سؤال واحد بس عن العلامة الكاملة.'; }
    else if (score === 3) { emoji = '😊'; title = 'شغل مرتب! 3/5'; sub = 'مستواك حلو… جولة ثانية وكلمات جديدة تماماً!'; }
    else { emoji = '😅'; title = `جبت ${score} من ${ROUND_LEN}`; sub = 'هسه عرفت الكلمات الجديدة! جرّب جولة جديدة.'; }

    app.innerHTML = `
      ${filterChipsHtml()}
      ${metaBarHtml()}
      <div class="result-card">
        <div class="result-emoji">${emoji}</div>
        <h2 class="result-title">${title}</h2>
        <p class="result-subtitle">${alreadyPlayedToday ? 'أكملت تحدي اليوم مسبقاً! تقدر تشارك نتيجتك أو تلعب بالوضع الحر بدون تكرار.' : sub}</p>
        <div style="font-size:2rem;letter-spacing:6px;margin:10px 0 18px" aria-label="شبكة النتائج">${emojiGrid()}</div>
        ${earned !== null ? `<p style="font-weight:800;color:#7c5400;margin:0 0 14px">كسبت +${earned} نقطة سكلمى ⭐</p>` : ''}
        <div class="share-actions">
          <button class="btn btn-whatsapp" id="btnDialectWa" type="button">شارك على واتساب</button>
          <button class="btn btn-secondary" id="btnDialectCopy" type="button">نسخ النتيجة</button>
          <button class="btn btn-primary" id="btnDialectAgain" type="button">${state.mode === 'daily' ? 'العب حر (كلمات جديدة)' : '5 كلمات جديدة'}</button>
        </div>
      </div>
    `;

    bindFilters();
    document.getElementById('btnDialectWa').addEventListener('click', () => window.SakalmaShare.shareWhatsApp(shareMessage()));
    document.getElementById('btnDialectCopy').addEventListener('click', () => window.SakalmaShare.shareText(shareMessage(), 'نتيجتي في خمّن اللهجة'));
    document.getElementById('btnDialectAgain').addEventListener('click', () => {
      if (state.mode === 'daily') setMode('free');
      else startRound();
    });
  }

  function render() {
    const q = state.questions[state.idx];
    const dots = Array.from({ length: ROUND_LEN }, (_, i) => {
      let cls = 'progress-dot';
      if (i < state.results.length) cls += state.results[i] ? ' win' : ' lose';
      else if (i === state.idx) cls += ' current';
      return `<span class="${cls}"></span>`;
    }).join('');

    app.innerHTML = `
      ${filterChipsHtml()}
      ${metaBarHtml()}
      <div class="progress-dots" aria-label="تقدم الجولة">${dots}</div>
      <div class="puzzle-card">
        <span class="puzzle-region">${q.region}</span>
        <h2 class="puzzle-word">${q.word}</h2>
        <p class="puzzle-example">${q.example}</p>
        ${state.hintShown ? `<div class="hint-box">💡 تلميح: ${q.hint}</div>` : `<button class="btn btn-secondary btn-sm" id="btnHint" type="button" style="margin-top:12px">💡 أظهر تلميح</button>`}
      </div>
      <div class="options-grid">
        ${q.shuffledOptions.map(opt => `
          <button class="option-btn" type="button" data-val="${opt.replace(/"/g, '&quot;')}">${opt}</button>
        `).join('')}
      </div>
      <div id="nextAction"></div>
    `;

    bindFilters();
    const hintBtn = document.getElementById('btnHint');
    if (hintBtn) {
      hintBtn.addEventListener('click', () => {
        state.hintShown = true;
        if (window.SakalmaAudio) window.SakalmaAudio.tap();
        render();
      });
    }

    app.querySelectorAll('.option-btn').forEach(btn => {
      btn.addEventListener('click', () => choose(btn.dataset.val, btn));
    });
  }

  tabDaily.addEventListener('click', () => setMode('daily'));
  tabFree.addEventListener('click', () => setMode('free'));

  setMode('daily');
})();
