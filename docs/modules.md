# Referencia de módulos

**Tipo**: `NixOS` se importa desde un host; `HM` es home-manager y se importa desde `users/g4ng/dots/common.nix`.

| Módulo | Tipo | Activación | Usado en |
|--------|------|------------|----------|
| [system/audio](#systemaudio) | NixOS | `misc.audio.enable` | toledo, laptop |
| [system/boot](#systemboot) | NixOS | `misc.boot-systemd.enable` | todos |
| [system/bluetooth](#systembluetooth) | NixOS | `misc.bluetooth.enable` | toledo, laptop |
| [system/desktop](#systemdesktop) | NixOS | `misc.desktop.enable` | toledo, laptop |
| [system/locale-es](#systemlocale-es) | NixOS | `misc.locale-es.enable` | todos |
| [network](#network) | NixOS | siempre (vía `_common`) | todos |
| [hardware/keyboard/tbk-mini](#hardwarekeyboardtbk-mini) | NixOS | `hardware.tbk-mini.enable` | toledo |
| [programs/keyboard/qmk](#programskeyboardqmk) | NixOS | `hardware.qmk.enable` | toledo |
| [programs/keyboard/vial](#programskeyboardvial) | NixOS | `misc.vial.enable` | toledo |
| [programs/gaming](#programsgaming) | NixOS | `misc.gaming.enable` | toledo |
| [programs/cli/*](#cli-hm) | HM | import | todos |

## Sistema

### system/audio

`misc.audio.enable` → Pipewire con ALSA (+32 bit), PulseAudio, JACK y rtkit.

### system/boot

systemd-boot sobre EFI.

| Opción | Default |
|--------|---------|
| `misc.boot-systemd.enable` | `false` |
| `misc.boot-systemd.configurationLimit` | `10` |
| `misc.boot-systemd.timeout` | `5` |

### system/bluetooth

`misc.bluetooth.enable` → bluez encendido al arrancar. La interfaz es Bluedevil, de KDE.

### system/desktop

`misc.desktop.enable` →
- KDE Plasma 6 y SDDM (Wayland) con el tema por defecto;
- Flatpak, para que Discover instale desde Flathub;
- Firefox y Ghostty;
- `xdg-utils` y `NIXOS_OZONE_WL=1`.

Quita Elisa y KHelpCenter.

Nada de apariencia está declarado: se configura desde Ajustes del sistema, incluida la pantalla de inicio de sesión.

### system/locale-es

Locale `es_ES.UTF-8`, zona horaria y teclado XKB (la consola usa el mismo layout).

| Opción | Default |
|--------|---------|
| `misc.locale-es.enable` | `false` |
| `misc.locale-es.timeZone` | `"Europe/Madrid"` |
| `misc.locale-es.keyboard.layout` | `"es"` |
| `misc.locale-es.keyboard.variant` | `""` |

### network

Sin opciones: tabla `profiles` indexada por `hostName`. Ver [architecture.md → Red](architecture.md#4-red).

## Hardware y teclado

### hardware/keyboard/tbk-mini

Importado por el flake en todos los hosts. `hardware.tbk-mini.enable` instala el firmware y `tbk-mini-flash`. Ver [tbk-mini.md](tbk-mini.md).

### programs/keyboard/qmk

| Opción | Descripción |
|--------|-------------|
| `hardware.qmk.enable` | `qmk` y sus reglas udev |
| `hardware.qmk.users` | Usuarios añadidos a `plugdev` |
| `hardware.qmk.devices` | `{ name, vid, pid }` → reglas udev `uaccess` para VIA/Vial por WebHID |

### programs/keyboard/vial

`misc.vial.enable` → Vial con `QT_SCALE_FACTOR` (`misc.vial.qtScaleFactor`, default `2`).

## Gaming

### programs/gaming

`misc.gaming.enable` →
- Steam con sesión Gamescope;
- Gamescope (`capSysNice`) y GameMode;
- `hardware.graphics` de 32 bit.

## CLI (HM)

- **zsh**: autosugerencias, resaltado, starship y aliases de Nix (`nfu`, `nse`, `ngc`…). Incluye la función `gcai` para generar el mensaje de commit con Claude.
- **nvf**: Neovim con tema catppuccin mocha, LSP y treesitter (Nix, Bash, Lua, Markdown, TOML, YAML, JSON), telescope, neo-tree, gitsigns y movimiento j/k/l/ñ.
- **fastfetch · cava · cmatrix**: paleta Catppuccin fija.
- **git.nix / ssh.nix**: usuario git `0xg4ng` y `gh` como helper de credenciales. El bloque SSH `github.com` solo se crea en los hosts que tienen el secreto `github_ssh` (laptop).
