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

Identidad Hello World (`NAME=ProdaricOS`, `ID=prodaricos`) vía kickstart `%post`.

Los RPM de marca propios (`prodaric-release`, `prodaric-repos`, `prodaric-logos`) y el canal DNF viven en [prodaric/prodaricos-packages](https://github.com/prodaric/prodaricos-packages), no en este repositorio.

```bash
./scripts/compose-workstation.sh
./scripts/verify-iso.sh out/ProdaricOS-Workstation-45-HelloWorld.iso
```

La ISO queda en `out/` y en `/var/tmp/prodaricos-compose/`.

## Repositorio DNF

Canal público de paquetes propios (repo separado):

`https://prodaric.github.io/prodaricos-packages/45/$basearch/`

Índice: [https://prodaric.github.io/prodaricos-packages/](https://prodaric.github.io/prodaricos-packages/)

Fuentes y CI del canal: [prodaric/prodaricos-packages](https://github.com/prodaric/prodaricos-packages).

## Estado

Hello World Workstation en composición. Hub, Kiosk, Server y Cloud documentados sin imagen. Repo DNF en [prodaricos-packages](https://github.com/prodaric/prodaricos-packages).
