# ProdaricOS

**Metaproyecto de distro** basado en Fedora, diseñado para empresas: kickstart, compose, verify y documentación de ediciones. No aloja SPECS/SOURCES ni el canal DNF.

Su vida es Coderic Business. El diseño conceptual está en el meta-repositorio Coderic, carpeta `diagramas/prodaric-os/`.

No es CodericOS. No es el framework `prodaric-framework`.

## Ediciones

| Edición | Alcance | Notas |
| --- | --- | --- |
| Workstation | Estación de escritorio GNOME | Se construye |
| Hub | Clientes Windows hacia la infraestructura Prodaric | Fuera del compose de ISO |
| Kiosk | Punto de venta, pedidos, autoservicio | Kickstart futuro |
| Server | Intranet de la organización | Kickstart futuro |
| Cloud | Internet / despliegue en la nube | Kickstart futuro |

Detalle: [docs/editions.md](docs/editions.md).

## Workstation

Imagen: estación de escritorio con GNOME (base Fedora Workstation 45), `git` y `podman`. El remix instala desde el canal DNF `prodaric-release`, `prodaric-repos` y `prodaric-logos`.

| Qué | Valor |
| --- | --- |
| Producto | Prodaric OS Workstation |
| Archivo ISO | `ProdaricOS-Workstation-45.iso` (nombre de archivo del pipeline; el producto visible es Prodaric OS) |
| Identidad del sistema (`os-release` / RPM) | `NAME="Prodaric OS"`, `ID=prodaric`, hostname `prodaric`; Vendor RPM: Coderic Corporation |
| Namespace de descarga (R2) | `prodaric` → `download.coderic.org/prodaric/45/Workstation/…` |

`ID=prodaric` es la identidad del SO y el namespace de la casa.

Los SPECS y el canal viven en [prodaric/prodaric-packages](https://github.com/prodaric/prodaric-packages), no en este repositorio.

### Compose y verificación (dev)

Requisitos: Fedora 45 netinst en `/var/tmp/fedora-45-netinst.iso`, `livemedia-creator`, red y sudo. La ISO se genera en local.

```bash
PRODARIC_LOCAL_REPO=/var/tmp/prodaric-packages-compose/pages/45/x86_64 \
  ./scripts/compose-workstation.sh
./scripts/verify-iso.sh out/ProdaricOS-Workstation-45.iso
PRODARIC_LOCAL_REPO=/var/tmp/prodaric-packages-compose/pages/45/x86_64 \
  ./scripts/install-qemu.sh
```

- Compose: ISO `out/ProdaricOS-Workstation-45.iso` (ignorada por git) y trabajo en `/var/tmp/prodaric-compose/`. `PRODARIC_LOCAL_REPO` sirve RPM locales al guest qemu cuando el canal público aún no los tiene.
- `verify-iso.sh`: os-release, `prodaric.repo`, logos (GDM/Plymouth), ausencia de `fedora-logos` y RPM en el squashfs.
- `install-qemu.sh`: Anaconda con netinst + `kickstart/install-disk.ks` → `out/ProdaricOS-dev.qcow2` (Anaconda no toma kickstart desde ISO live).

Para ver el watermark Prodaric en GDM y el splash Plymouth hay que reconstruir `prodaric-logos` en el canal local (`prodaric-packages`: `./scripts/build-rpms.sh && ./scripts/build-repo.sh`) y **recomponer la ISO** con ese repo.

### Descarga pública (R2)

Canal de ISO (junto a CodericOS): `https://download.coderic.org/`. Documentación canónica en el meta-repo Coderic: `infra/download/`.

URL prevista tras publicar una Workstation verificada:

`https://download.coderic.org/prodaric/45/Workstation/Workstation/ProdaricOS-Workstation-45.iso`

Hoy las ISO son de desarrollo: el pipeline está listo; **no publicar** hasta el artefacto verificado. Publicación local (credenciales R2 en el entorno):

```bash
./scripts/publish-iso-r2.sh \
  --distro prodaric --label Workstation \
  --iso out/ProdaricOS-Workstation-45.iso \
  --sums out/SHA256SUMS
```

En GitHub Actions: workflow `Publish ISO to R2` (`workflow_dispatch`, confirmación `PUBLISH`). Secretos: `CLOUDFLARE_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`.

Para probar RPM aún no publicados en Pages:

```bash
# desde prodaric-packages: build-rpms.sh && build-repo.sh
export PRODARIC_LOCAL_REPO=/var/tmp/prodaric-packages-compose/pages/45/x86_64
./scripts/compose-workstation.sh
PRODARIC_LOCAL_REPO="$PRODARIC_LOCAL_REPO" ./scripts/install-qemu.sh
```

## Repositorio DNF

Canal público de paquetes propios (repo separado):

`https://prodaric.github.io/prodaric-packages/45/$basearch/`

Índice: [https://prodaric.github.io/prodaric-packages/](https://prodaric.github.io/prodaric-packages/)

Fuentes y CI del canal: [prodaric/prodaric-packages](https://github.com/prodaric/prodaric-packages).

## Estado

Remix Workstation con canal DNF integrado en el kickstart. Compose, verify e install-qemu en modo dev. Pipeline de publicación a `download.coderic.org` listo; sin ISO pública hasta verificación. Hub, Kiosk, Server y Cloud documentados sin imagen.
