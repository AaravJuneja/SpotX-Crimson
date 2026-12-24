// Run the actual script embedded in the fixture, with no client or network.
const assert = require('node:assert/strict');
const vm = require('node:vm');
const {readFileSync} = require('node:fs');
const script = readFileSync(0, 'utf8');
const albums = require('../albums.json');
const properties = new Map();
const root = {
  dataset: {}, style: {setProperty: (key, value) => properties.set(key, value),
    removeProperty: key => properties.delete(key)},
  toggleAttribute(key, value) { this[key] = value; },
  hasAttribute(key) { return !!this[key]; },
};
const item = {};
const cover = {};
const title = {__reactProps$test: {children: {props: {item}}}, querySelector: () => null};
const player = {isConnected: true, parentElement: root,
  querySelector: sel => sel.includes('context-item-info-title') ? title : sel.includes('cover-art-image') ? cover : null};
const progress = {value: '0'};
const main = {};
const button = {matches: () => button.pressed};
let line, changed, flush, lyricsChanged, controlsChanged, scroll, fullscreenChanged, frame;
const viewport = {
  scrollTop: 900,
  scrollTo({top}) { this.scrollTop = top; },
  addEventListener(type, fn) { if (type === 'scroll') scroll = fn; },
  removeEventListener(type, fn) { if (type === 'scroll' && scroll === fn) scroll = null; },
};
const document = {
  documentElement: root, getElementById: () => main, addEventListener() {},
  querySelectorAll: () => line ? [line] : [],
  querySelector(sel) {
    if (sel.includes('now-playing-widget')) return player;
    if (sel.includes('lyrics-button')) return button;
    if (sel.includes('lyrics-line')) return line;
    if (sel.includes('playback-progressbar')) return progress;
    return null;
  },
};
class MutationObserver {
  constructor(fn) { this.fn = fn; }
  observe(target) {
    if (target === player) changed = this.fn;
    if (target === main) lyricsChanged = this.fn;
    if (target === button) controlsChanged = this.fn;
  }
  disconnect() {}
}
const window = {addEventListener(type, fn) { if (type === 'fullscreenchange') fullscreenChanged = fn; }};
vm.runInNewContext(script, {document, window, navigator: {},
  requestAnimationFrame(fn) { frame = fn; }, cancelAnimationFrame() {},
  getComputedStyle: () => ({viewTimelineName: '--scroll-to-viewport-button-anim'}),
  MutationObserver, setTimeout(fn) { flush = fn; }, clearTimeout() {}});

function play(album, artists, expected) {
  item.album = {name: album};
  item.artists = artists.map(name => ({name}));
  changed();
  flush();
  assert.equal(root.dataset.spotxAlbum, expected?.[0] || '', album);
  assert.equal(properties.get('--crimson'), expected?.[1] || '#ff354d');
  assert.equal(properties.get('--crimson-header'), expected?.[2] || '#650819');
}
for (const entry of albums) {
  const [name, , , singles] = entry;
  const artists = [name === 'The Noise' ? name : 'The Weeknd'];
  play(name, artists, entry);
  const deluxe = `${name} (Deluxe)`;
  play(deluxe, artists, albums.find(a => a[0] === deluxe) || entry);
  for (const single of singles) play(single, ['Guest', 'The Weeknd'], entry);
}
play('Dawn FM (Alternate World)', ['Abel Tesfaye'], albums.find(a => a[0] === 'Dawn FM'));
play('Unknown', ['Guest', 'The Weeknd']);
assert.equal(root['data-spotx-xo'], true);
play('Thursday', ['Another artist']);
assert.equal(root['data-spotx-xo'], false);
play('The Noise', ['Another artist']);
assert.ok(properties.get('--crimson-logo').includes('%3Csvg'));

// The cover can finish loading or change while the release stays the same.
root['data-spotx-cinema'] = true;
const dawn = albums.find(a => a[0] === 'Dawn FM');
cover.currentSrc = 'https://i.scdn.co/image/ab67616d00001e024ab2520c2c77a1d66b9ee21d';
play('Dawn FM', ['The Weeknd'], dawn);
assert.equal(root['data-spotx-art'], false);
Object.assign(cover, {complete: true, naturalWidth: 300});
play('Dawn FM', ['The Weeknd'], dawn);
assert.ok(properties.get('--crimson-art').includes(cover.currentSrc));
play('Dawn FM', ['Someone Else']);
assert.equal(root['data-spotx-art'], false);
play('Dawn FM', ['The Weeknd'], dawn);
assert.equal(root['data-spotx-art'], true);
cover.currentSrc = 'https://i.scdn.co/image/ab67616d00001e02c4fee55d7b51479627c31f89';
play('Dawn FM', ['The Weeknd'], dawn);
assert.equal(properties.has('--crimson-art'), false);
play('HEROES & VILLAINS', ['Metro Boomin', 'The Weeknd', '21 Savage'], albums.find(a => a[0] === 'HEROES & VILLAINS'));
assert.equal(root['data-spotx-art'], false);
play('HEROES & VILLAINS', ['Metro Boomin']);
assert.equal(root['data-spotx-xo'], false);
root['data-spotx-cinema'] = false;

function mountLyrics(start) {
  const rows = [{props: {text: '', start: 0}}, {props: {text: '♪', start: 1}}, {props: {text: 'First', start}}];
  line = {closest: () => viewport, parentElement: {__reactProps$test: {children: [[], null, rows]}}};
  line.scrollIntoView = ({block}) => { line.scrolled = block; };
  lyricsChanged();
}
button.pressed = true;
controlsChanged();
mountLyrics(10740);
assert.equal(viewport.scrollTop, 0);
viewport.scrollTop = 680;
fullscreenChanged();
frame();
assert.equal(viewport.scrollTop, 0, 'fullscreen exit during intro');
assert.equal(line.scrolled, undefined);
progress.value = '10000';
viewport.scrollTop = 320;
scroll();
assert.equal(viewport.scrollTop, 0);
progress.value = '10740';
lyricsChanged();
assert.equal(scroll, null);
fullscreenChanged();
frame();
assert.equal(line.scrolled, 'center', 'fullscreen exit once the first line is active');
viewport.scrollTop = 700;
progress.value = '62000';
lyricsChanged();
assert.equal(viewport.scrollTop, 700, 'interlude and manual scrolling');
progress.value = '0';
lyricsChanged();
assert.equal(viewport.scrollTop, 0, 'replay');
viewport.scrollTop = 500;
mountLyrics(4300);
assert.equal(viewport.scrollTop, 0, 'same album, new lyrics');
viewport.scrollTop = 250;
mountLyrics(undefined);
assert.equal(viewport.scrollTop, 250, 'untimed lyrics');
assert.equal(scroll, null);
