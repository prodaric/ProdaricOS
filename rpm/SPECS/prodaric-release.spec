Name:           prodaric-release
Version:        45
Release:        15
Summary:        Identidad de ProdaricOS Workstation
License:        MIT
URL:            https://github.com/prodaric/ProdaricOS
BuildArch:      noarch
Source0:        os-release

Provides:       fedora-release-identity = %{version}-%{release}
Provides:       fedora-release-identity-workstation = %{version}-%{release}
Obsoletes:      fedora-release-identity-workstation < 46
Conflicts:      fedora-release-identity-workstation

%description
Identidad de ProdaricOS Workstation. Distribución basada en Fedora,
diseñada para empresas. Vida en Coderic Business.

%prep
cp -a %{SOURCE0} .

%install
install -D -m 0644 os-release %{buildroot}/usr/lib/os-release

%files
/usr/lib/os-release

%changelog
* Thu Dec 10 2026 Coderic <coderic@coderic.org> - 45-15
- Alineado con prodaric-repos 45-15 (repo en GitHub Pages)

* Thu Dec 10 2026 Coderic <coderic@coderic.org> - 45-14
- Hello World Workstation; Provides alineado con Fedora 45-14
