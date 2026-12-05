# Nix package for ux2-resume-fix.
#
# Build with:  nix build
# Wraps the bash CLI with systemd + util-linux on PATH so the `install`/`reset`
# subcommands find systemctl, runuser, and logger. On mutable (non-atomic) Nix
# systems, `ux2-resume-fix install` then places the systemd system-sleep hook.
{ lib, stdenvNoCC, bash, systemd, util-linux, makeWrapper }:

stdenvNoCC.mkDerivation rec {
  pname = "ux2-resume-fix";
  version = "1.0.0";

  src = ./.;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    install -Dm755 ux2-resume-fix "$out/libexec/ux2-resume-fix/ux2-resume-fix"
    makeWrapper "${bash}/bin/bash" "$out/bin/ux2-resume-fix" \
      --prefix PATH : "${systemd}/bin:${util-linux}/bin" \
      --add-flags "$out/libexec/ux2-resume-fix/ux2-resume-fix"
    install -Dm644 packaging/ux2-resume-fix.desktop \
      "$out/share/applications/ux2-resume-fix.desktop"
    install -Dm644 packaging/ux2-resume-fix.svg \
      "$out/share/icons/hicolor/scalable/apps/ux2-resume-fix.svg"
    for sz in 16 24 32 48 64 96 128 256 512; do
      install -Dm644 "packaging/icons/hicolor/''${sz}x''${sz}/apps/ux2-resume-fix.png" \
        "$out/share/icons/hicolor/''${sz}x''${sz}/apps/ux2-resume-fix.png"
    done
    runHook postInstall
  '';

  meta = with lib; {
    description = "Fix crackling USB audio after suspend/resume";
    homepage = "https://github.com/VanguardArts/ux2-resume-fix";
    license = licenses.gpl3OrLater;
    mainProgram = "ux2-resume-fix";
    platforms = platforms.linux;
  };
}
