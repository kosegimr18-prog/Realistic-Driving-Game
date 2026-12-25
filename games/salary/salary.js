/* سكلمى — محاكي الشهر براتب 500 ألف */
(function () {
  const START_MONEY = 500000;
  const TOTAL_DAYS = 30;
  const TOTAL_STEPS = 12;

  const MILESTONES = [
    {
      badge: 'أول الشهر',
      emoji: '⚡',
      title: 'أبو المولدة دقّ الباب!',
      text: 'بعد ساعتين من استلام الراتب، وصلت رسالة: "اشتراك المولدة مال هالشهر زاد، السعر 100 ألف!".',
      choices: [
        { label: 'أدفع الاشتراك كامل وراسي بارد', hint: 'مكيف بارد + راحة بال', money: -100000, mood: 14, social: 4, msg: 'دفعت الـ 100 ألف… الغرفة ثلاجة بس المحفظة نحفت!' },
        { label: 'أقلل الأمبيرات وأتحمّل الحر شوية', hint: 'أرخص بـ 50% بس مزاجك يتأثر', money: -50000, mood: -12, social: 0, msg: 'صفيت على أمبيرين ومروحة، والفلوس لسا تتنفس.' },
        { label: 'أعتمد على الوطنية وأبوس إيد الحظ', hint: 'بلاش… بس انتبه للجو!', money: 0, mood: -26, social: -5, msg: 'الكهرباء طفت نص الليل… عرقت وقررت تفكر بحل آخر.' }
      ]
    },
    {
      badge: 'تواصل اجتماعي',
      emoji: '🍢',
      title: 'الشباب يعزمونك على كباب!',
      text: 'كروب الأصدقاء مولّع: "تعال عالعشاء الليلة، السهرة عليك لو بالنص!"',
      choices: [
        { label: 'أدفع الحساب كله وأصير كريم القعدة', hint: 'علاقات طايرة بالسما… بس غالي', money: -85000, mood: 16, social: 24, msg: 'صار اسمك "الشيخ" بالكروب… والمحفظة تبجي بالزاوية.' },
        { label: 'أروح وأدفع حصتي بس', hint: 'توازن محترم', money: -25000, mood: 10, social: 12, msg: 'أكلت كباب وضحكت، وطلعت بأقل الخسائر!' },
        { label: 'أعتذر بحجة "بطني توجعني"', hint: 'توفير كامل بس الكروب يزعل', money: 0, mood: -8, social: -18, msg: 'وفّرت الفلوس… بس الكروب نزل عليك ميمز أسبوع كامل.' }
      ]
    },
    {
      badge: 'فرصة ومغامرة',
      emoji: '📦',
      title: 'صفقة بيع أونلاين سريعة',
      text: 'صديقك عرض عليك تشترون سماعات جملة وتبيعوها عالسوق المفتوح بنهاية الأسبوع.',
      choices: [
        { label: 'أغامر وأدخل بـ 80 ألف', hint: 'احتمال ربح حلو أو خسارة بسيطة', dynamic: true, kind: 'flip' },
        { label: 'أعرضها بدون ما أدفع (وساطة)', hint: 'مضمونة وربح خفيف', money: 35000, mood: 6, social: 6, msg: 'جبت زبونين وطلعت 35 ألف صافي بدون مخاطرة! ذيب!' },
        { label: 'أعتذر وأنام مرتاح', hint: 'بدون ربح وبدون خسارة', money: 0, mood: 2, social: -4, msg: 'تركت الفرصة وكمّلت تتفرج ريلز.' }
      ]
    },
    {
      badge: 'مفاجأة الشارع',
      emoji: '📱',
      title: 'شاشتك طاحت على الكاشي!',
      text: 'صوت الكسرة سمعته حتى الجيران. الشاشة تشتغل بس فيها خط أخضر يشبه الليزر.',
      choices: [
        { label: 'أبدل الشاشة أصلية', hint: 'غالية بس ترجع نفس الجديد', money: -75000, mood: 10, social: 0, msg: 'الشاشة تلمع… بس صرت تباوع عليها وتتحسر.' },
        { label: 'أركّب لزقة وأقول "عادي تشتغل"', hint: 'توفير ممتاز على حساب الأعصاب', money: -5000, mood: -10, social: -2, msg: 'كملت الشهر بالخط الأخضر… وتعودت عليه كأنه ديكور.' },
        { label: 'أصلحها عند محل رخيص بالحلة', hint: 'مخاطرة متوسطة', money: -30000, mood: -2, social: 0, msg: 'مشت الحال! بس سطوع الشاشة صار أقل بشوية.' }
      ]
    },
    {
      badge: 'موقف عائلي',
      emoji: '💐',
      title: 'عيد ميلاد الوالدة!',
      text: 'فجأة تذكرت إن عيد ميلاد أمك اليوم وما مجهّز شي.',
      choices: [
        { label: 'أشتريلها هدية فخمة وكيكة', hint: 'دعاءها يسوى الدنيا', money: -65000, mood: 22, social: 20, msg: 'ابتسامة أمك ردتلك الروح… وصرت بطل البيت.' },
        { label: 'أجيب ورد وحلويات مرتبة', hint: 'لفتة لطيفة بسعر معقول', money: -20000, mood: 15, social: 14, msg: 'فرحت جداً باللفتة وبقى بالمحفظة خير.' },
        { label: 'أكتفي بـ "كل عام وأنتِ بخير" واتساب', hint: 'بلاش… بس العتب جاي بالطريق', money: 0, mood: -16, social: -20, msg: 'أخواتك نظرو لك بنظرة… صمت قاتل!' }
      ]
    },
    {
      badge: 'إنترنت ومزاج',
      emoji: '📶',
      title: 'خلص اشتراك الإنترنت بنص فيلم!',
      text: 'الراوتر صار يرمش أحمر، والتطبيق يگول جدّد الباقة هسه.',
      choices: [
        { label: 'أجدد باقة فايبر سريعة', hint: 'سرعة طيارة ومزاج عالي', money: -35000, mood: 12, social: 4, msg: 'رجع النت يطير وكملت سهرتك!' },
        { label: 'أكتفي بباقة جوال اقتصادية', hint: 'تمشي الحال', money: -12000, mood: -4, social: 0, msg: 'الفيلم يقطع كل 30 ثانية بس وفّرت!' },
        { label: 'أظل بلا نت وأسوي "ديتوكس رقمي"', hint: 'توفير + ملل رهيب', money: 0, mood: -18, social: -12, msg: 'بقيت تقرأ مكونات معجون الأسنان من الملل!' }
      ]
    },
    {
      badge: 'مناسبة كبيرة',
      emoji: '💍',
      title: 'عرس ابن عمك المفاجئ',
      text: 'الكارت وصل واتساب: "حضوركم يشرّفنا… وما نقبل عذر!". لازم هدية أو نوط.',
      choices: [
        { label: 'أروح وأعطي نوط يبيض الوجه', hint: 'علاقات عالية بس يوجع الجيب', money: -70000, mood: 8, social: 22, msg: 'العم يمدحك گدام القاعة كلها… بس حسابك ينزف.' },
        { label: 'أحضر ويا الجماعة بهدية مشتركة', hint: 'حل ذكي ووسط', money: -25000, mood: 8, social: 10, msg: 'رقصت دبكـة ورجعت مرتاح الجيب!' },
        { label: 'أسوي روحي مداوم شفت ليلي', hint: 'العيلة بتحقق بالقضية', money: 0, mood: -8, social: -22, msg: 'الخال سأل عليك 4 مرات… ورصيدك الاجتماعي هبط.' }
      ]
    },
    {
      badge: 'مواصلات',
      emoji: '🚕',
      title: 'الشارع ازدحام والدوام بعد ربع ساعة!',
      text: 'المنبّه ما دق، والشمس واگفة بنص السما.',
      choices: [
        { label: 'أطلب تكسي خاص طاير', hint: 'توصل بالوقت بس غالي', money: -18000, mood: 8, social: 2, msg: 'وصلت قبل المدير بدقيقتين!' },
        { label: 'كوستر وتبديلتين وركضة', hint: 'رخيص ومغامرة صيفية', money: -4000, mood: -10, social: 0, msg: 'وصلت عرقان بس وفّرت حق غداك.' },
        { label: 'آخذ إجازة طارئة وأكمّل نوم', hint: 'خصم من الراتب بس أحلى نومة', money: -35000, mood: 18, social: -4, msg: 'نمت للظهر… والخصم ينتظرك بأدب.' }
      ]
    },
    {
      badge: 'شغل إضافي',
      emoji: '💼',
      title: 'أجتك شغلة سريعة بالمساء',
      text: 'صاحب متجر يحتاج مساعدة لـ 3 ساعات بتنظيم وترتيب طلباته.',
      choices: [
        { label: 'أقبل وأشتغل بضمير', hint: 'دخل إضافي محترم!', money: 75000, mood: -10, social: -4, msg: 'استلمت 75 ألف كاش! التعب راح بس الفلوس حلوة.' },
        { label: 'أفاوضه على مبلغ أعلى وأشوف', hint: 'يا تصيب يا تخيب', dynamic: true, kind: 'negotiate' },
        { label: 'أرفض وأرتاح بالبيت', hint: 'مزاج ممتاز بدون تعب', money: 0, mood: 14, social: 4, msg: 'ريّحت أعصابك بس ضيعت الكاش.' }
      ]
    },
    {
      badge: 'نص الليل',
      emoji: '🍔',
      title: 'جوع الساعة 2 بالليل!',
      text: 'فتحت تطبيق التوصيل بالخطأ… وطلعتلك صورة صاج وشاورما تلمع.',
      choices: [
        { label: 'أطلب وجبة كبيرة مع بيبسي', hint: 'سعادة لحظية غالية', money: -18000, mood: 16, social: 0, msg: 'أكلت وابتسمت… وبعدين ندمت لما شفت الحساب.' },
        { label: 'بيض وطماطة بالبيت + چاي', hint: 'فطور الملوك الاقتصادي', money: -2000, mood: 6, social: 0, msg: 'الطعم عالمي والسعر أسطوري!' },
        { label: 'أشرب ماي وأنام وأنا جوعان', hint: 'توفير قاسي', money: 0, mood: -12, social: 0, msg: 'حلمت بصاج طول الليل.' }
      ]
    },
    {
      badge: 'صحة',
      emoji: '🦷',
      title: 'ضرس العقل قرّر يصحى!',
      text: 'وجع نص الليل يخليك تفكر تطلع تركض بالشارع.',
      choices: [
        { label: 'أروح عيادة خاصة وأخلّص', hint: 'ألم يروح فوراً بس مكلف', money: -60000, mood: 14, social: 0, msg: 'رجعت تبتسم للحياة!' },
        { label: 'مستشفى حكومي + صبر وطابور', hint: 'أرخص بس ياخذ يومك ومزاجك', money: -10000, mood: -12, social: 0, msg: 'مشّت الأمور بعد انتظار طويل!' },
        { label: 'مسكنات وشاي دافي وأقول بكرة', hint: 'مؤقت ويؤثر عالمزاج', money: -3000, mood: -22, social: -5, msg: 'الوجع ظل يغني بأذنك طول الليل.' }
      ]
    },
    {
      badge: 'الإغراء الكبير',
      emoji: '🛍️',
      title: 'تخفيضات "نصف السعر"!',
      text: 'إعلان يطلعلك بكل مكان: ساعة/حذاء رهيب كان بـ 120 صار بـ 60 ألف!',
      choices: [
        { label: 'أشتريه! ما تتفوّت!', hint: 'كشخة ومزاج بس ضربة للميزانية', money: -60000, mood: 18, social: 10, msg: 'شكلك نار بس الفلوس تودّعك.' },
        { label: 'أقول لنفسي "الشهر الجاي" وأطلع', hint: 'قوة إرادة خارقة!', money: 0, mood: 6, social: 0, msg: 'صفّقت لنفسك… مقاومة بطولية!' },
        { label: 'أشتري هدية صغيرة بديل بـ 15 ألف', hint: 'تراضي نفسك بأقل تكلفة', money: -15000, mood: 9, social: 4, msg: 'دلّلت نفسك بدون ما تفلس!' }
      ]
    },
    {
      badge: 'زيارة مفاجئة',
      emoji: '☕',
      title: 'ضيف عزيز طلع لك على غفلة',
      text: 'صديق قديم مر بمنطقتك: "أنا قريب عالبيت، أشرب چاي وأروح!".',
      choices: [
        { label: 'أعزمه على مطعم راقي', hint: 'كرم عالي', money: -45000, mood: 10, social: 18, msg: 'انبسط جداً وحكى لكل الناس عن ضيافتك.' },
        { label: 'ضيافة بيت مرتبة وچاي ومكسرات', hint: 'أصالة وتوفير', money: -8000, mood: 12, social: 16, msg: 'أحلى گعدة وسوالف ويا أحلى توفير!' },
        { label: 'أگله مشغول بالبيت وأقابله برة 5 دقايق', hint: 'بلاش بس مو حلوة بحقك', money: 0, mood: -6, social: -16, msg: 'اللقاء كان بارد مثل العصير اللي ما طلبتوه.' }
      ]
    },
    {
      badge: 'مصاريف غير متوقعة',
      emoji: '💧',
      title: 'بوري الماي انثقب بالحمام!',
      text: 'البيت تحوّل إلى نافورة رومانية وأنت تباوع مصدوم.',
      choices: [
        { label: 'أجيب سباك محترف فوراً', hint: 'تصليح مضمون', money: -45000, mood: 6, social: 0, msg: 'انحلّت المشكلة بسرعة… والنافورة وقفت!' },
        { label: 'أصلّحه بنفسي بعد فيديو يوتيوب', hint: 'احتمال تنجح أو تغرق!', dynamic: true, kind: 'diy' },
        { label: 'ألفّه بتيب أسود وأمشيها', hint: 'رخيص بس الخطر مستمر', money: -3000, mood: -14, social: 0, msg: 'ينقط كل دقيقة… صوت يعزف سمفونية التوتر.' }
      ]
    }
  ];

  const state = {
    step: 0,
    day: 1,
    money: START_MONEY,
    mood: 75,
    social: 70,
    deck: [],
    lastMsg: null,
    playing: false,
    result: null
  };

  const app = document.getElementById('salaryApp');

  function fmtMoney(n) {
    return `${Math.round(n).toLocaleString('ar-IQ')} د.ع`;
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

  function startGame() {
    if (window.SakalmaAudio) window.SakalmaAudio.tap();
    state.step = 0;
    state.day = 1;
    state.money = START_MONEY;
    state.mood = 75;
    state.social = 70;
    state.lastMsg = null;
    state.playing = true;
    state.result = null;
    state.deck = shuffle(MILESTONES).slice(0, TOTAL_STEPS);
    // Keep Day 1 bill realistic if possible
    const billIdx = state.deck.findIndex(e => e.title.includes('المولدة'));
    if (billIdx > 0) {
      [state.deck[0], state.deck[billIdx]] = [state.deck[billIdx], state.deck[0]];
    }
    render();
  }

  function resolveChoice(choice) {
    let dm = choice.money || 0;
    let dMood = choice.mood || 0;
    let dSocial = choice.social || 0;
    let msg = choice.msg || '';

    if (choice.dynamic) {
      if (choice.kind === 'flip') {
        if (Math.random() < 0.62) {
          dm = 95000; dMood = 18; dSocial = 6;
          msg = 'البيعة ضربت! بعت السماعات وطلّعت ربح صافي 95 ألف!';
        } else {
          dm = -45000; dMood = -14; dSocial = -2;
          msg = 'السوق نام هالأسبوع… خسرت 45 ألف وتعلمت درس!';
        }
      } else if (choice.kind === 'negotiate') {
        if (Math.random() < 0.55) {
          dm = 115000; dMood = 8; dSocial = 6;
          msg = 'التفاوض نجح! قبل يرفعلك السعر إلى 115 ألف!';
        } else {
          dm = 0; dMood = -10; dSocial = -6;
          msg = 'قالك "السعر غالي" وراح شاف غيرك!';
        }
      } else if (choice.kind === 'diy') {
        if (Math.random() < 0.5) {
          dm = -10000; dMood = 16; dSocial = 6;
          msg = 'طلعت فنان سباكة! صلحّته بـ 10 آلاف بس!';
        } else {
          dm = -65000; dMood = -18; dSocial = 0;
          msg = 'كسرت الصمولة وصار السباك ياخذ منك 65 ألف بدل 45!';
        }
      }
    }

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

    // Check ending conditions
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
      subtitle = 'خلص الراتب قبل ما يخلص الشهر… هسة تبدأ مرحلة التداين!';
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
        if (state.day > s.salaryBestDays) s.salaryBestDays = state.day;
        if (state.money > s.salaryBestMoney) s.salaryBestMoney = state.money;
      });
    }

    render();
  }

  function shareMessage() {
    const r = state.result;
    return [
      `لعبت «محاكي الشهر براتب 500 ألف» في سكلمى!`,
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
    if (!state.playing && !state.result) {
      app.innerHTML = `
        <div class="result-card">
          <div class="result-emoji">💼</div>
          <h2 class="result-title">جاهز تواجه الشهر؟</h2>
          <p class="result-subtitle">تبدأ بـ <strong>500,000 د.ع</strong>، ومزاج 75%، وعلاقات 70%. اختار بذكاء حتى تعبر الـ 30 يوم بدون ما تفلس!</p>
          <button class="btn btn-primary" id="btnStartSalary" type="button">استلم الراتب وابدأ</button>
        </div>
      `;
      document.getElementById('btnStartSalary').addEventListener('click', startGame);
      return;
    }

    if (state.result) {
      const r = state.result;
      app.innerHTML = `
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
            <button class="btn btn-primary" id="btnReplaySalary" type="button">العب مرة ثانية</button>
          </div>
        </div>
      `;
      document.getElementById('btnShareWa').addEventListener('click', () => window.SakalmaShare.shareWhatsApp(shareMessage()));
      document.getElementById('btnShareAny').addEventListener('click', () => window.SakalmaShare.shareText(shareMessage(), 'نتيجتي في محاكي الراتب'));
      document.getElementById('btnReplaySalary').addEventListener('click', startGame);
      return;
    }

    const ev = state.deck[state.step];
    const moneyPct = (state.money / START_MONEY) * 100;
    const dayPct = (state.day / TOTAL_DAYS) * 100;

    app.innerHTML = `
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
        <span class="event-badge">${ev.badge}</span>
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
