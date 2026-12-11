# ProdaricOS Workstation (Fedora 45, GNOME)
# Remix con canal DNF: prodaric-release, prodaric-repos, prodaric-logos.

lang es_ES.UTF-8
keyboard es
timezone America/Caracas --utc
network --bootproto=dhcp --device=link --activate --hostname=prodaric
firewall --enabled --service=mdns
selinux --enforcing
services --disabled="sshd" --enabled="NetworkManager,ModemManager,livesys,livesys-late"
xconfig --startxonboot
rootpw --plaintext prodaric
clearpart --all --initlabel
reqpart
part / --size=12288 --fstype=ext4
bootloader --location=none
shutdown

url --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-45&arch=x86_64
repo --name=updates --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=updates-released-f45&arch=x86_64
repo --name=prodaric --baseurl=https://prodaric.github.io/prodaric-packages/45/$basearch/

%packages
@^workstation-product-environment
@anaconda-tools
git
podman
livesys-scripts
anaconda
anaconda-install-env-deps
anaconda-live
dracut-config-generic
dracut-live
glibc-all-langpacks
kernel
kernel-modules
kernel-modules-extra
shim
shim-ia32
grub2
grub2-efi
grub2-efi-ia32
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
systemctl enable tmp.mount
cat >> /etc/fstab << EOF
vartmp   /var/tmp    tmpfs   defaults   0  0
EOF
rm -f /var/lib/rpm/__db*
rm -f /core*
rm -f /var/lib/systemd/random-seed
rm -f /boot/*-rescue*
rm -f /etc/machine-id
touch /etc/machine-id
echo 'File created by kickstart. See systemd-update-done.service(8).' \
  | tee /etc/.updated >/var/.updated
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
