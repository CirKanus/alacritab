#
# spec file for package alacritab
#

Name:           alacritab
Version:        @VERSION@
Release:        0
Summary:        Terminal emulator with tabs, based on Alacritty
License:        Apache-2.0
Group:          System/X11/Terminals
URL:            https://github.com/alacritty/alacritty
Source0:        %{name}-%{version}.tar.zst
Source1:        vendor.tar.zst
Source2:        rebrand.sh
Source3:        alacritab.svg
Source4:        alacritab.png
Patch0:         tabs.patch
BuildRequires:  cargo-packaging
BuildRequires:  cmake
BuildRequires:  desktop-file-utils
BuildRequires:  gcc-c++
BuildRequires:  hicolor-icon-theme
BuildRequires:  perl-base
BuildRequires:  pkgconfig
BuildRequires:  python3-base
BuildRequires:  rust >= 1.85
BuildRequires:  scdoc
BuildRequires:  zstd
BuildRequires:  pkgconfig(fontconfig)
BuildRequires:  pkgconfig(freetype2)
BuildRequires:  pkgconfig(xcb)
BuildRequires:  pkgconfig(xkbcommon)
# Loaded at runtime, so RPM can't detect them
Requires:       libEGL.so.1()(64bit)
Requires:       libwayland-client.so.0()(64bit)
Requires:       libwayland-egl.so.1()(64bit)
Requires:       libxkbcommon.so.0()(64bit)
# Only used on X11
Recommends:     libX11-xcb.so.1()(64bit)
Recommends:     libXcursor.so.1()(64bit)
Recommends:     libXi.so.6()(64bit)
Recommends:     libxkbcommon-x11.so.0()(64bit)
ExclusiveArch:  x86_64 aarch64

%description
Alacritab is a GPU-accelerated terminal emulator with in-window tabs. It is
Alacritty plus a tabs patch, renamed so that it can be installed
next to the original. It has its own command, configuration directory and
window class.

%prep
%autosetup -p1 -a1
bash %{SOURCE2} %{version} %{SOURCE4}

%build
%{cargo_build}

for page in alacritab.1 alacritab-msg.1 alacritab.5 alacritab-bindings.5 alacritab-escapes.7; do
    scdoc < extra/man/$page.scd > $page
done

%install
install -Dpm0755 target/release/alacritab %{buildroot}%{_bindir}/alacritab

install -Dpm0644 %{SOURCE3} \
    %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/Alacritab.svg
install -Dpm0644 extra/linux/Alacritab.desktop \
    %{buildroot}%{_datadir}/applications/Alacritab.desktop

for page in alacritab.1 alacritab-msg.1 alacritab.5 alacritab-bindings.5 alacritab-escapes.7; do
    install -Dpm0644 $page %{buildroot}%{_mandir}/man${page##*.}/$page
done

install -Dpm0644 extra/completions/alacritab.bash \
    %{buildroot}%{_datadir}/bash-completion/completions/alacritab
install -Dpm0644 extra/completions/_alacritab \
    %{buildroot}%{_datadir}/zsh/site-functions/_alacritab
install -Dpm0644 extra/completions/alacritab.fish \
    %{buildroot}%{_datadir}/fish/vendor_completions.d/alacritab.fish

%check
desktop-file-validate %{buildroot}%{_datadir}/applications/Alacritab.desktop
%{buildroot}%{_bindir}/alacritab --version | grep -F "%{version}"

%files
%license LICENSE-APACHE LICENSE-MIT
%doc README.md CHANGELOG.md
%{_bindir}/alacritab
%{_datadir}/applications/Alacritab.desktop
%{_datadir}/icons/hicolor/scalable/apps/Alacritab.svg
%{_mandir}/man1/alacritab.1%{?ext_man}
%{_mandir}/man1/alacritab-msg.1%{?ext_man}
%{_mandir}/man5/alacritab.5%{?ext_man}
%{_mandir}/man5/alacritab-bindings.5%{?ext_man}
%{_mandir}/man7/alacritab-escapes.7%{?ext_man}
%dir %{_datadir}/bash-completion
%dir %{_datadir}/bash-completion/completions
%{_datadir}/bash-completion/completions/alacritab
%dir %{_datadir}/zsh
%dir %{_datadir}/zsh/site-functions
%{_datadir}/zsh/site-functions/_alacritab
%dir %{_datadir}/fish
%dir %{_datadir}/fish/vendor_completions.d
%{_datadir}/fish/vendor_completions.d/alacritab.fish

%changelog
