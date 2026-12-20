{ pkgs, ... }:

# Darkline PDF viewer/editor (https://anoma.ly/darkline), packaged from the
# official Linux AppImage. Bump version + hash together; the hash is also the
# directory name in the release URL.
let
  pname = "darkline";
  version = "1.2.0";
  hash = "139ed42068ae06b039a9771945534ae7c95388f1150b24ff11e033451298e643";
  src = pkgs.fetchurl {
    url = "https://anoma.ly/release/darkline/files/${hash}/darkline-${version}-linux-x64.AppImage";
    sha256 = hash;
  };
  contents = pkgs.appimageTools.extractType2 { inherit pname version src; };
  darkline = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -Dm444 ${contents}/anomaly.darkline.desktop $out/share/applications/anomaly.darkline.desktop
      substituteInPlace $out/share/applications/anomaly.darkline.desktop \
        --replace-fail 'Exec=darkline-desktop' 'Exec=darkline'
      cp -r ${contents}/usr/share/icons $out/share/
    '';
  };
in
{
  home.packages = [ darkline ];
}
