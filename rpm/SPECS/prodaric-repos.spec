Name:           prodaric-repos
Version:        45
Release:        15
Summary:        Repositorios de ProdaricOS
License:        MIT
URL:            https://github.com/prodaric/ProdaricOS
BuildArch:      noarch
Source0:        prodaric.repo
Requires:       prodaric-release = %{version}-%{release}

%description
Definición de repositorios de paquetes propios de ProdaricOS.

%prep
cp -a %{SOURCE0} .

%install
install -D -m 0644 prodaric.repo %{buildroot}/etc/yum.repos.d/prodaric.repo

%files
/etc/yum.repos.d/prodaric.repo

%changelog
* Thu Dec 10 2026 Coderic <coderic@coderic.org> - 45-15
- Repo DNF en GitHub Pages (prodaric.github.io/ProdaricOS)

* Thu Dec 10 2026 Coderic <coderic@coderic.org> - 45-14
- Hello World Workstation
