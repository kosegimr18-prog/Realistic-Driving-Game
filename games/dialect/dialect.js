/* سكلمى — خمّن اللهجة والمثل (تحدي يومي + لعب حر) */
(function () {
  const ROUND_LEN = 5;

  const BANK = [
    { word: 'شاكو ماكو', region: '🇮🇶 عراقية', example: '«هلا يا غالي، شاكو ماكو؟»', answer: 'ما الأخبار؟', options: ['ما الأخبار؟', 'وين رايح؟', 'ليش متأخر؟', 'كم الساعة؟'], hint: 'تقال بالتحية اليومية بين الأصحاب.' },
    { word: 'خوش', region: '🇮🇶 عراقية', example: '«والله خوش فكرة!»', answer: 'جيد / ممتاز', options: ['جيد / ممتاز', 'غريب', 'مزعج', 'غالي جداً'], hint: 'تستخدم لوصف شيء يعجبك.' },
    { word: 'معود', region: '🇮🇶 عراقية', example: '«شبيك يا معود؟»', answer: 'يا صاحبي / يا أخي', options: ['يا صاحبي / يا أخي', 'يا متأخر', 'يا غريب', 'يا تاجر'], hint: 'نداء لطيف ومألوف بالحديث اليومي.' },
    { word: 'باچر', region: '🇮🇶 عراقية', example: '«أمرلك باچر الصبح»', answer: 'غداً', options: ['غداً', 'البارحة', 'الآن', 'بعد أسبوع'], hint: 'مرتبطة بالوقت القادم.' },
    { word: 'كشخة', region: '🇮🇶 عراقية / خليجية', example: '«طالع اليوم كشخة!»', answer: 'أنيق ومرتب', options: ['أنيق ومرتب', 'مستعجل', 'تعبان', 'جوعان'], hint: 'تقال لما شخص يلبس حلو.' },
    { word: 'تمن', region: '🇮🇶 عراقية', example: '«الغدا اليوم تمن وقيمة»', answer: 'الأرز', options: ['الأرز', 'الخبز', 'العدس', 'اللبن'], hint: 'طبق أساسي على السفرة العراقية.' },
    { word: 'ميز', region: '🇮🇶 عراقية', example: '«حط الكاسة على الميز»', answer: 'الطاولة', options: ['الطاولة', 'الكرسي', 'الرف', 'الباب'], hint: 'قطعة أثاث بالبيت.' },
    { word: 'شلونك', region: '🇮🇶 عراقية / خليجية', example: '«شلونك اليوم؟ إن شاء الله زين»', answer: 'كيف حالك؟', options: ['كيف حالك؟', 'شو لونك؟', 'من وين أنت؟', 'شسمك؟'], hint: 'أشهر سؤال تحية بالعراق والخليج.' },
    { word: 'وايد', region: '🇸🇦 خليجية', example: '«المكان حلو وايد!»', answer: 'كثيراً / جداً', options: ['كثيراً / جداً', 'قليلاً', 'بعيداً', 'قديم'], hint: 'عكس «شوية».' },
    { word: 'صج', region: '🇸🇦 خليجية', example: '«صج والله؟ ما أصدق!»', answer: 'حقاً / فعلاً', options: ['حقاً / فعلاً', 'مزاح', 'مستحيل', 'ممكن'], hint: 'تستخدم للاستغراب والتأكد.' },
    { word: 'حيل', region: '🇰🇼 خليجية / عراقية', example: '«الجو حار حيل اليوم»', answer: 'بقوة / جداً', options: ['بقوة / جداً', 'ببطء', 'خفيف', 'عادي'], hint: 'تؤكد شدة الشيء.' },
    { word: 'سوالف', region: '🇸🇦 خليجية / عراقية', example: '«خلينا نقعد ونسولف»', answer: 'أحاديث وقصص', options: ['أحاديث وقصص', 'مشاكل', 'ألعاب', 'ملابس'], hint: 'تصير حلوة مع كوب شاي.' },
    { word: 'غشيم', region: '🇸🇦 خليجية', example: '«لا تزعل، لسا غشيم بالسواقة»', answer: 'قليل الخبرة / مبتدئ', options: ['قليل الخبرة / مبتدئ', 'خبير', 'سريع الغضب', 'بخيل'], hint: 'وصف لشخص أول مرة يجرب شي.' },
    { word: 'زهقان', region: '🇪🇬 مصرية', example: '«أنا زهقان من القعدة بالبيت»', answer: 'شاعر بالملل', options: ['شاعر بالملل', 'سعيد جداً', 'جائع', 'نعسان'], hint: 'حالة تصير لما ماكو شي تسويه.' },
    { word: 'قشطه', region: '🇪🇬 مصرية', example: '«نتقابل الساعة 8؟ — قشطة!»', answer: 'تمام / موافق', options: ['تمام / موافق', 'لأ أبداً', 'آسف', 'مستعجل'], hint: 'رد إيجابي وودود للموافقة.' },
    { word: 'فكّك', region: '🇪🇬 مصرية', example: '«فكّك من الكلام ده»', answer: 'اترك عنك / انسَ الموضوع', options: ['اترك عنك / انسَ الموضوع', 'اشرح أكثر', 'اكتبها', 'فكّ الباب'], hint: 'تقال لإنهاء نقاش ممل.' },
    { word: 'بصّ', region: '🇪🇬 مصرية', example: '«بصّ على الحاجة دي»', answer: 'انظر / طالع', options: ['انظر / طالع', 'اسمع', 'امشِ', 'ارجع'], hint: 'فعل يتعلق بالعين.' },
    { word: 'دوشة', region: '🇪🇬 مصرية', example: '«كفاية دوشة عايز أنام»', answer: 'ضجيج وإزعاج', options: ['ضجيج وإزعاج', 'ظلام', 'برد', 'تعب'], hint: 'أصوات كثيرة بنفس الوقت.' },
    { word: 'أوي', region: '🇪🇬 مصرية', example: '«الأكل طعمه حلو أوي»', answer: 'جداً', options: ['جداً', 'قليلاً', 'غريب', 'مالح'], hint: 'كلمة مصرية شهيرة للمبالغة.' },
    { word: 'فول', region: '🇪🇬 مصرية / عربية', example: '«العربية مفوّلة» (بالمعنى الدارج)', answer: 'ممتلئة للآخر', options: ['ممتلئة للآخر', 'معطّلة', 'قديمة', 'بطيئة'], hint: 'مأخوذة من كلمة إنجليزية معناها كامل.' },
    { word: 'شو بدك', region: '🇱🇧 شامية', example: '«أهلاً وسهلاً، شو بدك؟»', answer: 'ماذا تريد؟', options: ['ماذا تريد؟', 'أين بيتك؟', 'متى وصلت؟', 'شو اسمك؟'], hint: 'سؤال تسمعه بأي محل بالشام.' },
    { word: 'هلّق', region: '🇸🇾 شامية', example: '«بدي أطلع هلّق»', answer: 'الآن', options: ['الآن', 'بعدين', 'بكرة', 'مبارح'], hint: 'عكس «لاحقاً».' },
    { word: 'كتير', region: '🇸🇾 شامية', example: '«الفيلم حلو كتير»', answer: 'جداً / كثيراً', options: ['جداً / كثيراً', 'ممل', 'قصير', 'قديم'], hint: 'تشبه «وايد» بالخليج.' },
    { word: 'مروّق', region: '🇸🇾 شامية', example: '«اليوم هادي ومروّق عالآخر»', answer: 'هادي ورايق', options: ['هادي ورايق', 'غاضب', 'خائف', 'سريع'], hint: 'تصف حالة المزاج الصافي.' },
    { word: 'منيح', region: '🇱🇧 شامية', example: '«الحمد لله كلو منيح»', answer: 'جيد / بخير', options: ['جيد / بخير', 'صعب', 'كبير', 'ناقص'], hint: 'مرادفة لـ «خوش» و«زين».' },
    { word: 'دغري', region: '🇸🇾 شامية / عراقية', example: '«روح دغري وبعدها لف يمين»', answer: 'مباشرة للأمام', options: ['مباشرة للأمام', 'ارجع للخلف', 'وقف هنا', 'يميناً'], hint: 'أشهر كلمة بوصف الطرق!' },
    { word: 'زلمة', region: '🇯🇴 شامية / عراقية', example: '«والله إنه زلمة جدع»', answer: 'رجل شهم', options: ['رجل شهم', 'طفل صغير', 'غريب', 'مسافر'], hint: 'وصف احترام وشهامة.' },
    { word: 'طوشة', region: '🇯🇴 شامية / عراقية', example: '«صارت طوشة كبيرة بالشارع»', answer: 'شجار / خناقة', options: ['شجار / خناقة', 'حفلة', 'مباراة', 'زحمة سيارات'], hint: 'مشكلة وصوت عالي بين ناس.' },
    { word: 'هسه', region: '🇮🇶 عراقية', example: '«هسه أجيك، لا تروح»', answer: 'الآن / حالياً', options: ['الآن / حالياً', 'أمس', 'الأسبوع الجاي', 'الفجر'], hint: 'تقابل «هلّق» بالشامية.' },
    { word: 'ما يخالف', region: '🇮🇶 عراقية / خليجية', example: '«تأخرت شوي — ما يخالف حبيبي»', answer: 'لا بأس / عادي', options: ['لا بأس / عادي', 'أنا غاضب', 'ممنوع', 'تأخرت كثيراً'], hint: 'تعبير للتسامح واللطف.' }
  ];

  // Deterministic PRNG for Daily Challenge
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

  function pickQuestions(isDaily) {
    const arr = [...BANK];
    const rng = isDaily ? seededRandom(hashDate(window.SakalmaStore.todayStr())) : Math.random;
    for (let i = arr.length - 1; i > 0; i--) {
      const j = Math.floor(rng() * (i + 1));
      [arr[i], arr[j]] = [arr[j], arr[i]];
    }
    return arr.slice(0, ROUND_LEN).map(q => {
      const opts = [...q.options];
      for (let i = opts.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [opts[i], opts[j]] = [opts[j], opts[i]];
      }
      return { ...q, shuffledOptions: opts };
    });
  }

  const app = document.getElementById('dialectApp');
  const tabDaily = document.getElementById('tabDaily');
  const tabFree = document.getElementById('tabFree');

  const state = {
    mode: 'daily',
    questions: [],
    idx: 0,
    results: [], // true/false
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

  function renderResult(alreadyPlayedToday, earned = null) {
    const score = state.results.filter(Boolean).length;
    let emoji = '🏆';
    let title = 'خبير اللهجات العربية!';
    let sub = 'أنت موسوعة تمشي عالأرض — تعرف كل الزوايا!';
    if (score === 5) { emoji = '👑'; title = 'علامة كاملة! 5/5'; sub = 'مستحيل يضيع عليك أي حوار من بغداد للقاهرة لبيروت!'; }
    else if (score === 4) { emoji = '🌟'; title = 'أداء ناري! 4/5'; sub = 'ممتاز جداً! فرق سؤال واحد بس عن العلامة الكاملة.'; }
    else if (score === 3) { emoji = '😊'; title = 'شغل مرتب! 3/5'; sub = 'مستواك حلو… جولة ثانية وتجيب الفل مارك!'; }
    else { emoji = '😅'; title = `جبت ${score} من ${ROUND_LEN}`; sub = 'هسه عرفت الكلمات الجديدة! جرّب جولة ثانية وشارك أصحابك.'; }

    app.innerHTML = `
      <div class="result-card">
        <div class="result-emoji">${emoji}</div>
        <h2 class="result-title">${title}</h2>
        <p class="result-subtitle">${alreadyPlayedToday ? 'أكملت تحدي اليوم مسبقاً! تقدر تشارك نتيجتك أو تلعب بالوضع الحر.' : sub}</p>
        <div style="font-size:2rem;letter-spacing:6px;margin:10px 0 18px" aria-label="شبكة النتائج">${emojiGrid()}</div>
        ${earned !== null ? `<p style="font-weight:800;color:#7c5400;margin:0 0 14px">كسبت +${earned} نقطة سكلمى ⭐</p>` : ''}
        <div class="share-actions">
          <button class="btn btn-whatsapp" id="btnDialectWa" type="button">شارك على واتساب</button>
          <button class="btn btn-secondary" id="btnDialectCopy" type="button">نسخ النتيجة</button>
          <button class="btn btn-primary" id="btnDialectAgain" type="button">${state.mode === 'daily' ? 'العب حر الآن' : 'جولة جديدة'}</button>
        </div>
      </div>
    `;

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
