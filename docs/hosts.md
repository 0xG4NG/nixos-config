# Hosts

Cada host vive en `hosts/<nombre>/` y se compone de:

| Fichero | Propósito |
|---------|-----------|
| `default.nix` | Qué módulos importa/activa, paquetes, servicios, home-manager, `stateVersion` |
| `disk.nix` / `disko.nix` | Layout de disco declarativo con disko |
| `hardware-configuration.nix` / `hardware.nix` | Módulos de kernel y microcódigo (generado por `nixos-generate-config`) |

---

## toledo

Sobremesa. AMD Ryzen 9 7950X, Radeon RX 9070 XT (RDNA 4), dos monitores 4K@144 Hz. La escala y la disposición de los monitores se configuran desde KDE.

### Disco

[`disk.nix`](../hosts/toledo/disk.nix) usa `disko.enableConfig = false`: el layout está **solo documentado** (ESP 1 G vfat + raíz ext4 1829 G + swap con el resto en `/dev/nvme0n1`), y los montajes reales salen de `hardware-configuration.nix` con UUIDs. Así se puede reinstalar con disko sin que cambie el sistema actual.

### Red

NetworkManager con perfil estático `static-eth` → `192.168.1.101/24`.

### Escritorio

- KDE Plasma 6 + SDDM + Flatpak (`misc.desktop`).
- `amdgpu` en initrd y como driver, gobernador `schedutil`.

### Módulos activados

| Área | Módulos |
|------|---------|
| Sistema | `misc.audio`, `misc.bluetooth`, `misc.desktop`, `misc.locale-es`, `misc.boot-systemd` (10 generaciones, timeout 15 s) |
| Gaming | `misc.gaming` (Steam + Gamescope + GameMode) |
| Teclado | `hardware.qmk` (udev para el TBK Mini `a8f8:1828`), `hardware.tbk-mini` (firmware + `tbk-mini-flash`), `misc.vial` |

Otros: podman (para distrobox), `programs.nix-ld`, OpenSSH sin contraseña y sin abrir firewall.

Paquetes sueltos: `nixos-anywhere`, `agenix`, `btop-rocm`, `htop`, `obsidian`, `vesktop`, `chromium`, `darktable`, `obs-studio`, `freecad`, `claude-code`, `distrobox`, `ilspycmd`, `ffmpeg`, `unzip`. El resto, por Flatpak/Discover.

### Secretos

- `g4ng_password` (vía `users/g4ng`).

`stateVersion = "25.11"`.

---

## laptop

Portátil con Intel UHD (`PCI:0:2:0`) + NVIDIA RTX 3060 (`PCI:1:0:0`).

### Disco

[`disko.nix`](../hosts/laptop/disko.nix): disko **gestiona** los montajes.

```
/dev/nvme0n1 (GPT)
├── ESP   1G   vfat → /boot (umask=0077)
└── luks  100% → cryptroot (allowDiscards)
    └── btrfs (compress=zstd, noatime)
        ├── @root → /
        ├── @home → /home
        ├── @nix  → /nix
        ├── @log  → /var/log
        └── @swap → /.swapvol (swapfile 16G)
```

`passwordFile = "/tmp/secret.key"` solo se usa durante la instalación (`nixos-anywhere --disk-encryption-keys /tmp/secret.key <fichero>`); en cada arranque se pide la contraseña de LUKS.

### Gráficos

Driver NVIDIA estable **propietario** (`open = false`), modesetting, PRIME **offload** (`nvidia-offload <app>` para usar la dGPU) y `powerManagement.finegrained` para apagar la 3060 cuando no se usa. `power-profiles-daemon` para la batería.

### Escritorio

KDE Plasma 6 + SDDM + Flatpak (`misc.desktop`). Dolphin, Ark y udisks2 vienen con Plasma.

### Módulos y extras

`misc.audio`, `misc.bluetooth`, `misc.desktop`, `misc.locale-es`, `misc.boot-systemd`. Steam, Wireshark, podman y `nix-ld` activados directamente. Paquetes: `obsidian`, `vesktop`, `google-chrome`, `claude-code`, `opencode`, `btop`, `ffmpeg`, `unzip`.

### Secretos

- `age.identityPaths` añade la clave SSH del host (se fusiona con la lista de `_common`).
- `g4ng_password` y `github_ssh` (clave privada SSH de GitHub, propiedad de `g4ng`, referenciada en `~/.ssh/config` por `users/g4ng/ssh.nix`).
- Es el único host cuya clave está en [`secrets.nix`](../secrets.nix).

`stateVersion = "26.05"`.

---

## router

Nodo headless del homelab (antes `xeon`/`servidor`). Estado WIP.

- `hardware-configuration.nix` es un placeholder vacío: se debe generar en la primera instalación (`nixos-anywhere --generate-hardware-config nixos-generate-config ./hosts/router/hardware-configuration.nix`).
- [`disk.nix`](../hosts/router/disk.nix): ESP 1 G + raíz ext4 en `/dev/nvme0n1`, gestionado por disko.
- Red estática en `eno1` → `192.168.1.100/24` sin NetworkManager.
- OpenSSH con `PasswordAuthentication = false`, `PermitRootLogin = "prohibit-password"` y puerto 22 abierto.
- Solo `misc.locale-es` y `misc.boot-systemd` (timeout 3 s). Sin audio, bluetooth ni escritorio.
- Home-manager solo con `dots/common.nix`.

`stateVersion = "25.11"`.

---

## Añadir un host nuevo

1. **Crear la carpeta** `hosts/<nombre>/` con al menos `default.nix`. Plantilla mínima:

   ```nix
   { ... }:
   {
     imports = [
       ./hardware-configuration.nix
       ./disk.nix
       ../../users/g4ng
     ];

     misc.locale-es.enable = true;
     misc.boot-systemd.enable = true;

     home-manager = {
       useGlobalPkgs       = true;
       useUserPackages     = true;
       backupFileExtension = "backup";
       users.g4ng.imports  = [ ../../users/g4ng/dots/common.nix ];
     };

     system.stateVersion = "26.05";
   }
   ```

2. **Perfil de red**: añadir una entrada en `profiles` de [`modules/network/default.nix`](../modules/network/default.nix) (`type = "networkmanager"` o `"static"` con `address`, `iface`, `prefix`, `gateway`).
3. **Disco**: escribir `disk.nix` para disko (revisa el dispositivo con `lsblk`).
4. **Secretos**: obtener la clave pública SSH del host (`ssh-keyscan <ip>` o `/etc/ssh/ssh_host_ed25519_key.pub`), añadirla en [`secrets.nix`](../secrets.nix) a los secretos que necesite y recifrar con `agenix -r`. Ver [secrets.md](secrets.md).
5. **Instalar**: `just install <nombre> root@<ip>` (ver [workflow.md](workflow.md#instalación-desde-cero)).
6. `git add` la carpeta nueva: los flakes ignoran los ficheros no rastreados por git.
