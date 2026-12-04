const appDownloadLink = document.querySelector('[data-app-download]');

// iPads requesting desktop sites identify themselves as Macintosh.
const isAppleDevice = /iPhone|iPad|iPod|Macintosh/.test(navigator.userAgent);

appDownloadLink.href = isAppleDevice
  ? 'https://apps.apple.com/at/app/spotjar/id6803794730'
  : 'https://play.google.com/store/apps/details?id=com.spotjar.app';
