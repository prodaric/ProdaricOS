# Ediciones de ProdaricOS

ProdaricOS es la distribución Fedora para empresas. Vida en Coderic Business.

| Edición | Alcance | En este ciclo |
| --- | --- | --- |
| Workstation | Estación de escritorio GNOME para la organización | Hello World: se construye |
| Hub | Clientes que hablan con la infraestructura Prodaric desde Windows | Documentado; fuera del compose de ISO; sin artefacto |
| Kiosk | Punto de venta, pedidos, autoservicio | Documentado; kickstart futuro |
| Server | Intranet: aplicación y datos | Documentado; kickstart futuro |
| Cloud | Operación remota / despliegue en la nube | Documentado; kickstart futuro |

## Workstation

Base Fedora Workstation 45, GNOME. Paquetes propios: `prodaric-release`, `prodaric-repos`, `prodaric-logos`. Herramientas mínimas del Hello World: `git`, `podman`.

## Hub

Suite de instalación de aplicaciones cliente en Windows. No es una ISO Fedora. Artefacto propio cuando exista.

## Kiosk

Imagen Fedora para estación pública o desatendida (POS, pedidos, autoservicio). Kickstart futuro: perfil mínimo, sesión restringida, sin herramientas de desarrollo de Workstation.

## Server

Imagen Fedora para intranet. Kickstart futuro: sin escritorio GNOME de Workstation; servicios de aplicación y datos según el manifiesto de la organización.

## Cloud

Imagen Fedora orientada a operación remota. Kickstart futuro: perfil de servidor con acceso y automatización; sin el escritorio de Workstation.
