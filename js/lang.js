(function () {
  const key = 'spotjar-lang';
  const switcher = document.querySelector('.site-footer .language-switch');
  if (!switcher) return;

  let storedLanguage;
  try {
    storedLanguage = localStorage.getItem(key);
  } catch {
    // Keep both footer links usable if the browser blocks storage.
    return;
  }

  switcher.addEventListener('click', function (event) {
    const link = event.target.closest('a[hreflang]');
    if (!link) return;
    try { localStorage.setItem(key, link.hreflang); } catch {}
  });

  // English is the default entry point. German URLs also work as direct links.
  if (document.documentElement.lang !== 'en') return;

  const browserLanguages = navigator.languages?.length ? navigator.languages : [navigator.language];
  const browserLanguage = browserLanguages
    .map(language => language.toLowerCase().split('-')[0])
    .find(language => language === 'en' || language === 'de');
  const preferredLanguage = storedLanguage === 'en' || storedLanguage === 'de' ? storedLanguage : browserLanguage;
  if (preferredLanguage !== 'de') return;

  const germanPage = new URL(switcher.querySelector('a[hreflang="de"]').href);
  germanPage.search = location.search;
  germanPage.hash = location.hash;
  location.replace(germanPage.href);
})();
