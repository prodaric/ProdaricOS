# ProdaricOS

Distribución de Linux basada en Fedora, diseñada para empresas.

Su vida es Coderic Business. El diseño conceptual está en el meta-repositorio Coderic, carpeta `diagramas/prodaric-os/`.

No es CodericOS. No es el framework `prodaric-framework`.

## Ediciones

| Edición | Alcance | Notas |
| --- | --- | --- |
| Workstation | Estación de escritorio GNOME | Hello World: se construye |
| Hub | Clientes Windows hacia la infraestructura Prodaric | Fuera del compose de ISO |
| Kiosk | Punto de venta, pedidos, autoservicio | Kickstart futuro |
| Server | Intranet de la organización | Kickstart futuro |
| Cloud | Internet / despliegue en la nube | Kickstart futuro |

Detalle: [docs/editions.md](docs/editions.md).

## Workstation (Hello World)

Identidad Hello World (`NAME=ProdaricOS`, `ID=prodaricos`) vía kickstart `%post`. Los RPM `prodaric-release`, `prodaric-repos` y `prodaric-logos` están en `rpm/` para el remix formal.

Los assets de `prodaric-logos` son **mock** (placeholders). El diseño final los sustituye sin cambiar las rutas de instalación (`/usr/share/backgrounds/prodaricos/`, `/usr/share/prodaricos/pixmaps/`, `/usr/share/grub/themes/prodaricos/`).

```bash
./scripts/build-rpms.sh
./scripts/build-repo.sh
./scripts/compose-workstation.sh
./scripts/verify-iso.sh out/ProdaricOS-Workstation-45-HelloWorld.iso
```

La ISO queda en `out/` y en `/var/tmp/prodaricos-compose/`.

## Estado

Hello World Workstation en composición. Hub, Kiosk, Server y Cloud documentados sin imagen.
