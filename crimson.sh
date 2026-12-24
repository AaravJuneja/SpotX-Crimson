# shellcheck shell=bash
# Sourced by spotx.sh. Check before upstream patches can create a missing stylesheet.
crimson_check_stylesheet() {
  if [[ "${crimsonTheme}" && ! -s "${xpuiCss}" ]]; then
    printf 'Warning: %s is missing or empty. Skipping the Crimson theme.\n' "${xpuiCss##*/}" >&2
    crimsonTheme=''
  fi
}

# On Wayland Spotify sends its own window icon to the compositor at startup.
# Replace the file atomically so a Flatpak hard link never changes in place.
sync_window_icon() {
  local base="${targetAppPath:-${appPath}}" src="${crimsonDir}/assets/crimson-512.png" tmp
  local png="${base}/icons/spotify-linux-512.png"
  local backup="${png}.spotx-bak"
  [[ -d "${base}/icons" && ! -L "${base}/icons" ]] || return 0
  client_check_paths "${base}" "${png}" "${backup}" || return 1
  if [[ "${uninstallSpotx}" || -z "${crimsonTheme}" ]]; then
    [[ -f "${backup}" ]] || return 0
    sudo_run mv -f -- "${backup}" "${png}"
    return
  fi
  [[ -f "${png}" && -f "${src}" ]] || return 0
  cmp -s "${src}" "${png}" && return 0
  if [[ ! -e "${backup}" ]]; then
    protected_prepare_file "${png}" "${backup}" "${png}" tmp || return 1
    sudo_run mv -f -- "${tmp}" "${backup}" || { protected_remove_files "${tmp}"; return 1; }
  fi
  protected_prepare_file "${src}" "${png}" "${png}" tmp || return 1
  sudo_run mv -f -- "${tmp}" "${png}" || { protected_remove_files "${tmp}"; return 1; }
}

sync_flatpak_icon() {
  [[ "${flatpakClient}" && -z "${SPOTX_BUILD_MODE}" ]] || return 0
  sync_window_icon || printf 'Warning: Could not update the Spotify window icon.\n' >&2
  local data="${XDG_DATA_HOME:-${HOME}/.local/share}" deployment sourceIcon entry icon tmp
  entry="${data}/applications/com.spotify.Client.desktop"
  icon="${data}/icons/hicolor/scalable/apps/spotx-crimson.svg"
  local helper="${data}/spotx-crimson" launcher=''
  sourceIcon="${crimsonDir}/crimson.svg"

  # Keep the Flatpak desktop ID for pinned launchers. Never replace a user's
  # launcher or change the icons in their installed icon theme.
  if [[ -L "${entry}" || -L "${icon}" || ( ! -e "${entry}" && -e "${icon}" ) ]] ||
     { [[ -e "${entry}" ]] && ! grep -qxF 'X-SpotX-Crimson=true' "${entry}"; }; then
    printf 'Keeping existing custom Spotify launcher.\n'
    return 0
  fi
  if [[ "${uninstallSpotx}" || -z "${crimsonTheme}" ]]; then
    [[ -f "${entry}" ]] || return 0
    rm -- "${entry}" || return 1
    if cmp -s "${icon}" "${sourceIcon}"; then rm -- "${icon}" || return 1; fi
    if [[ ! -L "${helper}" && -f "${helper}/crimson-launch.py" ]]; then
      rm -f -- "${helper}/crimson-launch.py" "${helper}/albums.json" "${helper}/watch.lock" "${helper}"/icon-??????-??????.svg
      rmdir "${helper}" 2>/dev/null || true
    fi
  else
    [[ -f "${sourceIcon}" ]] || { printf 'Skipping launcher icon: crimson.svg is missing.\n'; return 0; }
    deployment=$(flatpak info --show-location com.spotify.Client) || return 1
    local exported="${deployment}/export/share/applications/com.spotify.Client.desktop"
    grep -qxF 'Icon=com.spotify.Client' "${exported}" || return 1
    mkdir -p "${entry%/*}" || return 1
    if [[ "${XDG_CURRENT_DESKTOP}" == *KDE* && -f "${crimsonDir}/crimson-launch.py" &&
          -f "${crimsonDir}/albums.json" && ! -L "${helper}" && "${helper}" =~ ^[a-zA-Z0-9_./\ -]+$ ]] &&
       /usr/bin/python3 -c 'from gi.repository import Gio, GLib' 2>/dev/null; then
      install -Dm644 "${crimsonDir}/crimson-launch.py" "${helper}/crimson-launch.py" &&
        install -m644 "${crimsonDir}/albums.json" "${helper}/albums.json" || return 1
      launcher="/usr/bin/python3 \"${helper}/crimson-launch.py\" "
    fi
    tmp=$(mktemp "${entry}.XXXXXXXX") || return 1
    sed -e 's/^Icon=com\.spotify\.Client$/Icon=spotx-crimson\nX-SpotX-Crimson=true/' \
      -e "s|^Exec=/|Exec=${launcher}/|" "${exported}" > "${tmp}" &&
      install -Dm644 "${sourceIcon}" "${icon}" && mv -f -- "${tmp}" "${entry}" || {
      rm -f -- "${tmp}"
      return 1
    }
    printf '✔ Installed Crimson launcher icon\n'
  fi
  if command -v kbuildsycoca6 >/dev/null; then kbuildsycoca6; fi
}

apply_crimson_theme() {
  # The hidden filters normally provide space above the shortcuts.
  if [[ "${hideNonMusic}" ]] && (($(ver "${clientVer}") >= $(ver "1.2.45.451"))); then
    append_css '\n%s' 'main [data-testid="home-page"] { padding-top: 24px; }'
  fi

  # Rebind the Encore palette in lazy bundles as well as the main stylesheet.
  # Preserve opacity on translucent controls and leave artwork alone.
  perl -pi -Mwarnings=FATAL,inplace,io -e '
    BEGIN {
      %palette = qw(
        1ed760 ff354d   1db954 f52342   1abc54 e71b38   3be477 ff586b
        1fdf64 ff586b   21df65 ff586b   19e68c ff354d   0e804e a60b26
        127e38 b40e2b   169f47 ce1634   107434 970c24   159542 c61330
        073116 380710   093c1b 490912   0d5928 650e1c   96f0b6 ffb7bd
        0a4620 570c19   60e890 ff8996   0e642d 810b21   12833a aa1129
        121212 090809   181818 120f10   1f1f1f 1b1618   282828 251e20
        2a2a2a 322327   292929 35262a
      );
    }
    sub recolor {
      my ($rgb, $alpha) = @_;
      my $color = $palette{lc $rgb} // return "#$rgb$alpha";
      return "#$color$alpha" if $rgb =~ /^(?:121212|181818|1f1f1f|282828|2a2a2a|292929)$/i;
      my $token = $color eq "ff354d" ? "var(--crimson)" :
        $color =~ /^(ff586b|ff8996|ffb7bd)$/ ? "var(--crimson-light)" :
        $color =~ /^(f52342|e71b38)$/ ? "var(--crimson-press)" : "var(--crimson-header)";
      return $alpha ? sprintf("color-mix(in srgb, %s %.3f%%, transparent)", $token, hex($alpha)*100/255) : $token;
    }
    s{(?<=[(:,\s])#([a-f0-9]{6})((?:[a-f0-9]{2})?)\b}{recolor($1,$2)}ige;
    # The native active line has a view timeline. Its class changes between builds.
    s/(view-timeline:\s*--scroll-to-viewport-button-anim\b)/--crimson-focus:crimson-focus;$1/g;
  ' "${xpuiDir}"/*.css || patch_failed 'Crimson palette'

  append_css '\n'
  cat "${crimsonDir}/crimson.css" >> "${xpuiCss}" || patch_failed 'Crimson stylesheet'
  if [[ -f "${crimsonDir}/crimson.js" && -f "${crimsonDir}/albums.json" ]]; then
    {
      printf '\n' && perl -MJSON::PP -0777 -e '
        my ($dir) = @ARGV;
        sub read_file { open my $f, "<", shift or die $!; return scalar <$f>; }
        my $script = read_file("$dir/crimson.js");
        my $albums = encode_json(decode_json(read_file("$dir/albums.json")));
        my $svg = -f "$dir/crimson.svg" ? read_file("$dir/crimson.svg") : "";
        $svg =~ s/([^A-Za-z0-9])/sprintf("%%%02X",ord($1))/ge;
        $script =~ s/__SPOTX_ICON__/$svg/;
        $script =~ s/__SPOTX_ALBUMS__/$albums/;
        print $script or die $!;
      ' "${crimsonDir}"
    } >> "${xpuiJs}" || patch_failed 'Crimson album accents'
  else
    printf 'Warning: Keep crimson.js and albums.json beside spotx.sh for album accents.\n' >&2
  fi
  printf '✔ Applied Crimson theme\n'
}
