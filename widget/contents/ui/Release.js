// KDE joins multiple MPRIS artists with a comma. Spotify sometimes puts
// featured artists only in the title, or omits the credit on Odd Look.
function match(albums, record, artist, title, uri) {
    const album = record.trim().toLowerCase();
    const artists = artist.toLowerCase().split(/,\s*/);
    const guest = /[(\[](?:with|feat\.?|ft\.?)\s+[^)\]]*\bthe weeknd\b/i.test(title);
    const noise = artists.includes('the noise') && album.startsWith('the noise');
    if (!(artists.includes('the weeknd') || artists.includes('abel tesfaye') ||
          guest || noise || uri === 'spotify:track:3Q6mwJseOFYBJ10d5CXp4o')) return null;
    return albums.find(([name, , , aliases]) =>
        [name, ...aliases].some(prefix => album.startsWith(prefix.toLowerCase()))) || null;
}

function spotifyUri(text) {
    const link = text.trim().replace(/^https:\/\/open\.spotify\.com\/(?:intl-[a-z-]+\/)?/, 'spotify:')
        .split(/[?#]/)[0];
    const m = link.match(/^spotify:(track|album|playlist|artist|episode|show)[:\/]([A-Za-z0-9]{22})\/?$/);
    return m ? `spotify:${m[1]}:${m[2]}` : '';
}

function loadShelf(text) {
    try {
        const items = JSON.parse(text);
        return items.filter(item => typeof item?.uri === 'string' && spotifyUri(item.uri));
    } catch (error) { return []; }
}

function coverUrl(url) {
    return /^https:\/\/[\w.-]+\.(?:scdn\.co|spotifycdn\.com)\/[\w./-]+$/.test(url);
}

function currentPin(history, uri, title, artist) {
    return history.find(item => item.uri === uri) || {uri, title, sub: artist, art: ''};
}

function parseLyrics(text) {
    const lines = [];
    for (const line of text.split('\n')) {
        const match = line.match(/^\[(\d+):(\d+(?:\.\d+)?)\](.*)$/);
        if (match && (lines.length || match[3].trim())) {
            lines.push({time: (Number(match[1]) * 60 + Number(match[2])) * 1e6, text: match[3].trim()});
        }
    }
    return lines;
}
