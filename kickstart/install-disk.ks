# ProdaricOS — instalación a disco (dev / qemu). Sin livesys.
# Arranca desde la ISO live; paquetes desde mirrors Fedora + canal DNF.

text
lang es_ES.UTF-8
keyboard es
timezone America/Caracas --utc
network --bootproto=dhcp --device=link --activate --hostname=prodaric
firewall --enabled --service=mdns
selinux --enforcing
services --disabled="sshd" --enabled="NetworkManager"
rootpw --plaintext prodaric
zerombr
clearpart --all --initlabel --drives=vda
reqpart --add-boot
part / --fstype=ext4 --size=1 --grow
bootloader --location=mbr --boot-drive=vda
shutdown

url --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-45&arch=x86_64
repo --name=updates --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=updates-released-f45&arch=x86_64
repo --name=prodaric --baseurl=https://prodaric.github.io/prodaric-packages/45/$basearch/

%packages
@^workstation-product-environment
git
podman
glibc-all-langpacks
kernel
kernel-modules
grub2
shim
efibootmgr
prodaric-release
prodaric-repos
prodaric-logos
-fedora-release-identity-*
-fedora-logos
-generic-logos
-gnome-boxes
%end

%post
rpm -q prodaric-release prodaric-repos prodaric-logos
rpm -q fedora-logos && exit 1 || true
test -f /usr/share/prodaricos/pixmaps/logo-gdm.svg
test -f /usr/share/plymouth/themes/spinner/watermark.png
grep -q logo-gdm.svg /usr/share/glib-2.0/schemas/zz-prodaricos-background.gschema.override
grep -E '^(NAME|ID|VARIANT)=' /usr/lib/os-release
command -v git
command -v podman
test -f /etc/yum.repos.d/prodaric.repo
%end
