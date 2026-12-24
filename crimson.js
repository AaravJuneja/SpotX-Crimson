// SpotX Crimson: use only the track in the player, never the page being viewed.
;(() => {
  // spotx.sh embeds the same album data and logo used by the Flatpak launcher.
  const palettes = __SPOTX_ALBUMS__;
  const weeknd = '1Xyo4u8uXC1ZmMpatF05PJ';
  const noise = '3rRGLapy3k04uXKVPyoRVY';
  const root = document.documentElement;
  const logo = decodeURIComponent('__SPOTX_ICON__');
  const widget = '[data-testid="now-playing-widget"]';
  if (logo.startsWith('<svg')) {
    const mask = logo.replace(/#0b0306/g, 'black').replace(/#[0-9a-f]{6}/g, 'white');
    root.style.setProperty('--crimson-logo', `url("data:image/svg+xml,${encodeURIComponent(mask)}")`);
  }

  function currentRelease(player) {
    const title = player?.querySelector('[data-testid="context-item-info-title"]');
    if (!title) return {};
    // Spotify stores the current album on the title component even for local
    // tracks. The public links remain usable if the component changes shape.
    const props = Object.keys(title).find(key => key.startsWith('__reactProps$'));
    const item = title[props]?.children?.props?.item;
    const album = item?.album?.name || navigator.mediaSession?.metadata?.album || '';
    const id = title.querySelector('a')?.getAttribute('href')?.split('/album/')[1]?.split('?')[0];
    const xo = !!player.querySelector(`[href="/artist/${weeknd}"]`) ||
      item?.artists?.some(a => a.uri === `spotify:artist:${weeknd}` || /^(the weeknd|abel tesfaye)$/i.test(a.name));
    if (id === noise || (/^the noise\b/i.test(album) && item?.artists?.some(a => /^the noise$/i.test(a.name)))) {
      return {xo: true, palette: palettes.find(([name]) => name === 'The Noise')};
    }
    if (!xo) return {};
    const label = album.toLowerCase().trim();
    let palette = palettes.find(([name, , , singles]) =>
      [name, ...singles].some(prefix => label.startsWith(prefix.toLowerCase())));
    if (!palette && id === '2nLOHgzXzwFEpl62zAgCEC') palette = palettes.find(([name]) => name === 'Dawn FM');
    return {xo, palette};
  }

  let previous;
  function update() {
    bindLyrics();
    const {xo, palette} = currentRelease(player);
    if (root.hasAttribute(cinema)) updateBackdrop(palette);
    const [release, accent, shade] = palette || ['', '#ff354d', '#650819'];
    const key = release || (xo ? 'xo' : 'default');
    if (key === previous) return;
    previous = key;
    root.toggleAttribute('data-spotx-xo', !!xo);
    root.dataset.spotxAlbum = release;
    root.style.setProperty('--crimson', accent);
    root.style.setProperty('--crimson-header', shade);
    const filter = `<svg xmlns="http://www.w3.org/2000/svg"><filter id="eq"><feFlood flood-color="${accent}"/><feComposite in2="SourceAlpha" operator="in"/></filter></svg>`;
    root.style.setProperty('--crimson-eq', `url("data:image/svg+xml,${encodeURIComponent(filter)}#eq")`);
  }

  // The widget can be replaced wholesale when switching device or media type.
  let player, pending;
  function queueUpdate() {
    clearTimeout(pending);
    pending = setTimeout(update, 110);
  }
  const trackChanges = new MutationObserver(queueUpdate);
  function bindPlayer() {
    if (player?.isConnected) return;
    const next = document.querySelector(widget);
    if (player === next) return;
    player = next;
    trackChanges.disconnect();
    mounts.disconnect();
    if (player) {
      trackChanges.observe(player, {childList: true, subtree: true, characterData: true,
        attributes: true, attributeFilter: ['href', 'src', 'aria-label']});
      // Ignore list scrolling, lyrics updates and all other unrelated subtrees.
      for (let p = player.parentElement; p; p = p.parentElement) mounts.observe(p, {childList: true});
    } else {
      mounts.observe(root, {childList: true, subtree: true});
    }
    queueUpdate();
  }
  const mounts = new MutationObserver(bindPlayer);
  bindPlayer();

  // Keep Spotify's native lyrics mounted so time sync, translations and
  // click-to-seek continue to work, including after a track change.
  const lyrics = '[data-testid="lyrics-button"][aria-pressed="true"]';
  const fullscreen = '[data-testid="fullscreen-mode-button"]';
  const cinema = 'data-spotx-cinema';
  let idle, exitButton, syncFrame;
  let introViewport, firstLine, firstStart;

  function pinIntro() {
    const line = document.querySelector('#main-view [data-testid="lyrics-line"]');
    const viewport = line?.closest('[data-overlayscrollbars-viewport]');
    if (line !== firstLine) {
      firstLine = line;
      // Spotify prepends empty timing rows. Only the first visible lyric ends
      // the intro. An empty active line later in the song is an interlude.
      const list = line?.parentElement;
      const props = list && Object.keys(list).find(key => key.startsWith('__reactProps$'));
      const rows = list?.[props]?.children;
      firstStart = Array.isArray(rows) ? rows.flat().find(row => /[^\s♪♫]/.test(row?.props?.text || ''))?.props.start : undefined;
    }
    const progress = viewport && document.querySelector('[data-testid="playback-progressbar"] input');
    const intro = progress && Number(progress.value) < firstStart;
    const next = intro ? viewport : null;
    if (next !== introViewport) {
      introViewport?.removeEventListener('scroll', pinIntro);
      introViewport = next;
      introViewport?.addEventListener('scroll', pinIntro, {passive: true});
    }
    if (introViewport?.scrollTop) introViewport.scrollTo({top: 0, behavior: 'instant'});
    return !!introViewport;
  }

  // Watch lyric mounts and replays independently of album changes. No timers
  // or scroll handlers run during the rest of the song.
  const lyricChanges = new MutationObserver(pinIntro);
  const lyricControls = new MutationObserver(bindLyrics);
  function bindLyrics() {
    lyricChanges.disconnect();
    lyricControls.disconnect();
    const button = document.querySelector('[data-testid="lyrics-button"]');
    if (button) lyricControls.observe(button, {attributes: true, attributeFilter: ['aria-pressed']});
    if (button?.matches(lyrics)) {
      const main = document.getElementById('main-view');
      if (main) lyricChanges.observe(main, {childList: true, subtree: true});
      const progress = document.querySelector('[data-testid="playback-position"]');
      if (progress) lyricChanges.observe(progress, {childList: true, characterData: true, subtree: true});
      pinIntro();
    } else {
      introViewport?.removeEventListener('scroll', pinIntro);
      introViewport = firstLine = null;
    }
  }

  // Reflow changes line heights. Center the current lyric after the layout
  // settles, without clicking a lyric (which would seek or resume playback).
  function syncLyrics() {
    cancelAnimationFrame(syncFrame);
    syncFrame = requestAnimationFrame(() => {
      if (pinIntro()) return;
      const lines = document.querySelectorAll('#main-view [data-testid="lyrics-line"]');
      for (const line of lines) {
        if (getComputedStyle(line).viewTimelineName === '--scroll-to-viewport-button-anim') {
          line.scrollIntoView({block: 'center', inline: 'nearest', behavior: 'instant'});
          break;
        }
      }
    });
  }
  // The native fullscreen layout otherwise sends clicks to the hidden sidebar.
  const keepLyricsActive = new MutationObserver(([{target}]) => {
    if (target.inert) target.inert = false;
  });
  // Spotify image IDs share the same suffix across resolutions. Frame only
  // reviewed covers, since a single and its parent album can share a palette.
  // Each crop is a CSS background position and size inside a square mask.
  const crops = new Map([
    ['8863bc11d2aa12b54f5aeb36', '50% 64% / 120%'], // After Hours
    ['ef017e899c0547766997d874', '50% 64% / 120%'], // After Hours (Deluxe)
    ['4718e2b124f79258be7bc452', '50% 90% / 140%'], // Starboy
    ['8ad8f5243d6534e03b656c8b', '50% 90% / 140%'], // Starboy (Deluxe)
    ['4ab2520c2c77a1d66b9ee21d', '36% 85% / 128%'], // Dawn FM
    ['ade87e5f9c3764f0a1e5df64', '36% 85% / 128%'], // Alternate World
    ['1f6a2a40bb692936879db730', '75% 88% / 134%'], // My Dear Melancholy,
    ['e4860d5331509e2c9ee4de10', '52% 78% / 200%'], // Kiss Land
    ['de79f330bc297af3fae736da', '50% 100% / 114%'], // Hurry Up Tomorrow
    ['4147ff27d1dcf18a4b5ac361', '50% 100% / 114%'], // Wake Me Up
    ['990bd71445be2daa6c116b06', '50% 100% / 114%'], // Open Hearts
    ['4a09a9cca3cfaa281affb95b', '50% 100% / 114%'], // Enjoy The Show
    ['12a76d1b13ef07188f7dfbc9', '23% 86% / 148%'], // The Highlights
    ['c87bfeef81a210ddb7f717b5', '23% 86% / 148%'], // The Highlights (Deluxe)
  ]);
  function updateBackdrop(release) {
    const cover = player?.querySelector('[data-testid="cover-art-image"]');
    const src = cover?.currentSrc || cover?.src;
    const id = src?.match(/\/image\/ab67616d[0-9a-f]{8}([0-9a-f]{24})$/)?.[1];
    const crop = release && cover?.complete && cover.naturalWidth && crops.get(id);
    root.toggleAttribute('data-spotx-art', !!crop);
    if (crop) root.style.setProperty('--crimson-art', `url(${JSON.stringify(src)}) ${crop} no-repeat`);
    else root.style.removeProperty('--crimson-art');
  }
  function coverLoaded(event) {
    if (event.target === player?.querySelector('[data-testid="cover-art-image"]')) queueUpdate();
  }
  function reveal() {
    root.removeAttribute('data-spotx-idle');
    clearTimeout(idle);
    idle = setTimeout(() => root.setAttribute('data-spotx-idle', ''), 2800);
  }
  function closeCinema() {
    if (!root.hasAttribute(cinema)) return;
    keepLyricsActive.disconnect();
    clearTimeout(idle);
    root.removeAttribute(cinema);
    root.removeAttribute('data-spotx-idle');
    document.removeEventListener('load', coverLoaded, true);
    root.removeAttribute('data-spotx-art');
    root.style.removeProperty('--crimson-art');
    exitButton.remove();
    document.removeEventListener('pointermove', reveal);
    document.removeEventListener('focusin', reveal);
    if (document.fullscreenElement === root) document.exitFullscreen();
    syncLyrics();
    if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
      document.getElementById('main-view')?.animate([{opacity: .35}, {opacity: 1}], {duration: 280, easing: 'ease-out'});
    }
  }
  function openCinema() {
    const main = document.getElementById('main-view');
    if (!main) return;
    keepLyricsActive.observe(main, {attributes: true, attributeFilter: ['inert']});
    main.inert = false;
    root.setAttribute(cinema, '');
    syncLyrics();
    document.addEventListener('load', coverLoaded, true);
    updateBackdrop(currentRelease(player).palette);
    exitButton = document.createElement('button');
    exitButton.id = 'spotx-exit';
    exitButton.title = 'Exit fullscreen lyrics (Esc)';
    exitButton.setAttribute('aria-label', exitButton.title);
    exitButton.textContent = '×';
    exitButton.onclick = closeCinema;
    document.body.append(exitButton);
    document.addEventListener('pointermove', reveal);
    document.addEventListener('focusin', reveal);
    reveal();
    // Hosts without the Fullscreen API still get the window-filling layout.
    if (document.fullscreenEnabled) root.requestFullscreen().catch(() => {});
  }
  window.addEventListener('fullscreenchange', event => {
    if (!root.hasAttribute(cinema)) {
      if (!document.fullscreenElement && document.querySelector(lyrics)) syncLyrics();
      return;
    }
    // Spotify otherwise expands Now Playing over Lyrics and leaves it open on exit.
    if (document.fullscreenElement === root) {
      event.stopImmediatePropagation();
      syncLyrics();
    }
    else closeCinema();
  }, true);
  document.addEventListener('keydown', event => {
    const shortcut = (event.ctrlKey || event.metaKey) && event.altKey && event.code === 'KeyL';
    if (shortcut && !event.repeat && !event.target.closest('input, textarea, [contenteditable=true]')) {
      const button = document.querySelector('[data-testid="lyrics-button"]');
      if (!button || button.disabled) return;
      event.preventDefault();
      if (root.hasAttribute(cinema)) closeCinema();
      else {
        if (!button.matches(lyrics)) button.click();
        openCinema();
      }
    } else if (root.hasAttribute(cinema) && event.key === 'Escape') {
      event.stopPropagation();
      closeCinema();
    }
  }, true);
  document.addEventListener('click', event => {
    if (event.target.closest(fullscreen) && (root.hasAttribute(cinema) || document.querySelector(lyrics))) {
      event.stopPropagation();
      if (root.hasAttribute(cinema)) closeCinema();
      else openCinema();
    } else if (root.hasAttribute(cinema) && event.target.closest(`${lyrics}, a[href]`)) {
      closeCinema();
    }
  }, true);
})();
