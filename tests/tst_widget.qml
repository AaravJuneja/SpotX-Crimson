import QtQuick
import QtTest
import "ui" as UI
import "ui/Assets.js" as Assets
import "ui/Release.js" as Release

Item {
    id: scene
    width: 624
    height: 272

    QtObject {
        id: fixture
        property color accent: "#ff354d"
        property color shade: "#650819"
        property string logo: "data:image/svg+xml," + encodeURIComponent(Assets.logo)
        property string title: "Example"
        property string artist: "Artist"
        property string album: "Record"
        property string uri: "spotify:track:3Q6mwJseOFYBJ10d5CXp4o"
        property string art: ""
        property bool playing: false
        property bool canSeek: true
        property real position: 0
        property real duration: 100000000
        property var lyrics: []
        property var player: ({canPlay: true, canGoPrevious: true, canGoNext: true})
        property var shelf: Array.from({length: 7}, (_, i) => ({title: "Item " + i, uri: "item" + i}))
        property string pendingUri: ""
        function pinned(uri) { return false; }
        function seek(time) { position = time; }
        function openLink(uri) { pendingUri = uri; }
    }
    UI.PlayerCard { id: card; session: fixture }
    UI.Shelf { id: shelf; session: fixture; visible: !card.visible }

    TestCase {
        name: "CrimsonWidget"
        when: windowShown

        function test_releases() {
            verify(Assets.logo.includes("SpotX Crimson"));
            verify(Assets.albums.length >= 39);
            for (const [name, color, , aliases] of Assets.albums) {
                for (const label of [name, ...aliases]) {
                    compare(Release.match(Assets.albums, label, "The Weeknd", "", "")[1], color);
                    compare(Release.match(Assets.albums, label, "Another artist", "", ""), null);
                }
            }
            compare(Release.match(Assets.albums, "The Noise", "The Noise", "", "")[0], "The Noise");
            compare(Release.match(Assets.albums, "HEROES & VILLAINS", "Metro Boomin",
                                  "Creepin’ (with The Weeknd & 21 Savage)", "")[0], "HEROES & VILLAINS");
            compare(Release.match(Assets.albums, "Odd Look", "Kavinsky", "", fixture.uri)[0], "Odd Look");
        }
        function test_links() {
            compare(Release.spotifyUri("https://open.spotify.com/intl-fr/track/3Q6mwJseOFYBJ10d5CXp4o?si=x"), fixture.uri);
            compare(Release.spotifyUri(fixture.uri), fixture.uri);
            compare(Release.spotifyUri("https://example.org/track/3Q6mwJseOFYBJ10d5CXp4o"), "");
            compare(Release.spotifyUri("spotify:album:invalid"), "");
            verify(Release.coverUrl("https://image-cdn-fa.spotifycdn.com/image/cover"));
            verify(Release.coverUrl("https://i.scdn.co/image/cover"));
            verify(!Release.coverUrl("https://i.scdn.co.example.org/image/cover"));
            verify(!Release.coverUrl("https://i.scdn.co/image/cover;"));
        }
        function test_pinAfterClear() {
            const pin = Release.currentPin([], fixture.uri, "Example", "Artist");
            const saved = Release.loadShelf(JSON.stringify([null, {}, pin]));
            compare(saved.length, 1);
            compare(saved[0].uri, fixture.uri);
            compare(saved[0].title, "Example");
        }
        function test_card() {
            fixture.lyrics = Release.parseLyrics("[00:00.00]\n[00:10.50]First\n[00:20.00]Second");
            compare(fixture.lyrics.length, 2);
            tryVerify(() => card.height > 250);
            verify(waitForRendering(card));
            mouseClick(card, 40, 52);
            compare(fixture.position, 0);
            mouseClick(card, 40, 85);
            compare(fixture.position, 10500000);
            mouseClick(card, 389, card.height - 64);
            compare(fixture.position, 50000000);
            fixture.lyrics = [];
            tryCompare(card, "height", 170);
        }
        function test_shelf() {
            card.visible = false;
            scene.width = 328;
            scene.height = 156;
            tryCompare(shelf, "width", 328);
            verify(waitForRendering(shelf));
            verify(shelf.height <= scene.height);
            mouseClick(shelf, 288, 70);
            compare(fixture.pendingUri, "item6");
        }
    }
}
