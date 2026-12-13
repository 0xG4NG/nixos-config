# nixos-config

Configuración de NixOS para mis máquinas (sobremesa, portátil y un nodo de homelab), gestionada con **flakes**, **home-manager** y **agenix**.

**Filosofía: lo mínimo declarado.** Nix se encarga del sistema: hardware, paquetes, servicios, usuario, red y CLI. El escritorio es **KDE Plasma 6** con su configuración por defecto, y temas, fuentes, fondo, atajos y ajustes de las apps se cambian desde la interfaz gráfica.

- Los hosts se **auto-descubren**: cada carpeta en `hosts/` (salvo `_common`) se convierte en una `nixosConfiguration`.
- Los módulos son **opt-in** mediante `misc.<módulo>.enable`.
- Incluye firmware **QMK/Vial** propio para el teclado split TBK Mini.

## Hosts

| Host | Rol | Hardware | Escritorio |
|------|-----|----------|------------|
| [`toledo`](docs/hosts.md#toledo) | Sobremesa | AMD Ryzen 9 7950X · Radeon RX 9070 XT | KDE Plasma 6 |
| [`laptop`](docs/hosts.md#laptop) | Portátil | Intel UHD + NVIDIA RTX 3060 (PRIME offload) · LUKS + btrfs | KDE Plasma 6 |
| [`router`](docs/hosts.md#router) | Homelab headless | NVMe, IP estática `192.168.1.100` | — (solo SSH) |

## Stack

| Input | Uso |
|-------|-----|
| `nixpkgs` (`nixos-unstable`) | Paquetes y módulos base |
| `home-manager` | Dotfiles de CLI del usuario `g4ng` (zsh, nvf, git, ssh) |
| `disko` | Particionado declarativo (usado por `nixos-anywhere`) |
| `nvf` | Neovim declarativo |
| `agenix` | Secretos cifrados con age |

## Inicio rápido

```bash
nix develop        # just, nh, agenix, age, deadnix, nixfmt, nixos-anywhere
just switch        # aplica la configuración del host actual (nh os switch)
just diff          # build + diff de paquetes, sin aplicar
just deploy router 192.168.1.100
```

## Estructura

```
nixos-config/
├── flake.nix          # Inputs, mkHost, auto-descubrimiento de hosts, paquete firmware, devShell
├── justfile           # switch, deploy, install, fmt, diff, tbk-flash…
├── secrets.nix        # Destinatarios age de cada secreto
├── secrets/           # *.age cifrados
├── hosts/
│   ├── _common/       # Base de todos los hosts
│   ├── toledo/  laptop/  router/
├── modules/
│   ├── hardware/      # firmware TBK Mini
│   ├── network/       # Perfiles de red por host
│   ├── programs/      # cli (HM), gaming, keyboard (qmk, vial)
│   └── system/        # audio, boot, bluetooth, desktop (KDE), locale-es
└── users/g4ng/        # Usuario del sistema + perfil home-manager (common.nix)
```

## Documentación

| Documento | Contenido |
|-----------|-----------|
| [docs/architecture.md](docs/architecture.md) | Flake, `mkHost`, capas, patrón de módulo, red |
| [docs/hosts.md](docs/hosts.md) | Cada host y cómo añadir uno nuevo |
| [docs/modules.md](docs/modules.md) | Referencia de módulos y opciones |
| [docs/secrets.md](docs/secrets.md) | Secretos con agenix |
| [docs/workflow.md](docs/workflow.md) | devShell, recetas de `just`, instalación y despliegue |
| [docs/tbk-mini.md](docs/tbk-mini.md) | Firmware QMK/Vial del TBK Mini |
| [docs/known-issues.md](docs/known-issues.md) | Problemas conocidos y pendientes |
