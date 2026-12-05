Name:           ux2-resume-fix
Version:        1.0.0
Release:        1%{?dist}
Summary:        Fix crackling USB audio after resume
License:        GPL-3.0-or-later
URL:            https://github.com/VanguardArts/ux2-resume-fix
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch
Requires:       bash
Requires:       systemd
Requires:       util-linux

%description
Re-enumerates a USB audio interface (such as the Line 6 POD Studio UX2) and
restarts PipeWire after a system suspend/resume, fixing the slowed-down,
distorted playback that some USB-audio drivers produce when their sample-rate
clock desyncs across sleep.

Installs a systemd system-sleep hook that runs automatically on wake, so the
fix is applied without unplugging the device or restarting applications.

%prep
%autosetup

%install
mkdir -p %{buildroot}%{_bindir} \
         %{buildroot}%{_datadir}/applications \
         %{buildroot}%{_datadir}/icons/hicolor/scalable/apps

install -m 0755 ux2-resume-fix %{buildroot}%{_bindir}/ux2-resume-fix
install -m 0644 packaging/ux2-resume-fix.desktop \
    %{buildroot}%{_datadir}/applications/ux2-resume-fix.desktop
install -m 0644 packaging/ux2-resume-fix.svg \
    %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/ux2-resume-fix.svg

for sz in 16 24 32 48 64 96 128 256 512; do
    install -Dm 0644 "packaging/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png" \
        "%{buildroot}%{_datadir}/icons/hicolor/${sz}x${sz}/apps/ux2-resume-fix.png"
done

%post
%{_bindir}/ux2-resume-fix install >/dev/null 2>&1 || :

%postun
if [ "$1" -eq 0 ]; then
    rm -f /usr/lib/systemd/system-sleep/99-ux2-resume-fix
fi

%files
%{_bindir}/ux2-resume-fix
%{_datadir}/applications/ux2-resume-fix.desktop
%{_datadir}/icons/hicolor/scalable/apps/ux2-resume-fix.svg
%{_datadir}/icons/hicolor/16x16/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/24x24/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/32x32/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/48x48/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/64x64/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/96x96/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/128x128/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/256x256/apps/ux2-resume-fix.png
%{_datadir}/icons/hicolor/512x512/apps/ux2-resume-fix.png

%changelog
* Sun Dec 06 2026 Vanguard Arts SRL <https://vanguardarts.vip/> - 1.0.0-1
- Initial release
