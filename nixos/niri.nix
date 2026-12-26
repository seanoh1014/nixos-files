{ lib, pkgs, ... }:

{
  # Niri stays independent from the existing X11/DWM configuration. Removing
  # this module disables the compositor and its only system service, keyd.
  programs.niri = {
    enable = true;
    useNautilus = false;
    # libinput 1.33.0 aborts on palm/edge touches, taking niri down with it.
    # Drop this once nixos-unstable has libinput 1.33.1.
    package = pkgs.niri.override {
      libinput = pkgs.libinput.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          (pkgs.fetchpatch {
            url = "https://gitlab.freedesktop.org/libinput/libinput/-/commit/f3260513.patch";
            hash = "sha256-9WLlcDJe6ruNMbOICio3JdwpsO6/P63R2by52DMX4So=";
          })
        ];
      });
    };
  };

  programs.ydotool.enable = true;
  programs.hyprlock.enable = true;
  # hyprlock's module turns on hypridle, which has no config here and fails.
  services.hypridle.enable = lib.mkForce false;
  services.gnome.at-spi2-core.enable = true;
  # uinput lets desktop-control-mcp create an absolute pointer for Claude.
  hardware.uinput.enable = true;
  users.users.ohsean.extraGroups = [ "ydotool" "uinput" ];

  # keyd re-emits keys from a virtual keyboard; mark it internal so libinput's
  # disable-while-typing (dwt in the niri config) pauses the touchpad.
  environment.etc."libinput/local-overrides.quirks".text = ''
    [keyd virtual keyboard]
    MatchUdevType=keyboard
    MatchName=keyd virtual keyboard
    AttrKeyboardIntegration=internal
  '';

  # Match the DWM session's setxkbmap + xcape behavior without X11 tools:
  # Caps Lock and Left Ctrl act as Control immediately, emit Escape when
  # tapped alone within 500 ms, and emit nothing after a longer solo hold.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        global.overload_tap_timeout = 500;
        main = {
          capslock = "overload(control, esc)";
          leftcontrol = "overload(control, esc)";
        };
      };
    };
  };
}
