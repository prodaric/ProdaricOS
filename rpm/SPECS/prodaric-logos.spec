Name:           prodaric-logos
Version:        45
Release:        1
Summary:        Logos y fondos mock de ProdaricOS
License:        MIT
URL:            https://github.com/prodaric/ProdaricOS
BuildArch:      noarch
Requires:       prodaric-release

Source0:        wallpaper.png
Source1:        wallpaper.svg
Source2:        logo-gdm.png
Source3:        logo-gdm.svg
Source4:        logo-login.png
Source5:        logo-login.svg
Source6:        logo-grub.png
Source7:        prodaricos.xml
Source8:        theme.txt
Source9:        grub-logo.png
Source10:       grub-background.png
Source11:       zz-prodaricos-background.gschema.override

%description
Fondos, logos de GDM/login y tema GRUB mock de ProdaricOS.
Los assets son provisionales; las rutas de instalación son estables.
No reemplaza fedora-logos ni usa marcas de Fedora.

%prep
cp -a %{SOURCE0} wallpaper.png
cp -a %{SOURCE1} wallpaper.svg
cp -a %{SOURCE2} logo-gdm.png
cp -a %{SOURCE3} logo-gdm.svg
cp -a %{SOURCE4} logo-login.png
cp -a %{SOURCE5} logo-login.svg
cp -a %{SOURCE6} logo-grub.png
cp -a %{SOURCE7} prodaricos.xml
cp -a %{SOURCE8} theme.txt
cp -a %{SOURCE9} grub-logo.png
cp -a %{SOURCE10} grub-background.png
cp -a %{SOURCE11} zz-prodaricos-background.gschema.override

%install
install -D -m 0644 wallpaper.png %{buildroot}/usr/share/backgrounds/prodaricos/prodaricos-default.png
install -D -m 0644 wallpaper.svg %{buildroot}/usr/share/backgrounds/prodaricos/prodaricos-default.svg
install -D -m 0644 prodaricos.xml %{buildroot}/usr/share/gnome-background-properties/prodaricos.xml
install -D -m 0644 logo-gdm.png %{buildroot}/usr/share/prodaricos/pixmaps/logo-gdm.png
install -D -m 0644 logo-gdm.svg %{buildroot}/usr/share/prodaricos/pixmaps/logo-gdm.svg
install -D -m 0644 logo-login.png %{buildroot}/usr/share/prodaricos/pixmaps/logo-login.png
install -D -m 0644 logo-login.svg %{buildroot}/usr/share/prodaricos/pixmaps/logo-login.svg
install -D -m 0644 logo-grub.png %{buildroot}/usr/share/prodaricos/pixmaps/logo-grub.png
install -D -m 0644 theme.txt %{buildroot}/usr/share/grub/themes/prodaricos/theme.txt
install -D -m 0644 grub-logo.png %{buildroot}/usr/share/grub/themes/prodaricos/logo.png
install -D -m 0644 grub-background.png %{buildroot}/usr/share/grub/themes/prodaricos/background.png
install -D -m 0644 zz-prodaricos-background.gschema.override \
  %{buildroot}/usr/share/glib-2.0/schemas/zz-prodaricos-background.gschema.override

%files
/usr/share/backgrounds/prodaricos/prodaricos-default.png
/usr/share/backgrounds/prodaricos/prodaricos-default.svg
/usr/share/gnome-background-properties/prodaricos.xml
/usr/share/prodaricos/pixmaps/logo-gdm.png
/usr/share/prodaricos/pixmaps/logo-gdm.svg
/usr/share/prodaricos/pixmaps/logo-login.png
/usr/share/prodaricos/pixmaps/logo-login.svg
/usr/share/prodaricos/pixmaps/logo-grub.png
/usr/share/grub/themes/prodaricos/theme.txt
/usr/share/grub/themes/prodaricos/logo.png
/usr/share/grub/themes/prodaricos/background.png
/usr/share/glib-2.0/schemas/zz-prodaricos-background.gschema.override

%changelog
* Thu Dec 10 2026 Coderic <coderic@coderic.org> - 45-1
- Paquete mock de logos, fondos y tema GRUB; rutas estables
