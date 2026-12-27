#!/bin/bash
# Puts the newest whole Yuki on this Mac. Double-click it. It is only needed once: later ones come from inside Yuki. Your tasks and notes are not touched.
# Every file is checked against Yuki's own signature before it is used.
FROM=https://raw.githubusercontent.com/dags170291/yuki-updates/main; APP=/Applications/Yuki.app; W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
stop() { echo; echo "$1"; exit 1; }; echo "Fetching Yuki. This takes a minute or two."
curl -fsS "$FROM/latest.json" -o "$W/l.json" || stop "Could not reach the update page. Check that you are online."
get() { plutil -extract "$1" raw -o - "$W/l.json"; }; V="$(get app.v)" || stop "The update page could not be read."
names() { local n i o=; n="$(get "app.mac.$1")"; for ((i = 0; i < n; i++)); do o="$o,$(get "app.mac.$1.$i.file"):$(get "app.mac.$1.$i.size"):$(get "app.mac.$1.$i.sha256")"; done; echo "${o#,}"; }
A="$(names files)"; B="$(names engineFiles)"; printf '%s' "yuki-app|mac|$V|$(get app.mac.engine)|$A|$B" > "$W/line"; get app.mac.sig | base64 -D > "$W/sig"
printf -- '-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEESilJykD5DVjfod3OtnHqUnRRSq79d/IAW1f+gRyripxdZuqMa3I5dEx1BycZdIxpI7zltvVCy1+6KpoVxLT0A==\n-----END PUBLIC KEY-----\n' > "$W/key"
openssl dgst -sha256 -verify "$W/key" -signature "$W/sig" "$W/line" > /dev/null || stop "The signature does not fit, so nothing was changed."
mkdir -p "$W/Yuki.app"; for set in "$A" "$B"; do : > "$W/pack"; IFS=, read -ra L <<< "$set"; for x in "${L[@]}"; do IFS=: read -r f s h <<< "$x"; curl -f# "$FROM/$f" -o "$W/part" || stop "The download stopped. Nothing was changed."; [ "$(shasum -a 256 "$W/part" | cut -d' ' -f1)" = "$h" ] || stop "A file did not pass its check, so nothing was changed."; cat "$W/part" >> "$W/pack"; done; tar -xf "$W/pack" -C "$W/Yuki.app" || stop "Yuki could not be unpacked."; done
codesign --verify --deep --strict "$W/Yuki.app" || stop "macOS does not accept this copy, so nothing was changed."
osascript -e 'if application id "app.yuki.desktop" is running then tell application id "app.yuki.desktop" to quit' > /dev/null 2>&1; for i in 1 2 3 4 5 6 7 8 9 10; do pgrep -f "$APP/Contents/MacOS/Yuki" > /dev/null || break; sleep 1; done
if [ -d "$APP" ]; then mv "$APP" "$W/old.app" || stop "macOS did not let Terminal replace Yuki. Open System Settings, Privacy and Security, App Management, turn on Terminal, and double-click this again."; fi
ditto "$W/Yuki.app" "$APP" || { rm -rf "$APP"; [ -d "$W/old.app" ] && mv "$W/old.app" "$APP"; stop "The new Yuki could not be put in Applications. The old one is back."; }
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"; pluginkit -a "$APP/Contents/PlugIns/YukiWidgets.appex"; open "$APP"; echo; echo "Done. Yuki $V is open. From now on it updates itself. You can close this window."
