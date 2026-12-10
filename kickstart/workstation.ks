# ProdaricOS Workstation — Hello World (Fedora 45, GNOME)
# Basada en Fedora. Identidad Hello World vía %post (os-release).
# Los RPM prodaric-release/repos quedan en el árbol para el remix formal.

lang es_ES.UTF-8
keyboard es
timezone America/Caracas --utc
network --bootproto=dhcp --device=link --activate
firewall --enabled --service=mdns
selinux --enforcing
services --disabled="sshd" --enabled="NetworkManager,ModemManager,livesys,livesys-late"
xconfig --startxonboot
rootpw --plaintext prodaricos
clearpart --all --initlabel
reqpart
part / --size=12288 --fstype=ext4
bootloader --location=none
shutdown

url --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-45&arch=x86_64
repo --name=updates --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=updates-released-f45&arch=x86_64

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
-gnome-boxes
%end

%post
systemctl enable tmp.mount
cat >> /etc/fstab << EOF
vartmp   /var/tmp    tmpfs   defaults   0  0
EOF
cat > /usr/lib/os-release << 'EOF'
NAME="ProdaricOS"
VERSION="45 (Workstation)"
ID=prodaricos
ID_LIKE=fedora
VERSION_ID=45
PLATFORM_ID="platform:f45"
PRETTY_NAME="ProdaricOS 45 (Workstation)"
ANSI_COLOR="0;38;2;0;102;153"
HOME_URL="https://coderic.com/prodaric-os/"
DOCUMENTATION_URL="https://github.com/prodaric/ProdaricOS"
SUPPORT_URL="https://coderic.com/"
BUG_REPORT_URL="https://github.com/prodaric/ProdaricOS/issues"
DEFAULT_HOSTNAME="prodaricos"
VARIANT="Workstation"
VARIANT_ID=workstation
EOF
ln -sfn ../usr/lib/os-release /etc/os-release
rm -f /var/lib/rpm/__db*
rm -f /core*
rm -f /var/lib/systemd/random-seed
rm -f /boot/*-rescue*
rm -f /etc/machine-id
touch /etc/machine-id
echo 'File created by kickstart. See systemd-update-done.service(8).' \
  | tee /etc/.updated >/var/.updated
grep -E '^(NAME|ID|VARIANT)=' /usr/lib/os-release
command -v git
command -v podman
%end
