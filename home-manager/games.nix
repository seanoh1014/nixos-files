{ pkgs, ... }:

let
  # Launch a game from ~/Games: Windows games through Proton (umu-launcher),
  # folders with a project.godot in Godot.
  # `play` opens a fuzzel picker; `play <name>` launches that folder directly.
  play = pkgs.writeShellScriptBin "play" ''
    set -eu

    games="$HOME/Games"

    if [ $# -gt 0 ]; then
      name="$*"
    else
      name="$(ls -1 "$games" | grep -vx umu | ${pkgs.fuzzel}/bin/fuzzel --dmenu --prompt="Play: ")"
    fi
    dir="$games/$name"
    [ -d "$dir" ] || { echo "No game folder: $dir" >&2; exit 1; }

    # Windows games are recognised by their path, Godot's windows by their app id.
    exe=""
    app_id=""
    if [ -f "$dir/project.godot" ]; then
      app_id="$(sed -n 's/^config\/name="\(.*\)"$/\1/p' "$dir/project.godot")"
    else
      exe="$(find "$dir" -maxdepth 2 -iname '*.exe' \
        ! -iname '*crash*' ! -iname 'unins*' ! -iname '*setup*' ! -iname '*redist*' | head -n1)"
      [ -n "$exe" ] || { echo "No .exe found in $dir" >&2; exit 1; }
    fi

    # Steam AppID from the steamcmd manifest lets Proton apply game fixes.
    appid="$(ls "$dir"/steamapps/appmanifest_*.acf 2>/dev/null | grep -v _228980 | head -n1 | grep -o '[0-9]\+\.acf' | cut -d. -f1 || true)"

    # Caps Lock and Ctrl lose their Esc-on-tap only while a window of this game
    # is focused. In Godot games Caps Lock is a second Ctrl, elsewhere it is
    # itself; it can't be untoggled once keyd's remap is back, so turn it off
    # first.
    caps=capslock
    [ -z "$app_id" ] || caps=leftcontrol
    keyd="/run/wrappers/bin/doas -n /run/current-system/sw/bin/keyd"
    niri=${pkgs.niri}/bin/niri
    jq=${pkgs.jq}/bin/jq
    game_keys() { $keyd bind "capslock=$caps" "leftcontrol=leftcontrol" >/dev/null; }
    normal_keys() {
      if grep -q 1 /sys/class/leds/*::capslock/brightness 2>/dev/null; then
        /run/current-system/sw/bin/ydotool key 58:1 58:0
      fi
      $keyd bind reset >/dev/null
    }
    in_game=0
    $niri msg --json event-stream |
      $jq --unbuffered -r '
        # A window that opens or changes its title as it gets the focus is
        # only reported as changed, without a WindowFocusChanged.
        if .WindowFocusChanged then .WindowFocusChanged.id // "none"
        else (.WindowOpenedOrChanged.window, .WindowsChanged.windows[]?) |
          select(.is_focused?) | .id end' |
      while read -r id; do
        window="$($niri msg --json windows | $jq -c ".[] | select(.id == ''${id/none/-1})")"
        pid="$(printf %s "$window" | $jq -r .pid)"
        if { [ -n "$app_id" ] && [ "$(printf %s "$window" | $jq -r .app_id)" = "$app_id" ]; } ||
            { [ -n "$exe" ] && [ -n "$pid" ] && tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null |
              grep -qiF "\\Games\\$name\\"; }; then
          [ "$in_game" = 1 ] || { game_keys; in_game=1; }
        else
          [ "$in_game" = 0 ] || { normal_keys; in_game=0; }
        fi
      done &
    trap 'pkill -P $$; normal_keys' EXIT

    if [ -n "$app_id" ]; then
      # One GPU and no XIM server here: without these Godot warns about both.
      DRI_PRIME=0 XMODIFIERS=@im=none /run/current-system/sw/bin/gamemoderun godot --path "$dir"
      exit
    fi

    # UMU-Proton ships without Wine's Wayland driver; GE-Proton has it, so
    # games run as native Wayland windows instead of through xwayland-satellite.
    cd "$(dirname "$exe")"
    PROTONPATH="$HOME/.local/share/Steam/compatibilitytools.d/GE-Proton11-12-x86_64" \
      PROTON_ENABLE_WAYLAND=1 GAMEID="umu-''${appid:-0}" \
      /run/current-system/sw/bin/gamemoderun ${pkgs.umu-launcher}/bin/umu-run "$exe"
  '';

  # Update every steamcmd-installed game in ~/Games and all Workshop mods
  # downloaded for it. Games that are running are skipped. Runs daily via the
  # update-games timer below; when nothing changed steamcmd only checks.
  update-games = pkgs.writeShellScriptBin "update-games" ''
    set -u

    # Account steamcmd last logged in with (its cached login is reused).
    user="$(awk '/"Accounts"/ { f = 1; next } f && /"/ { gsub(/[\t"]/, ""); print; exit }' \
      "$HOME/.local/share/Steam/config/config.vdf")"
    [ -n "$user" ] || { echo "No cached steamcmd login; run: steamcmd +login <user> +quit" >&2; exit 1; }

    failed=""
    for dir in "$HOME"/Games/*/; do
      dir="''${dir%/}"
      appid="$(ls "$dir"/steamapps/appmanifest_*.acf 2>/dev/null | grep -v _228980 | head -n1 | grep -o '[0-9]\+\.acf' | cut -d. -f1)"
      [ -n "$appid" ] || continue
      if pgrep -f -- "$dir/" >/dev/null; then
        echo "== $(basename "$dir") is running, skipped"
        continue
      fi

      args=(+app_update "$appid")
      for mod in "$dir/steamapps/workshop/content/$appid"/*/; do
        [ -d "$mod" ] && args+=(+workshop_download_item "$appid" "$(basename "$mod")")
      done

      echo "== $(basename "$dir") ($appid, $(( (''${#args[@]} - 2) / 3 )) mods)"
      ${pkgs.steamcmd}/bin/steamcmd +@sSteamCmdForcePlatformType windows \
        +force_install_dir "$dir" +login "$user" "''${args[@]}" +quit </dev/null ||
        failed="$failed $(basename "$dir")"
    done

    [ -z "$failed" ] || { echo "Problems updating:$failed" >&2; exit 1; }
    echo "All games and mods up to date."
  '';
in
{
  home.packages = [
    pkgs.steamcmd
    pkgs.umu-launcher
    play
    update-games
  ];

  systemd.user.services.update-games = {
    Unit.Description = "Update steamcmd games and Workshop mods in ~/Games";
    Service = {
      Type = "oneshot";
      ExecStart = "${update-games}/bin/update-games";
    };
  };
  systemd.user.timers.update-games = {
    Unit.Description = "Daily game and mod updates";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
