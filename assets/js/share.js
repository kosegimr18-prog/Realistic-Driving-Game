/* سكلمى — Viral Sharing Helper (Native Share + WhatsApp + Toast Copy) */
(function (window) {
  function showToast(message) {
    let toast = document.querySelector('.toast');
    if (!toast) {
      toast = document.createElement('div');
      toast.className = 'toast';
      toast.setAttribute('role', 'status');
      document.body.appendChild(toast);
    }
    toast.textContent = message;
    toast.classList.add('show');
    clearTimeout(toast._t);
    toast._t = setTimeout(() => toast.classList.remove('show'), 2500);
  }

  function getHubUrl() {
    try {
      const url = new URL(window.location.href);
      url.hash = '';
      url.search = '';
      return url.href;
    } catch {
      return window.location.href;
    }
  }

  function shareText(text, title = 'سكلمى — ألعاب عربية على السريع') {
    const full = `${text}\n\nالعبها هنا مجاناً:\n${getHubUrl()}`;
    if (navigator.share) {
      navigator.share({ title, text: full }).catch(() => {
        copy(full);
      });
    } else {
      copy(full);
    }
  }

  function shareWhatsApp(text) {
    const full = `${text}\n\nالعبها هنا مجاناً:\n${getHubUrl()}`;
    const url = `https://wa.me/?text=${encodeURIComponent(full)}`;
    window.open(url, '_blank', 'noopener,noreferrer');
  }

  function copy(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(text)
        .then(() => showToast('✅ تم نسخ النتيجة! الصقها وشاركها'))
        .catch(() => fallbackCopy(text));
    } else {
      fallbackCopy(text);
    }
  }

  function fallbackCopy(text) {
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand('copy');
      showToast('✅ تم نسخ النتيجة!');
    } catch {
      showToast('انسخ النص يدوياً للمشاركة');
    }
    document.body.removeChild(ta);
  }

  window.SakalmaShare = {
    shareText,
    shareWhatsApp,
    copy,
    showToast
  };
})(window);
