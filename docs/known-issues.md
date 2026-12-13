# Problemas conocidos y pendientes

Revisado tras la limpieza a KDE en diciembre de 2026. Los tres hosts evalúan y construyen.

## Secretos

- **toledo y router no tienen clave en `secrets.nix`.** Solo pueden descifrar `g4ng_password` si tienen la clave `admin` en `/etc/age/keys.txt`. Si no, con `mutableUsers = false`, `g4ng` se queda sin contraseña y solo se entra por SSH con clave.
- `github_ssh` solo existe en laptop. En los demás hosts, `ssh.nix` no crea el bloque `github.com`.

## Red

- `modules/network` hace `profiles.${hostName}` sin valor por defecto: un host nuevo sin entrada falla al evaluar.
- `router` añade `g4ng` al grupo `networkmanager`, que no existe en ese host.

## justfile

- `tbk-build` hace `nix build` sobre una lista; lo correcto sería `nix build .#firmware`.

## Teclado

- Las macros de tildes del TBK Mini asumen el layout `us` `altgr-intl`, pero los hosts usan `es`.
- `TAPPING_FORCE_HOLD` está obsoleto en QMK reciente (sustituido por `QUICK_TAP_TERM 0`).

## Avisos de evaluación

- `services.pipewire.jack.enable` está marcado como obsoleto en nixpkgs.
- home-manager avisa de que los valores por defecto de `programs.ssh` desaparecerán (`enableDefaultConfig`).
