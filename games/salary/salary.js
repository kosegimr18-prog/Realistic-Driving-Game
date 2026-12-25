/* سكلمى — محاكي الشهر براتب 500 ألف (نسخة موسعة: +50 موقف غير مكرر + ظروف شهرية + عواقب مترابطة) */
(function () {
  const TOTAL_DAYS = 30;
  const TOTAL_STEPS = 12;

  const MONTHS = [
    { id: 'normal', label: 'شهر عادي ورايق', emoji: '🌤️', money: 500000, mood: 75, social: 70, note: 'بداية متوازنة… بس الحذر واجب!' },
    { id: 'summer', label: 'تموز الحار (عز الصيف)', emoji: '🔥', money: 500000, mood: 64, social: 70, note: 'الحر ضارب 50° والمولدة ما ترحم!' },
    { id: 'eid', label: 'موسم الأعياد والمناسبات', emoji: '🎉', money: 520000, mood: 80, social: 84, note: 'المناسبات والهدايا مزدحمة هذا الشهر!' },
    { id: 'late', label: 'الراتب تأخر أسبوع!', emoji: '⏳', money: 430000, mood: 66, social: 72, note: 'دخلت الشهر ناقص سيولة وتدبر أمرك!' },
    { id: 'lucky', label: 'شهر الحظ المفتوح', emoji: '🍀', money: 550000, mood: 78, social: 74, note: 'استلمت حافز صغير بأول الشهر!' },
    { id: 'winter', label: 'موسم الشتاء والبرد', emoji: '🌧️', money: 500000, mood: 76, social: 66, note: 'مصاريف غاز وتدفئة… بس أحلى گعدة!' }
  ];

  // Follow-up events triggered by earlier choices!
  const FOLLOW_UPS = {
    pipe_taped: {
      id: 'fu_pipe',
      badge: 'عاقبة قرارك!',
      isChain: true,
      emoji: '🌊',
      title: 'الجار طلع لك من السقف!',
      text: 'التيب الأسود ما صمد! الماء نزل على سقف الجيران ودق الباب وعينه تطير شرار.',
      choices: [
        { label: 'أجيب سباك وأصلحها + أعتذر للجار', hint: 'خسارة أكبر بس يخلص الموضوع', money: -85000, mood: -6, social: 4, msg: 'خلصت القضية وطلعت من بيت الجار سالم!' },
        { label: 'أدفع نص التصليح وأقسم عليه', hint: 'وسط… والجيران يتذمرون', money: -45000, mood: -10, social: -12, msg: 'قبل على مضض وصار كل ما يشوفك يعقد حاجبه.' },
        { label: 'أقول له "البيت مو ملكي" وأهرب', hint: 'توفير مؤقت بس سمعتك راحت', money: 0, mood: -12, social: -26, msg: 'المنطقة كلها تحچي بسالفتك بالقهوة!' }
      ]
    },
    screen_cracked: {
      id: 'fu_screen',
      badge: 'عاقبة قرارك!',
      isChain: true,
      emoji: '⬛',
      title: 'الخط الأخضر صار شاشة سوداء!',
      text: 'جوالك ودّع الحياة نص محادثة مهمة… ولازم تتصرف الحين.',
      choices: [
        { label: 'أبدل شاشة أصلية وأنتهي', hint: 'مبلغ ثقيل بس راحة', money: -90000, mood: 10, social: 2, msg: 'رجع الجوال حي بس المحفظة ماتت شوي.' },
        { label: 'أشتري جوال مستعمل يمشي الحال', hint: 'خسارة أقل ومواصفات متوسطة', money: -55000, mood: -2, social: 0, msg: 'صار عندك جوال بطاريته تخلص قبل الظهر.' },
        { label: 'أستعير جوال أخوي القديم', hint: 'بلاش بس كل دقيقة يطلبه', money: 0, mood: -18, social: -8, msg: 'رجعت لأيام النوكيا والكاميرا المغبشة.' }
      ]
    },
    tooth_ignored: {
      id: 'fu_tooth',
      badge: 'عاقبة قرارك!',
      isChain: true,
      emoji: '😭',
      title: 'ضرس العقل رجع يصرخ أقوى!',
      text: 'المسكنات وقفت تشتغل ووجهك انتفخ كأنك ماكل دبوراً.',
      choices: [
        { label: 'عيادة طوارئ فوراً!', hint: 'حل نهائي ومؤلم للجيب', money: -80000, mood: 12, social: 0, msg: 'انشال الضرس ورجعت تحلم بسلام.' },
        { label: 'دكتور قريب بأرخص سعر', hint: 'وسط… وألم خفيف', money: -40000, mood: 2, social: 0, msg: 'خلّص الشغل بنص السعر… وتوبة تأجلها!' }
      ]
    },
    mom_skipped: {
      id: 'fu_mom',
      badge: 'عاقبة قرارك!',
      isChain: true,
      emoji: '🫠',
      title: 'العتب العائلي انفجر بالغدا!',
      text: 'الكل قاعد والسؤال نزل مثل الصاروخ: "أشوفك نسيت عيد ميلاد أمك؟"',
      choices: [
        { label: 'أعترف وأطلع فوراً أجيب هدية', hint: 'تصليح الغلطة غالي بس ضروري', money: -75000, mood: 12, social: 20, msg: 'رجعت المياه لمجاريها وأمك ابتسمت أخيراً.' },
        { label: 'أضحك وأقول "الهدية بالطريق" وأجيب كيكة', hint: 'إنقاذ سريع وذكي', money: -28000, mood: 6, social: 10, msg: 'عدّت على خير… بس أخواتك ما نسوها.' }
      ]
    },
    flip_repeat: {
      id: 'fu_flip',
      badge: 'فرصة ثانية!',
      isLucky: true,
      emoji: '📲',
      title: 'الزبون رجع يريد 3 قطع إضافية!',
      text: 'البيعة اللي فاتت عجبته وصاحبك يبيعك نفس البضاعة بسعر جملة.',
      choices: [
        { label: 'أجهّز الطلب فوراً!', hint: 'ربح مضمون وطازج', money: 85000, mood: 16, social: 8, msg: 'صرت تاجر رسمي! دخلتلك 85 ألف صافي!' },
        { label: 'أعطيه رقم المورّد وآخذ عمولة خفيفة', hint: 'بدون تعب', money: 30000, mood: 8, social: 6, msg: 'ربح بارد بدون ما تتحرك من مكانك!' }
      ]
    },
    lent_money: {
      id: 'fu_lent',
      badge: 'عاقبة قرارك!',
      isChain: true,
      emoji: '👀',
      title: 'صاحبك اللي تداين منك نزل ستوري يسافر!',
      text: 'قبل أسبوع قالك "والله مضغوط"، وهسه منزل صورة فطور بفندق!',
      choices: [
        { label: 'أراسله بأدب: "تذكّر الـ 50 ألف؟"', hint: 'احتمال ترجع فلوسك', dynamic: true, kind: 'collect' },
        { label: 'أسكت وأحسبها صدقة ودرس', hint: 'مزاج يوجع بس بلا مشاكل', money: 0, mood: -14, social: 2, msg: 'تعلمت قاعدة: السلف تلف.' }
      ]
    },
    no_generator: {
      id: 'fu_gen',
      badge: 'عاقبة قرارك!',
      isChain: true,
      emoji: '🥵',
      title: 'الحر وصل 49° والبطارية 4%!',
      text: 'ثلاث ساعات بلا كهرباء، وحتى المروحة اليدوية تعبت.',
      choices: [
        { label: 'أشترك نص شهر بالمولدة وأخلص', hint: 'إنقاذ سريع', money: -55000, mood: 16, social: 0, msg: 'الهواء البارد حسّسك بالجنة!' },
        { label: 'أقعد بكافيه مكيف بـ 10 آلاف', hint: 'توفير وحركة حلوة', money: -10000, mood: 10, social: 6, msg: 'استمتعت بكوب عصير وواي فاي طيارة!' }
      ]
    }
  };

  // 52 rich, distinct, varied Iraqi/Arab scenarios
  const EVENTS = [
    // فواتير ومصاريف بيت
    { id: 'ev_01', badge: 'فواتير', emoji: '⚡', title: 'أبو المولدة دقّ الباب!', text: 'سعر الأمبير ارتفع هالشهر: "تريدون تبريد لو بس إضاءة؟"', choices: [
      { label: 'أدفع اشتراك كامل وراسي بارد', hint: 'راحة بال تامة', money: -95000, mood: 14, social: 2, msg: 'الغرفة ثلاجة… والمحفظة رجعت ترجف.' },
      { label: 'أقلل الأمبيرات وأتحمل', hint: 'توفير نص المبلغ', money: -45000, mood: -10, social: 0, msg: 'صفيت على مروحة وشمعة معنوية.' },
      { label: 'أعتمد على الوطنية وأبوس الحظ', hint: 'بلاش… بس انتبه للجو!', money: 0, mood: -22, social: -4, chain: 'no_generator', msg: 'الوطنية زعلت علينا نص الليل!' }
    ]},
    { id: 'ev_02', badge: 'فواتير', emoji: '📶', title: 'خلص الإنترنت بنص مباراة!', text: 'الراوتر صار يرمش أحمر، والدقيقة 88!', choices: [
      { label: 'أجدد باقة فايبر طيارة', hint: 'سرعة خيالية ومزاج عالي', money: -35000, mood: 12, social: 4, msg: 'شفت الهدف قبل ما الجيران تصرخ!' },
      { label: 'باقة جوال صغيرة تمشّي الحال', hint: 'رخيصة بس تقطيع', money: -12000, mood: -6, social: 0, msg: 'سمعت صراخ الهدف من الشارع قبل البث.' },
      { label: 'أنزل أشوف المباراة بالقهوة', hint: 'جو حماسي وسعر وسط', money: -6000, mood: 14, social: 14, msg: 'أحلى صياح وحماس بأرخص تكلفة!' }
    ]},
    { id: 'ev_03', badge: 'البيت', emoji: '💧', title: 'بوري الماي انثقب بالحمام!', text: 'المكان تحوّل إلى نافورة وأنت تراقب مصدوماً.', choices: [
      { label: 'أجيب سباك محترف فوراً', hint: 'تصليح مضمون', money: -45000, mood: 6, social: 0, msg: 'النافورة توقفت ورجع الهدوء.' },
      { label: 'ألفّه بتيب أسود وأمشيها', hint: 'خطر يرجع بعدين!', money: -3000, mood: -10, social: 0, chain: 'pipe_taped', msg: 'وقف التنقيط… حالياً على الأقل!' },
      { label: 'أجرب أصلّحه بنفسي مع يوتيوب', hint: 'يا تصيب يا تخيب', dynamic: true, kind: 'diy' }
    ]},
    { id: 'ev_04', badge: 'فواتير', emoji: '🔥', title: 'قنينة الغاز خلصت بنص الطبخ!', text: 'الدجاج على النار… وگلبك صار دجاجة!', choices: [
      { label: 'أطلب توصيل قنينة فوراً', hint: 'أغلى شوي بس بسرعة', money: -14000, mood: 6, social: 0, msg: 'وصلت قبل ما يبرد الغدا!' },
      { label: 'أشيلها بنفسي للوكيل وأوفر', hint: 'رياضة مجانية', money: -8000, mood: -8, social: 0, msg: 'تمرين بايسبس وترايسبس ببلاش.' },
      { label: 'أكمل العشاء ساندويش جبن وخبز', hint: 'أوفر حل!', money: -2000, mood: -2, social: 0, msg: 'القناعة كنز لا يفنى!' }
    ]},
    { id: 'ev_05', badge: 'البيت', emoji: '❄️', title: 'السبلت قام يطلع هواء حار!', text: 'يعمل صوت طيارة… بس يهبّ عليك سموم.', choices: [
      { label: 'أجيب فني ينظف ويحط غاز', hint: 'يبرد فوراً', money: -55000, mood: 16, social: 0, msg: 'رجع يثلج الكون!' },
      { label: 'أنظف الفلتر بنفسي بالسطح', hint: 'احتمال يشتغل ومجاني', dynamic: true, kind: 'ac_clean' },
      { label: 'أحط طاسة ثلج كدام المروحة', hint: 'اختراع عبقري', money: -2000, mood: -8, social: 0, msg: 'برّد عشر دقايق وبعدين ذابت.' }
    ]},
    { id: 'ev_06', badge: 'فواتير', emoji: '🏠', title: 'صاحب الملك يطلب زيادة رمزية', text: 'رسالة طويلة بدايتها "أنت مثل ابني" ونهايتها زيادة 40 ألف.', choices: [
      { label: 'أقبل وأشتري راحة بالي', hint: 'علاقة زينة مع صاحب البيت', money: -40000, mood: -8, social: 8, msg: 'كسبت رضاه وخسرت 40 ألف.' },
      { label: 'أفاوضه بذكاء وأثبت السعر القديم', hint: 'ممكن تنجح وممكن يزعل', dynamic: true, kind: 'rent_neg' },
      { label: 'أدفع نص الزيادة هذا الشهر فقط', hint: 'حل وسط', money: -20000, mood: -2, social: 2, msg: 'اتفقتم على حل يرضي الطرفين.' }
    ]},
    { id: 'ev_07', badge: 'البيت', emoji: '🧼', title: 'خلصت مواد التنظيف والشامبو كلها!', text: 'كل القناني بالبيت صارت مليانة ماي من كثر التمديد.', choices: [
      { label: 'مسواگ مرتب يكفي شهر', hint: 'نظافة وراحة', money: -38000, mood: 10, social: 4, msg: 'البيت صار يلمع وريحته تفتح النفس.' },
      { label: 'أشتري الأرخص والأساسيات بس', hint: 'توفير معقول', money: -16000, mood: 2, social: 0, msg: 'تمشي الحال لنهاية الشهر.' }
    ]},
    { id: 'ev_08', badge: 'البيت', emoji: '💡', title: 'المحولة طگت والغرفة ضلام!', text: 'ثلاث مصابيح ودّعوا الملاعب بنفس الأسبوع.', choices: [
      { label: 'أجيب إضاءة LED أصلية تدوم', hint: 'استثمار يرتاحلك بالك', money: -22000, mood: 8, social: 0, msg: 'البيت صار كأنه استوديو تصوير!' },
      { label: 'أبدل وحدة بس وأمشي بباقي الغرف', hint: 'أوفر خيار', money: -5000, mood: -8, social: 0, msg: 'تعيش على جو رومانسي خافت.' }
    ]},

    // أكل ومطاعم
    { id: 'ev_09', badge: 'أكل', emoji: '🍢', title: 'الشباب يعزمونك على كباب!', text: 'كروب الأصدقاء مولّع: "الليلة سهرة مشاوي والغياب ممنوع!"', choices: [
      { label: 'أدفع الحساب كله عن الجماعة', hint: 'تصير شيخ الكروب', money: -80000, mood: 16, social: 24, msg: 'كلهم شكروا بيك… ومحفظتك تبكي!' },
      { label: 'أروح وأدفع حصتي بس', hint: 'توازن ذكي', money: -22000, mood: 12, social: 14, msg: 'أكلت وضحكت بأقل الخسائر.' },
      { label: 'أعتذر بحجة "معدتي توجعني"', hint: 'توفير بس يزعلون', money: 0, mood: -8, social: -16, msg: 'نزلوا عليك 14 ستيكر بالكروب.' }
    ]},
    { id: 'ev_10', badge: 'نص الليل', emoji: '🍔', title: 'جوع الساعة 2 بالليل!', text: 'فتحت تطبيق التوصيل بالخطأ… وطلعتلك شاورما تلمع.', choices: [
      { label: 'وجبة دبل مع بيبسي بارد', hint: 'سعادة لحظية غالية', money: -18000, mood: 16, social: 0, msg: 'أكلت وابتسمت وبعدين تذكرت السعر.' },
      { label: 'بيض وطماطة + إستكان چاي', hint: 'أكل الملوك الاقتصادي', money: -2000, mood: 10, social: 0, msg: 'طعم أسطوري وكلفة تافهة!' },
      { label: 'أشرب ماي وأنام غصباً عني', hint: 'توفير حديدي', money: 0, mood: -12, social: 0, msg: 'حلمت بصاج يطير طول الليل.' }
    ]},
    { id: 'ev_11', badge: 'أكل', emoji: '🐟', title: 'جمعة العائلة على مسگوف!', text: 'الأهل يريدون سمكة كبرها كبر الطاولة يوم الجمعة.', choices: [
      { label: 'أجيبها كاملة عالعائلة', hint: 'بركة ومحبة بس ثقيلة', money: -65000, mood: 16, social: 22, msg: 'البيت كله دعا لك بالخير!' },
      { label: 'نتقاسم الكلفة أنا وأخوي', hint: 'حل عادل ورهيب', money: -25000, mood: 12, social: 14, msg: 'اللمة حلوة والفلوس بخير.' },
      { label: 'أقترح دولمة بالبيت أوفر وأطيب', hint: 'عبقرية عائلية', money: -12000, mood: 10, social: 10, msg: 'الدولمة ضربت السمك بالتصويت!' }
    ]},
    { id: 'ev_12', badge: 'أكل', emoji: '☕', title: 'صديقك فاتح كافيه جديد!', text: 'قالك: "تعال ادعمني اليوم والأسعار عادية". وصلت وطلع اللاتيه بـ 9 آلاف.', choices: [
      { label: 'أشتري لي وللشباب لدعمه', hint: 'موقف رجولة مكلف', money: -36000, mood: 8, social: 20, msg: 'صديقك ما ينسى وقفتك أبداً!' },
      { label: 'أطلب قهوة وحدة وأقعد ساعة', hint: 'دعم لطيف وذكي', money: -9000, mood: 8, social: 10, msg: 'صورتله ستوري ودعمت مشروعه!' },
      { label: 'أشرب ماي وأقول أسوي دايت', hint: 'محرج بس رخيص', money: 0, mood: -6, social: -12, msg: 'الباريستا ظل يطالع فيك مستغرب.' }
    ]},
    { id: 'ev_13', badge: 'أكل', emoji: '🛒', title: 'نزلت للسوبر ماركت وأنت جوعان!', text: 'أخطر خطأ بالبشرية: عيونك أكبر من عربانتك.', choices: [
      { label: 'أشتري كل شي يشتهيه قلبي', hint: 'الثلاجة مليانة بس الفلوس راحت', money: -58000, mood: 16, social: 0, msg: 'اشتريت 4 أنواع شبس ونسيت الخبز!' },
      { label: 'ألتزم بورقة الطلبات حرفياً', hint: 'انضباط خارق!', money: -24000, mood: 6, social: 0, msg: 'عبرت الألغام بسلام تام!' }
    ]},
    { id: 'ev_14', badge: 'أكل', emoji: '🍰', title: 'حلا الكنافة بالشارع ريحتها دوّختك', text: 'المحل توه طلع الصينية والجبن يمط متر!', choices: [
      { label: 'آخذ كيلو للبيت وأفرحهم', hint: 'كرم حلو', money: -24000, mood: 14, social: 14, msg: 'استقبال أبطال أول ما فتحت الباب!' },
      { label: 'قطعة وحدة عالسريع وأمشي', hint: 'مزاج حلو بسعر بسيط', money: -4000, mood: 10, social: 0, msg: 'كانت أطيب لقمة هالأسبوع!' }
    ]},

    // علاقات وعائلة
    { id: 'ev_15', badge: 'عائلة', emoji: '💐', title: 'عيد ميلاد الوالدة!', text: 'تذكرت الصبح إن اليوم عيد ميلاد أمك وما مجهّز شي.', choices: [
      { label: 'هدية فخمة وكيكة من محل مرتب', hint: 'دعاءها يسوى الدنيا', money: -65000, mood: 22, social: 20, msg: 'دمعة الفرح بعينها نستك التعب كله.' },
      { label: 'باقة ورد وحلويات بسيطة', hint: 'ذوق ولطافة', money: -20000, mood: 16, social: 16, msg: 'فرحت جداً وظلت تبتسم طول اليوم!' },
      { label: 'أكتفي برسالة واتساب لطيفة', hint: 'ممكن يرجعلك العتب!', money: 0, mood: -14, social: -18, chain: 'mom_skipped', msg: 'البيت سكت… سكون ما يطمّن.' }
    ]},
    { id: 'ev_16', badge: 'مناسبة', emoji: '💍', title: 'عرس ابن عمك المفاجئ!', text: 'وصلك كارت الدعوة: "حضوركم ضروري وما نقبل أي عذر!".', choices: [
      { label: 'أروح وأعطي نوط يبيض الوجه', hint: 'هيبة عالية', money: -70000, mood: 8, social: 22, msg: 'الكل مدح كرمك… والجيب ينازع.' },
      { label: 'هدية مشتركة ويا الإخوان', hint: 'أذكى قرار!', money: -22000, mood: 10, social: 12, msg: 'شاركت بالفرح ووفرت مبلغ ممتاز.' },
      { label: 'أعتذر بحجة شفت مسائي', hint: 'تحقيق عائلي قادم', money: 0, mood: -8, social: -20, msg: 'خالـك اتصل مرتين يتأكد!' }
    ]},
    { id: 'ev_17', badge: 'علاقات', emoji: '🤝', title: 'صديقك يطلبك سلفة 50 ألف!', text: '"والله بس الأسبوع الجاي وأرجّعلك إياها باليد!"', choices: [
      { label: 'أسلفه وأتوكل على الله', hint: 'طيب قلب… بس هل يرجعها؟', money: -50000, mood: 4, social: 20, chain: 'lent_money', msg: 'استلم الفلوس ودعا لك من قلبه.' },
      { label: 'أعطيه 20 ألف هدية بدون دين', hint: 'أريح نفسياً ومالياً', money: -20000, mood: 8, social: 14, msg: 'قدر موقفك وخففت عن نفسك هم الملاحقة.' },
      { label: 'أعتذر وأقول له أنا مضغوط مثلك', hint: 'صراحة تحميك', money: 0, mood: -4, social: -12, msg: 'قالك "عادي حبيبي" بصوت حزين شوية.' }
    ]},
    { id: 'ev_18', badge: 'زيارة', emoji: '🍵', title: 'ضيف عزيز مر بمنطقتك فجأة!', text: 'اتصل وقالك: "أشرب چاي عندك 10 دقايق وأمشي".', choices: [
      { label: 'أعزمه على مطعم فاخر', hint: 'ضيافة كبيرة', money: -45000, mood: 10, social: 18, msg: 'انبسط جداً وحكى للكل عن كرمك.' },
      { label: 'چاي ومكسرات وضيافة بيت أصيلة', hint: 'أحلى قعدة وأوفر', money: -7000, mood: 14, social: 16, msg: 'طلعت القعدة أحلى من المطاعم!' },
      { label: 'أعتذر وألتقيه دقيقتين بالباب', hint: 'باردة شوية', money: 0, mood: -6, social: -16, msg: 'راح وهو يقول "يمكن مشغول".' }
    ]},
    { id: 'ev_19', badge: 'عائلة', emoji: '🎓', title: 'أخوك الصغير نجح بالامتحانات!', text: 'جايب معدل حلو وعيونه تلمع ينتظر البشارة.', choices: [
      { label: 'أشتريله الهدية اللي يحلم بيها', hint: 'تظل بذاكرته طول عمره', money: -55000, mood: 20, social: 20, msg: 'صار يحس إن عنده أكبر سند بالدنيا!' },
      { label: 'أطلّعه عشاء وبوظة', hint: 'فرحة كبيرة بسعر معقول', money: -18000, mood: 16, social: 14, msg: 'رجع يضحك وينط بالشارع!' }
    ]},
    { id: 'ev_20', badge: 'علاقات', emoji: '🎁', title: 'صديقك بالدوام طلعله مولود جديد', text: 'الكل مجمعين مبلغ للهدية الجماعية.', choices: [
      { label: 'أشارك بالمبلغ الكامل', hint: 'موقف حلو وسط الزملاء', money: -20000, mood: 8, social: 14, msg: 'اسمك انكتب بأول الكارت!' },
      { label: 'أبارك له وأجيب شوكولاتة صغيرة', hint: 'لفتة لطيفة أوفر', money: -8000, mood: 6, social: 8, msg: 'فرح بالمباركة جداً.' },
      { label: 'أكتفي بكلمة "مبروك" بالقروب', hint: 'ممكن ينتبهون', money: 0, mood: -4, social: -10, msg: 'صار شوية صمت محرج بالمكتب.' }
    ]},

    // تقنية وموبايل
    { id: 'ev_21', badge: 'تقنية', emoji: '📱', title: 'شاشتك طاحت على الكاشي!', text: 'صوت الكسرة وصل الجيران… وظهر خط أخضر ليزري.', choices: [
      { label: 'أبدل شاشة أصلية فوراً', hint: 'ترجع جديدة تماماً', money: -75000, mood: 10, social: 0, msg: 'رجعت تلمع… والمحفظة انصدمت.' },
      { label: 'أصلحها عند محل شعبي وسط', hint: 'أرخص وشغالة', money: -30000, mood: -2, social: 0, msg: 'مشت الحال بس الإضاءة أخف شوية.' },
      { label: 'أركّب لزقة وأقول "تشتغل!"', hint: 'احتمال تطفي لاحقاً', money: -5000, mood: -8, social: 0, chain: 'screen_cracked', msg: 'تعودت على الخط الأخضر كأنه ستايل.' }
    ]},
    { id: 'ev_22', badge: 'تقنية', emoji: '🔋', title: 'الشاحن الأصلي احترق فجأة!', text: 'شحنك 7% وتحتاج تطلع بعد شوية.', choices: [
      { label: 'شاحن أصلي معتمد', hint: 'يحمي البطارية', money: -28000, mood: 10, social: 0, msg: 'شحن من 7 إلى 80% بلمح البصر!' },
      { label: 'كيبل تجاري سريع بـ 6 آلاف', hint: 'رخيص بس يذوّب الصبر', money: -6000, mood: -8, social: 0, msg: 'يشحن 1% كل ربع ساعة!' }
    ]},
    { id: 'ev_23', badge: 'تقنية', emoji: '🎧', title: 'ضاعت سماعتك اليمين بالباص!', text: 'بقيت تسمع الأغاني بنص دماغ!', choices: [
      { label: 'أشتري طقم سماعات جديد محترم', hint: 'عودة للنعيم الصوتي', money: -38000, mood: 14, social: 2, msg: 'رجع العزل الصوتي والراحة!' },
      { label: 'أشتري سماعة سلكية بـ 5 آلاف', hint: 'تعيش للأبد!', money: -5000, mood: -2, social: 0, msg: 'الأسلاك تتشابك بس الصوت شغّال!' },
      { label: 'أكمّل الشهر بفردة وحدة بس', hint: 'اقتصاد خارق', money: 0, mood: -8, social: 0, msg: 'صرت خبير سماع بأذن وحدة.' }
    ]},
    { id: 'ev_24', badge: 'تقنية', emoji: '💳', title: 'نسيت تلغي اشتراك تطبيق تجريبي!', text: 'وصلك إشعار خصم مفاجئ من البطاقة على برنامج ما فتحته!', choices: [
      { label: 'أراسل الدعم وأطلب استرجاع', hint: 'ممكن يرجع المبلغ!', dynamic: true, kind: 'refund' },
      { label: 'ألغيه وأتحسر عالـ 15 ألف', hint: 'درس للمستقبل', money: -15000, mood: -10, social: 0, msg: 'لغيته وخليت تذكير قبل كل تجربة!' }
    ]},
    { id: 'ev_25', badge: 'تقنية', emoji: '🎮', title: 'لعبة أحلامك صار عليها خصم 70%!', text: 'سعرها صار رخيص… وصحابك كلهم يلعبوها!', choices: [
      { label: 'أشتريها وأقعد ويا الشباب', hint: 'ساعات وناسة!', money: -28000, mood: 20, social: 14, msg: 'أحلى سهرات وضحك بالمايك!' },
      { label: 'أصمد وألعب ألعاب مجانية بس', hint: 'توفير ذكي', money: 0, mood: 4, social: 0, msg: 'وفرت الـ 28 ألف ولعبت على سكلمى!' }
    ]},

    // مواصلات وشارع
    { id: 'ev_26', badge: 'مواصلات', emoji: '🚕', title: 'تأخرت عالدوام والشوارع مسدودة!', text: 'باقي ربع ساعة والمدير يراقب باب المكتب.', choices: [
      { label: 'تكسي خاص طاير من الفرع', hint: 'توصل بالوقت بس مكلف', money: -18000, mood: 8, social: 2, msg: 'دخلت قبل المدير بـ 90 ثانية!' },
      { label: 'كوستر وتبديلتين وركضة', hint: 'مغامرة اقتصادية', money: -4000, mood: -10, social: 0, msg: 'وصلت عرقان بس الفلوس بخير!' },
      { label: 'أبلغ عن ظرف طارئ وأنام شوية', hint: 'خصم + راحة', money: -30000, mood: 14, social: -6, msg: 'نمت للظهر… والخصم سجّل حضور!' }
    ]},
    { id: 'ev_27', badge: 'الشارع', emoji: '🕳️', title: 'حفرة مخفية بلعت تاير سيارتك!', text: 'صوت طقّة خلاك تذكر كل دعاء تعرفه.', choices: [
      { label: 'أبدل تاير جديد وأرتاح', hint: 'أمان أكثر', money: -55000, mood: -4, social: 0, msg: 'راحت الفلوس بس الأمان أهم.' },
      { label: 'تصليح وترقيع عند البنشرجي', hint: 'حل مؤقت ورخيص', money: -12000, mood: -6, social: 0, msg: 'مشّت الأمور وأنت تسوق على مهلك!' }
    ]},
    { id: 'ev_28', badge: 'مواصلات', emoji: '🚨', title: 'مخالفة مرورية ما حسبت حسابها!', text: 'كاميرا التقاطع صوّرتك بأحلى زاوية.', choices: [
      { label: 'أدفعها فوراً وأخلص من الهم', hint: 'صافي ذمة', money: -50000, mood: -14, social: 0, msg: 'أغلى سيلفي بحياتك!' },
      { label: 'أحجزها للشهر الجاي وأنساها', hint: 'توفير مؤقت بس توتر', money: 0, mood: -10, social: -4, msg: 'ظلت ترن بعقلك كل ما تشوف كاميرا.' }
    ]},
    { id: 'ev_29', badge: 'مواصلات', emoji: '⛽', title: 'مؤشر البانزين يلمع أحمر!', text: 'الطابور بالمحطة واصل للشارع العام.', choices: [
      { label: 'أفوّل التانك وأنساه أسبوع', hint: 'راحة بال', money: -32000, mood: 8, social: 0, msg: 'العداد صار فل… شعور ملوك!' },
      { label: 'أعبي بـ 10 آلاف بس', hint: 'على قد المشوار', money: -10000, mood: -2, social: 0, msg: 'تكفيك كم يوم بسلام.' }
    ]},
    { id: 'ev_30', badge: 'مواصلات', emoji: '☀️', title: 'قررتوا طلعة سريعة لخارج المدينة', text: 'جو حلو وصحابك ينتظرون ردك بالسيارة.', choices: [
      { label: 'أروح وأشاركهم الكلفة', hint: 'ذكريات ما تتعوض!', money: -35000, mood: 22, social: 18, msg: 'أحلى يوم بهالشهر بلا منازع!' },
      { label: 'أعتذر وأرتاح بالبيت', hint: 'توفير بس حسرة', money: 0, mood: -8, social: -12, msg: 'شفت صورهم وتمنيت كنت وياهم.' }
    ]},

    // صحة ومظهر
    { id: 'ev_31', badge: 'صحة', emoji: '🦷', title: 'ضرس العقل قرّر يصحى!', text: 'ألم نص الليل يخليك تتمنى تصير روبوت.', choices: [
      { label: 'أروح طبيب أسنان خاص فوراً', hint: 'ألم ينتهي حالاً', money: -60000, mood: 14, social: 0, msg: 'انحلت المشكلة ورجعت تبتسم!' },
      { label: 'مستشفى حكومي + صبر وطابور', hint: 'أوفر بس ياخذ طاقتك', money: -10000, mood: -10, social: 0, msg: 'مشت الأمور بعد انتظار طويل.' },
      { label: 'مسكنات وشاي دافي وبكرة أحلى', hint: 'خطر يرجع أقوى!', money: -3000, mood: -16, social: -2, chain: 'tooth_ignored', msg: 'هدأ شوي… بس ناوي لك نية!' }
    ]},
    { id: 'ev_32', badge: 'مظهر', emoji: '💈', title: 'شعرك صار يشبه عش العصافير!', text: 'باجر عندك لقاء مهم وما ينفع التأجيل.', choices: [
      { label: 'حلاقة + عناية كاملة بصالون مرتب', hint: 'ترجع عريس!', money: -25000, mood: 16, social: 10, msg: 'طلعت من الصالون تمشي بثقة زايدة!' },
      { label: 'حلاق المنطقة البسيط', hint: 'نتيجة طيبة وسعر ممتاز', money: -8000, mood: 8, social: 4, msg: 'الحلاق فاهمك بدون ما تشرح!' },
      { label: 'أقصّه بالبيت ويا أخوي', hint: 'مغامرة عالية الخطورة', dynamic: true, kind: 'haircut' }
    ]},
    { id: 'ev_33', badge: 'صحة', emoji: '🏋️', title: 'حماس الجيم ضربك بنص الليل!', text: 'قررت تصير بطل لياقة… والجيم قريب بـ 40 ألف.', choices: [
      { label: 'أشترك شهر وألتزم!', hint: 'صحة ونشاط عالي', money: -40000, mood: 18, social: 8, msg: 'أول 3 أيام عضلاتك تشتكي وبعدها تحس بالقوة!' },
      { label: 'مشي بالشارع وتمارين بيت مجانية', hint: 'صحي وصفر دينار!', money: 0, mood: 12, social: 0, msg: 'لياقة ببلاش وجيب مليان!' }
    ]},
    { id: 'ev_34', badge: 'صحة', emoji: '🤧', title: 'نزلة برد محترمة خبطتك!', text: 'كلينكس بكل جيب وصوتك صار مثل المذيع القديم.', choices: [
      { label: 'أدوية من الصيدلية وراحة يوم', hint: 'تتعافى بسرعة', money: -18000, mood: 10, social: 0, msg: 'رجع نشاطك بعد يومين!' },
      { label: 'شوربة عدس وليمون وبطانية', hint: 'طب الجدات الأصيل', money: -4000, mood: 8, social: 4, msg: 'عافية ودفا بأقل تكلفة!' }
    ]},
    { id: 'ev_35', badge: 'مظهر', emoji: '👟', title: 'حذاءك اليومي قرّر يفتح فمه!', text: 'يمشي وياك ويضحك من الأمام عند كل خطوة.', choices: [
      { label: 'أشتري حذاء مريح جديد', hint: 'يريح رجليك أشهراً', money: -48000, mood: 14, social: 6, msg: 'أحلى خطوات بالمدينة!' },
      { label: 'أوديه للإسكافي يصلحه بإتقان', hint: 'رخيص وعملي', money: -7000, mood: 4, social: 0, msg: 'رجع متين كأنه أول يوم!' }
    ]},

    // شغل وفرص ومشاريع
    { id: 'ev_36', badge: 'فرصة', emoji: '📦', title: 'صفقة بيع أونلاين سريعة', text: 'صديقك عرض تشترون سماعات جملة وتبيعوها بالسوق المفتوح.', choices: [
      { label: 'أغامر وأدخل بـ 80 ألف', hint: 'يا ربح حلو يا درس!', dynamic: true, kind: 'flip', chainOnWin: 'flip_repeat' },
      { label: 'أشتغل وسيط بدون ما أدفع', hint: 'ربح خفيف ومضمون', money: 35000, mood: 8, social: 8, msg: 'طلّعت 35 ألف صافي بدون مخاطرة!' },
      { label: 'أطنش وأرتاح بالبيت', hint: 'لا ربح ولا خسارة', money: 0, mood: 2, social: -2, msg: 'كملت تتفرج مقاطع.' }
    ]},
    { id: 'ev_37', badge: 'شغل', emoji: '💼', title: 'مهمة مسائية إضافية', text: 'صاحب متجر يحتاج مساعدة 3 ساعات بترتيب طلباته.', choices: [
      { label: 'أقبل وأشتغل بضمير', hint: 'كاش مضمون!', money: 70000, mood: -8, social: -2, msg: 'استلمت 70 ألف كاش! تعب يستاهل.' },
      { label: 'أفاوضه على أجر أعلى', hint: 'يا تصيب يا تخيب', dynamic: true, kind: 'negotiate' },
      { label: 'أرفض وأرتاح هالليلة', hint: 'مزاج صافي', money: 0, mood: 12, social: 4, msg: 'ارتحت نفسياً بس ضاع الكاش.' }
    ]},
    { id: 'ev_38', badge: 'فرصة', emoji: '🛍️', title: 'لقيت جهاز مستعمل بسعر لقطة!', text: 'واحد يبيع ساعة ذكية نظيفة أقل من سعر السوق بنصف المبلغ.', choices: [
      { label: 'أشتريها وأبيعها بسعرها العادل', hint: 'مغامرة بيع سريعة', dynamic: true, kind: 'resell' },
      { label: 'أتركها وأحافظ عالكاش', hint: 'قرار آمن', money: 0, mood: 2, social: 0, msg: 'الأمان مرات يربحك راحة بال.' }
    ]},
    { id: 'ev_39', badge: 'تطوير', emoji: '📚', title: 'كورس أونلاين لمهارة مطلوبة', text: 'سعره 40 ألف وممكن يفتحلك دخل إضافي بالشهر الجاي.', choices: [
      { label: 'أسجل وأستثمر بنفسي', hint: 'يرفع مزاجك وثقتك', money: -40000, mood: 18, social: 4, msg: 'تحس إنك ماشي بالطريق الصح!' },
      { label: 'أتعلم نفس الشي مجاناً من يوتيوب', hint: 'صفر دينار بس يحتاج صبر', money: 0, mood: 8, social: 0, msg: 'وفرت 40 ألف وبدأت تتعلم فوراً!' }
    ]},
    { id: 'ev_40', badge: 'شغل', emoji: '⏰', title: 'تحدي أسبوع عمل إضافي (أوفر تايم)', text: 'المدير عرض 60 ألف إضافية لمن يمسك شفتين بالويكند.', choices: [
      { label: 'أمسكها وأقبض الـ 60 ألف', hint: 'تعب بس جيبتك تبتسم', money: 60000, mood: -14, social: -10, msg: 'نمت يوم الاثنين واقف… بس الفلوس وصلت!' },
      { label: 'أطلع ويا أهلي وأنسى الشفت', hint: 'الوقت معهم أغلى', money: 0, mood: 16, social: 14, msg: 'أحلى ويكند بدون ضغط.' }
    ]},

    // تسوق وإغراءات
    { id: 'ev_41', badge: 'إغراء', emoji: '⌚', title: 'تخفيضات "نصف السعر"!', text: 'ساعة أو عطر تحلم بيه نزل سعره من 120 إلى 60 ألف!', choices: [
      { label: 'أشتريه! الحياة قصيرة!', hint: 'سعادة وكشخة', money: -60000, mood: 18, social: 10, msg: 'شكلك صار عالمي ومحفظتك تتنهد.' },
      { label: 'أشتري بديل حلو بـ 15 ألف', hint: 'وسط وذكي', money: -15000, mood: 10, social: 4, msg: 'انبسطت وبدون خسارة ثقيلة.' },
      { label: 'أقاوم وأقول "الشهر الجاي"', hint: 'إرادة فولاذية!', money: 0, mood: 6, social: 0, msg: 'أنت بطل مقاومة الإعلانات!' }
    ]},
    { id: 'ev_42', badge: 'تسوق', emoji: '👕', title: 'خصم تصفية على قمصان شيك!', text: 'عرض: قطعة بـ 20، أو 3 قطع بـ 45 ألف!', choices: [
      { label: 'آخذ العرض الثلاثي', hint: 'خزانتك تتجدد', money: -45000, mood: 14, social: 8, msg: 'طلعت بأحلى 3 طلات!' },
      { label: 'قطعة وحدة بس تكفيني', hint: 'قرار عاقل', money: -20000, mood: 8, social: 2, msg: 'جددت شكلك بأقل كلفة.' },
      { label: 'ألفّ وأطلع بدون ما أشتري شي', hint: 'توفير كامل', money: 0, mood: -2, social: 0, msg: 'البائع باوع عليك بحزن.' }
    ]},
    { id: 'ev_43', badge: 'إغراء', emoji: '🪑', title: 'كرسي مريح للبيت أو المكتب', text: 'ظهرك يشكو من الكرسي البلاستيك المخلّع.', choices: [
      { label: 'أشتري كرسي طبي مريح', hint: 'ظهرك يشكرك كل يوم', money: -55000, mood: 18, social: 0, msg: 'أول مرة تقعد بدون ما يطگ ظهرك!' },
      { label: 'أحط مخدة وأمشي الشهر', hint: 'أبسط حل مجاني', money: -4000, mood: 4, social: 0, msg: 'فرق ملحوظ بـ 4 آلاف بس!' }
    ]},
    { id: 'ev_44', badge: 'تسوق', emoji: '🧴', title: 'عطر فخم خلص قبل مناسبة', text: 'تبي تطلع ريحتك مميزة بالويكند.', choices: [
      { label: 'عطر أصلي مضمون', hint: 'ثبات عالي', money: -45000, mood: 14, social: 10, msg: 'الكل سألك: "شنو اسم عطرك؟"' },
      { label: 'تركيب نظيف بـ 12 ألف', hint: 'ريحة رهيبة وسعر عسل', money: -12000, mood: 10, social: 6, msg: 'ما حد فرق بينه وبين الأصلي!' }
    ]},

    // حظ ومفاجآت حلوة! (توازن للمتعة والتنوع)
    { id: 'ev_45', badge: 'مفاجأة حلوة', isLucky: true, emoji: '👖', title: 'لقيت 35 ألف بجيب بنطلونك القديم!', text: 'كنت ناوي تغسله… وفجأة طلعلك كنز مدفون!', choices: [
      { label: 'أخبيها بحساب الطوارئ!', hint: 'أذكى خطوة', money: 35000, mood: 16, social: 0, msg: 'شعور أغنى رجل بالعالم!' },
      { label: 'أعزم نفسي على أكل طيب بـ 15 وأخبي الباقي', hint: 'احتفال متوازن', money: 20000, mood: 22, social: 0, msg: 'فرحت وأنت هم ربحت!' }
    ]},
    { id: 'ev_46', badge: 'مفاجأة حلوة', isLucky: true, emoji: '🎉', title: 'ربحت قسيمة شرائية بمسابقة!', text: 'مسابقة شاركت بيها الشهر الماضي طلّعت اسمك!', choices: [
      { label: 'أستخدمها لشراء أساسيات البيت', hint: 'توفر كاش حقيقي', money: 45000, mood: 18, social: 4, msg: 'وفّرت 45 ألف من ميزانية الشهر!' },
      { label: 'أعطي نصها هدية لأمي وأفرحها', hint: 'بركة ومحبة', money: 22000, mood: 24, social: 18, msg: 'البيت كله فرحان بيك!' }
    ]},
    { id: 'ev_47', badge: 'مفاجأة حلوة', isLucky: true, emoji: '💸', title: 'أجتك مكافأة صغيرة على شغلك!', text: 'المدير قالك: "شغلك هالأسبوع مميز، هاي بونص بسيط".', choices: [
      { label: 'أحطها كلها بالمحفظة!', hint: 'دعم قوي للصمود', money: 50000, mood: 16, social: 4, msg: 'المعنويات فوق السحاب!' },
      { label: 'أجيب حلويات للزملاء وأحتفظ بالباقي', hint: 'محبة + كاش', money: 35000, mood: 18, social: 16, msg: 'كل المكتب صار يحبك أكثر!' }
    ]},
    { id: 'ev_48', badge: 'مفاجأة حلوة', isLucky: true, emoji: '🧾', title: 'غلطة حسابية لصالحك!', text: 'اكتشفت إنهم حسبوا عليك اشتراك مرتين الشهر الماضي ورجعولك المبلغ!', choices: [
      { label: 'الحمد لله، رجّعوها كاش!', hint: 'تنفس اصطناعي للميزانية', money: 30000, mood: 14, social: 0, msg: 'أول مرة الغلطة تطلع بصالحك!' }
    ]},
    { id: 'ev_49', badge: 'مفاجأة حلوة', isLucky: true, emoji: '🍽️', title: 'جارك الطيب دزّلك صينية دولمة!', text: '"كلوا وادعولنا!" — وفّرتلك غداء وعشاء اليوم!', choices: [
      { label: 'آكل وأدعي لهم من قلبي!', hint: 'توفير وسعادة', money: 15000, mood: 18, social: 14, msg: 'أطيب دولمة بالتاريخ!' }
    ]},
    { id: 'ev_50', badge: 'موقف عشوائي', emoji: '🐈', title: 'قطة مبللة بالشارع تتوسل أكل!', text: 'عيونها تطالعك وما تقدر تتجاهلها بسهولة.', choices: [
      { label: 'أجيب لها علبة أكل وماي', hint: 'صدقة ومزاجك يطير', money: -5000, mood: 20, social: 6, msg: 'أكلت وبخّرتلك الجو بطاقة حلوة!' },
      { label: 'أشاركها شوية من عشاي', hint: 'رحمة وتوفير', money: 0, mood: 14, social: 4, msg: 'رافقـتك نص الشارع شكراً لك!' }
    ]},
    { id: 'ev_51', badge: 'موقف عشوائي', emoji: '📸', title: 'صحابك يقترحون حجز ملعب خماسي', text: 'الليلة الساعة 9، وحصتك 10 آلاف فقط.', choices: [
      { label: 'أروح وأطلع طاقتي كلّها!', hint: 'رياضة وضحك وتفريغ توتر', money: -10000, mood: 20, social: 16, msg: 'سجلت هدف وضحكت لين تعبت!' },
      { label: 'أحضر مشجّع على الخط ببلاش', hint: 'ضحك وتوفير', money: 0, mood: 10, social: 10, msg: 'صوتك راح من التشجيع بس ما دفعت فلس!' }
    ]},
    { id: 'ev_52', badge: 'موقف عشوائي', emoji: '🚌', title: 'انتهت السهرة وصار لازم ترجع!', text: 'الوقت متأخر والجو حلو، عندك 3 طرق ترجع.', choices: [
      { label: 'تكسي سريع لحد الباب', hint: 'أمان وراحة', money: -12000, mood: 8, social: 0, msg: 'وصلت مرتاح قبل ما تنعس!' },
      { label: 'أرجع ويا صديقي ونحط البانزين بالنص', hint: 'وناسة وأوفر', money: -5000, mood: 12, social: 10, msg: 'كملتم السوالف والطرب بالطريق!' },
      { label: 'مشي طويل وسماعات وأفكار عميقة', hint: 'ببلاش بس تعب', money: 0, mood: 4, social: 0, msg: 'مشيت 6 آلاف خطوة وتفكرت بالحياة.' }
    ]}
  ];

  const state = {
    step: 0,
    day: 1,
    month: MONTHS[0],
    money: 500000,
    mood: 75,
    social: 70,
    deck: [],
    pendingChains: [],
    lastMsg: null,
    playing: false,
    result: null
  };

  const app = document.getElementById('salaryApp');

  function fmtMoney(n) {
    return `${Math.round(n).toLocaleString('en-US')} د.ع`;
  }

  function clamp(v, min, max) {
    return Math.max(min, Math.min(max, v));
  }

  function shuffle(arr) {
    const a = [...arr];
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  }

  function getSeenIds() {
    const s = window.SakalmaStore ? window.SakalmaStore.load() : {};
    return Array.isArray(s.salarySeenIds) ? s.salarySeenIds : [];
  }

  function markSeen(ids) {
    if (!window.SakalmaStore) return;
    window.SakalmaStore.update(s => {
      const set = new Set(Array.isArray(s.salarySeenIds) ? s.salarySeenIds : []);
      ids.forEach(id => set.add(id));
      s.salarySeenIds = [...set];
    });
  }

  function resetSeen() {
    if (!window.SakalmaStore) return;
    window.SakalmaStore.update(s => { s.salarySeenIds = []; });
    if (window.SakalmaShare) window.SakalmaShare.showToast('✅ تمت إعادة ضبط سجل المواقف');
    render();
  }

  function buildDeck() {
    const seenSet = new Set(getSeenIds());
    let unseen = shuffle(EVENTS.filter(e => !seenSet.has(e.id)));
    let seen = shuffle(EVENTS.filter(e => seenSet.has(e.id)));

    // If almost all events seen, allow full reshuffle after grabbing remaining unseen
    const picked = [];
    while (picked.length < TOTAL_STEPS && unseen.length > 0) {
      picked.push(unseen.shift());
    }
    if (picked.length < TOTAL_STEPS) {
      // Reset memory automatically once pool exhausted!
      if (window.SakalmaStore) {
        window.SakalmaStore.update(s => { s.salarySeenIds = picked.map(e => e.id); });
      }
      while (picked.length < TOTAL_STEPS && seen.length > 0) {
        picked.push(seen.shift());
      }
    }

    // Guarantee at least 1 lucky/fun moment per run for nice pacing!
    if (!picked.some(e => e.isLucky)) {
      const luckyPool = shuffle(EVENTS.filter(e => e.isLucky));
      if (luckyPool.length > 0) {
        picked[Math.floor(Math.random() * picked.length)] = luckyPool[0];
      }
    }

    return shuffle(picked);
  }

  function startGame() {
    if (window.SakalmaAudio) window.SakalmaAudio.tap();
    // Rotate monthly modifier randomly (avoid same as last if possible)
    const choices = MONTHS.filter(m => m.id !== state.month.id);
    const month = choices[Math.floor(Math.random() * choices.length)];

    state.month = month;
    state.step = 0;
    state.day = 1;
    state.money = month.money;
    state.mood = month.mood;
    state.social = month.social;
    state.pendingChains = [];
    state.lastMsg = null;
    state.playing = true;
    state.result = null;
    state.deck = buildDeck();
    markSeen(state.deck.map(e => e.id));
    render();
  }

  function resolveChoice(choice) {
    let dm = choice.money || 0;
    let dMood = choice.mood || 0;
    let dSocial = choice.social || 0;
    let msg = choice.msg || '';
    let wonDynamic = false;

    if (choice.dynamic) {
      if (choice.kind === 'flip') {
        if (Math.random() < 0.62) {
          wonDynamic = true;
          dm = 95000; dMood = 18; dSocial = 6;
          msg = 'البيعة ضربت! بعت السماعات وطلّعت ربح صافي 95 ألف!';
        } else {
          dm = -45000; dMood = -12; dSocial = -2;
          msg = 'السوق نام هالأسبوع… خسرت 45 ألف وتعلمت درس!';
        }
      } else if (choice.kind === 'negotiate') {
        if (Math.random() < 0.56) {
          dm = 115000; dMood = 10; dSocial = 6;
          msg = 'التفاوض نجح! قبل يرفعلك السعر إلى 115 ألف!';
        } else {
          dm = 0; dMood = -10; dSocial = -4;
          msg = 'قالك "السعر غالي" وراح شاف غيرك!';
        }
      } else if (choice.kind === 'diy') {
        if (Math.random() < 0.52) {
          dm = -10000; dMood = 16; dSocial = 6;
          msg = 'طلعت فنان سباكة! صلحتها بـ 10 آلاف بس!';
        } else {
          dm = -65000; dMood = -16; dSocial = 0;
          msg = 'انكسرت الصمولة وكلف السباك 65 ألف بدل 45!';
        }
      } else if (choice.kind === 'ac_clean') {
        if (Math.random() < 0.6) {
          dm = 0; dMood = 16; dSocial = 0;
          msg = 'تنظيف الفلتر نفع! رجع يبرد مجاناً!';
        } else {
          dm = -55000; dMood = -8; dSocial = 0;
          msg = 'طلع يحتاج غاز أصلاً وجبت فني بـ 55 ألف!';
        }
      } else if (choice.kind === 'rent_neg') {
        if (Math.random() < 0.55) {
          dm = 0; dMood = 14; dSocial = 6;
          msg = 'أقنعته باللطف ووافق يثبت الإيجار القديم!';
        } else {
          dm = -40000; dMood = -12; dSocial = -4;
          msg = 'ما اقتنع وقالك "الكل زوّد يا ابني".';
        }
      } else if (choice.kind === 'refund') {
        if (Math.random() < 0.65) {
          dm = 0; dMood = 14; dSocial = 0;
          msg = 'الدعم الفني طلع محترم ورجّعلك الفلوس كاملة!';
        } else {
          dm = -15000; dMood = -10; dSocial = 0;
          msg = 'رفضوا الاسترجاع… تعوضها بغيرها!';
        }
      } else if (choice.kind === 'haircut') {
        if (Math.random() < 0.45) {
          dm = 0; dMood = 16; dSocial = 6;
          msg = 'أخوك طلع فنان! قصة مثالية ببلاش!';
        } else {
          dm = -15000; dMood = -14; dSocial = -6;
          msg = 'خربها واضطريت تروح للحلاق يعدلها!';
        }
      } else if (choice.kind === 'resell') {
        if (Math.random() < 0.6) {
          dm = 65000; dMood = 16; dSocial = 4;
          msg = 'بعتها بيومين وطلعت صافي 65 ألف ربح!';
        } else {
          dm = -25000; dMood = -10; dSocial = 0;
          msg = 'طلعت تحتاج صيانة وبعتها بأقل شوية!';
        }
      } else if (choice.kind === 'collect') {
        if (Math.random() < 0.55) {
          dm = 50000; dMood = 18; dSocial = 6;
          msg = 'رجّعلك الـ 50 ألف كاملة مع اعتذار!';
        } else {
          dm = 0; dMood = -16; dSocial = -16;
          msg = 'قالك "خلّص الراتب" وحطلك بلوك مبطّن!';
        }
      }
    }

    // Queue follow-up consequence event 2–3 turns later!
    if (choice.chain && FOLLOW_UPS[choice.chain]) {
      state.pendingChains.push({ triggerAt: state.step + 2, ev: FOLLOW_UPS[choice.chain] });
    }
    if (wonDynamic && choice.chainOnWin && FOLLOW_UPS[choice.chainOnWin]) {
      state.pendingChains.push({ triggerAt: state.step + 2, ev: FOLLOW_UPS[choice.chainOnWin] });
    }

    // Apply month modifier twist (e.g. summer heat makes mood dip faster on negative choices)
    if (state.month.id === 'summer' && dm < -30000) dMood -= 4;

    state.money += dm;
    state.mood = clamp(state.mood + dMood, 0, 100);
    state.social = clamp(state.social + dSocial, 0, 100);
    state.lastMsg = `${msg} (${dm >= 0 ? '+' : ''}${fmtMoney(dm)})`;

    if (window.SakalmaAudio) {
      if (dm > 0) window.SakalmaAudio.coin();
      else if (dm <= -50000 || state.money <= 0) window.SakalmaAudio.wrong();
      else window.SakalmaAudio.tap();
    }

    state.step += 1;
    state.day = Math.min(TOTAL_DAYS, Math.round(1 + (state.step / TOTAL_STEPS) * (TOTAL_DAYS - 1)));

    // Inject queued chain follow-up event if due!
    const dueIdx = state.pendingChains.findIndex(c => c.triggerAt <= state.step);
    if (dueIdx !== -1 && state.step < TOTAL_STEPS) {
      const due = state.pendingChains.splice(dueIdx, 1)[0];
      state.deck[state.step] = due.ev;
    }

    if (state.money <= 0 || state.mood <= 0 || state.social <= 0 || state.step >= TOTAL_STEPS) {
      finishGame();
    } else {
      render();
    }
  }

  function finishGame() {
    state.playing = false;
    let emoji = '🦁';
    let title = 'أسطورة الصمود';
    let subtitle = 'عبرت الـ 30 يوم وراسك مرفوع والراتب الجاي بالطريق!';
    let earned = 60;

    if (state.money <= 0) {
      emoji = '💸';
      title = `فلّست بيوم ${state.day}!`;
      subtitle = 'خلص الراتب قبل ما يخلص الشهر… هسه تبدأ مرحلة التداين!';
      earned = 25 + state.day;
    } else if (state.mood <= 0) {
      emoji = '😵‍💫';
      title = 'منهار نفسياً!';
      subtitle = 'وفّرت فلوس بس أعصابك طارت — الصمود يحتاج توازن هم!';
      earned = 30 + state.day;
    } else if (state.social <= 0) {
      emoji = '🏝️';
      title = 'وحيد الصحراء!';
      subtitle = 'المحفظة بخير بس الكروب والأهل زعلوا عليك كلهم!';
      earned = 30 + state.day;
    } else if (state.money >= 250000) {
      emoji = '👑';
      title = 'ملك التقشّف الذهبي';
      subtitle = 'ختمت الشهر ومعاك أكثر من نص راتبك! أستاذ الاقتصاد!';
      earned = 120;
      state.day = 30;
    } else if (state.money >= 100000 && state.mood >= 50 && state.social >= 50) {
      emoji = '🦁';
      title = 'أسطورة التوازن';
      subtitle = 'ختمت الـ 30 يوم بفلوس ومزاج وعلاقات مثل الذهب!';
      earned = 100;
      state.day = 30;
    } else {
      emoji = '😅';
      title = 'واصل بالبركة!';
      subtitle = 'دخلت يوم 30 على الحافة… المهم ما أعلنت إفلاسك!';
      earned = 75;
      state.day = 30;
    }

    state.result = { emoji, title, subtitle, earned };

    if (window.SakalmaAudio) {
      if (state.money > 0 && state.mood > 0 && state.social > 0) window.SakalmaAudio.win();
      else window.SakalmaAudio.crash();
    }

    if (window.SakalmaStore) {
      window.SakalmaStore.addPoints(earned, { incrementPlayed: true });
      window.SakalmaStore.update(s => {
        s.salaryRuns = (s.salaryRuns || 0) + 1;
        if (state.day > s.salaryBestDays) s.salaryBestDays = state.day;
        if (state.money > s.salaryBestMoney) s.salaryBestMoney = state.money;
      });
    }

    render();
  }

  function shareMessage() {
    const r = state.result;
    return [
      `لعبت «محاكي الراتب» في سكلمى (${state.month.emoji} ${state.month.label})`,
      `${r.emoji} النتيجة: ${r.title}`,
      `📅 صمدت: ${state.day} يوم`,
      `💰 المتبقي: ${fmtMoney(Math.max(0, state.money))}`,
      `تقدر تصمد أكثر مني؟`
    ].join('\n');
  }

  function meterHtml(label, valueText, pct, cls) {
    const clamped = clamp(pct, 0, 100);
    const lowCls = clamped <= 25 ? 'low' : cls;
    return `
      <div class="meter">
        <div class="meter-top">
          <span>${label}</span>
          <span class="meter-val">${valueText}</span>
        </div>
        <div class="meter-track">
          <div class="meter-fill ${lowCls}" style="width:${clamped}%"></div>
        </div>
      </div>
    `;
  }

  function render() {
    const seenCount = Math.min(EVENTS.length, getSeenIds().length);

    if (!state.playing && !state.result) {
      app.innerHTML = `
        <div class="meta-bar">
          <span>🎲 اكتشفت <strong>${seenCount} / ${EVENTS.length}</strong> موقف جديد</span>
          ${seenCount > 0 ? `<button class="reset-link" id="btnResetSeen" type="button">تصفير السجل</button>` : ''}
        </div>
        <div class="result-card">
          <div class="result-emoji">💼</div>
          <h2 class="result-title">جاهز تواجه شهر جديد؟</h2>
          <p class="result-subtitle">كل جولة تختارلك <strong>ظرف شهري مختلف</strong> ومواقف جديدة ما مرت عليك قبل، مع <strong>عواقب مفاجئة</strong> لقراراتك!</p>
          <button class="btn btn-primary" id="btnStartSalary" type="button">استلم الراتب وابدأ</button>
        </div>
      `;
      document.getElementById('btnStartSalary').addEventListener('click', startGame);
      const rb = document.getElementById('btnResetSeen');
      if (rb) rb.addEventListener('click', resetSeen);
      return;
    }

    if (state.result) {
      const r = state.result;
      app.innerHTML = `
        <div class="meta-bar">
          <span>${state.month.emoji} ${state.month.label}</span>
          <span>اكتشفت ${seenCount} / ${EVENTS.length} موقف</span>
        </div>
        <div class="result-card">
          <div class="result-emoji">${r.emoji}</div>
          <h2 class="result-title">${r.title}</h2>
          <p class="result-subtitle">${r.subtitle}</p>
          <div class="result-stats">
            <div class="result-stat"><strong>${state.day} / 30</strong><span>أيام الصمود</span></div>
            <div class="result-stat"><strong>${fmtMoney(Math.max(0, state.money))}</strong><span>المتبقي بالمحفظة</span></div>
            <div class="result-stat"><strong>+${r.earned} ⭐</strong><span>نقاط سكلمى</span></div>
          </div>
          <div class="share-actions">
            <button class="btn btn-whatsapp" id="btnShareWa" type="button">شارك على واتساب</button>
            <button class="btn btn-secondary" id="btnShareAny" type="button">نسخ / مشاركة</button>
            <button class="btn btn-primary" id="btnReplaySalary" type="button">شهر جديد (مواقف جديدة)</button>
          </div>
        </div>
      `;
      document.getElementById('btnShareWa').addEventListener('click', () => window.SakalmaShare.shareWhatsApp(shareMessage()));
      document.getElementById('btnShareAny').addEventListener('click', () => window.SakalmaShare.shareText(shareMessage(), 'نتيجتي في محاكي الراتب'));
      document.getElementById('btnReplaySalary').addEventListener('click', startGame);
      return;
    }

    const ev = state.deck[state.step];
    const moneyPct = (state.money / state.month.money) * 100;
    const dayPct = (state.day / TOTAL_DAYS) * 100;
    const badgeCls = ev.isChain ? 'event-badge chain' : ev.isLucky ? 'event-badge lucky' : 'event-badge';

    app.innerHTML = `
      <div class="month-banner">
        <span>${state.month.emoji} ${state.month.label}</span>
        <span style="font-weight:600;font-size:0.8rem">${state.month.note}</span>
      </div>
      <div class="meters-row">
        ${meterHtml('💰 الفلوس', Math.max(0, Math.round(state.money / 1000)) + ' ألف', moneyPct, 'money')}
        ${meterHtml('😊 المزاج', state.mood + '%', state.mood, 'mood')}
        ${meterHtml('👥 العلاقات', state.social + '%', state.social, 'social')}
      </div>
      <div class="day-progress">
        <span>اليوم ${state.day} من ${TOTAL_DAYS}</span>
        <div class="day-track"><div class="day-fill" style="width:${dayPct}%"></div></div>
      </div>
      ${state.lastMsg ? `<div class="outcome-banner">${state.lastMsg}</div>` : ''}
      <div class="event-card">
        <span class="${badgeCls}">${ev.badge}</span>
        <div class="event-emoji" aria-hidden="true">${ev.emoji}</div>
        <h2 class="event-title">${ev.title}</h2>
        <p class="event-text">${ev.text}</p>
      </div>
      <div class="choices-list" id="choicesList">
        ${ev.choices.map((c, idx) => `
          <button class="choice-btn" type="button" data-idx="${idx}">
            <span class="choice-main">${c.label}</span>
            <span class="choice-hint">${c.hint}</span>
          </button>
        `).join('')}
      </div>
    `;

    app.querySelectorAll('.choice-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const idx = Number(btn.dataset.idx);
        resolveChoice(ev.choices[idx]);
      });
    });
  }

  render();
})();
