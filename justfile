# Gestión de NixOS con nh + just
# Uso: just <tarea>

# Logs de switch/deploy: un .log por ejecución + una fila en Historial.md (carpeta padre).
# Cambiable con NIXOS_LOG_DIR=/otra/ruta just switch
hostname := `hostname`
logdir   := env_var_or_default("NIXOS_LOG_DIR", env_var("HOME") + "/Documentos/Vaul-Obsidian/NixOS/logs")

default:
    @just --list

# Aplicar configuración del host actual (con log)
switch:
    @just _run switch {{hostname}} nh os switch .

# Construir sin activar (sin sudo)
build:
    nh os build .

# Preview de cambios sin aplicar
dry-run:
    nh os build . --dry

# Despliegue inicial en una máquina nueva (formatea disco e instala desde cero)
# Uso: just install servidor root@192.168.1.x
install host target:
    nixos-anywhere --flake .#{{host}} {{target}}

# Aplicar configuración en un host remoto ya instalado (requiere SSH, con log)
# Uso: just deploy router 192.168.1.100
deploy host target=host:
    @just _run deploy {{host}} nixos-rebuild switch --flake .#{{host}} --target-host g4ng@{{target}} --sudo --ask-sudo-password

# Activar en remoto SIN hacerlo permanente: si se pierde el acceso, reiniciar vuelve a la generación anterior
# Uso: just deploy-test router 192.168.1.100
deploy-test host target=host:
    @just _run deploy-test {{host}} nixos-rebuild test --flake .#{{host}} --target-host g4ng@{{target}} --sudo --ask-sudo-password

# Interno: ejecuta un comando guardando la salida en logdir y añadiendo una fila a Historial.md
[private]
_run kind host +cmd:
    #!/usr/bin/env bash
    set -uo pipefail
    dir="{{logdir}}"
    mkdir -p "$dir"
    commit=$(git rev-parse --short HEAD)
    dirty=""
    [ -n "$(git status --porcelain)" ] && dirty=" (+cambios sin commit)"
    file="$dir/$(date +%F_%H%M%S)-$$_{{kind}}_{{host}}_${commit}.log"
    {
      echo "# {{kind}} · {{host}} · commit ${commit}${dirty} · $(date -Is)"
      echo "\$ {{cmd}}"
      echo
    } > "$file"
    {{cmd}} 2>&1 | tee -a "$file"
    rc=${PIPESTATUS[0]}
    echo "# exit code: $rc" >> "$file"
    hist="$(dirname "$dir")/Historial.md"
    if [ ! -f "$hist" ]; then
      printf '# Historial de despliegues\n\nGenerado por `just switch` / `just deploy`. Logs en `logs/`.\n\n| Fecha | Acción | Host | Commit | Estado | Log |\n|---|---|---|---|---|---|\n' > "$hist"
    fi
    estado=$([ "$rc" -eq 0 ] && echo "✅" || echo "❌ ($rc)")
    echo "| $(date '+%F %H:%M') | {{kind}} | {{host}} | \`${commit}\`${dirty} | ${estado} | [log](logs/$(basename "$file")) |" >> "$hist"
    echo "Log: $file"
    exit "$rc"

# Formatear código Nix (requiere: nix develop)
fmt:
    deadnix --edit .
    nixfmt .

# Limpiar generaciones antiguas del sistema y store
clean:
    sudo nix-collect-garbage --delete-older-than 14d
    nix store optimise

# Ver diferencias entre la generación actual y la nueva (sin aplicar)
diff:
    nh os build . && nix run nixpkgs#nvd -- diff /run/current-system result

# Editar (o crear) un secreto cifrado con sops
# Uso: just secret toledo     -> edita secrets/toledo.yaml
#      just secret common
secret name:
    sops secrets/{{name}}.yaml

# Actualizar todos los inputs del flake
update:
    nix flake update

# Actualizar un input específico
# Uso: just update-input nixpkgs
update-input input:
    nix flake update {{input}}

# ───────────────── TBK Mini ──────────────────
# Solo compila el firmware del TBK Mini sin flashear.
# Útil tras editar modules/hardware/tbk-mini/keymap/*.
tbk-build:
    nix build --no-link --print-out-paths \
      '.#nixosConfigurations.toledo.config.environment.systemPackages' \
      > /dev/null
    tbk-mini-flash | awk '/Firmware:/ { print $2 }'

# Regenera el mapa de infra (infra-map/index.html) desde las configs
map:
    nix eval --impure --json --file infra-map/extract.nix > infra-map/nodes.json.tmp
    mv infra-map/nodes.json.tmp infra-map/nodes.json
    nix run nixpkgs#python3 -- infra-map/build.py

# Flashea una mitad del TBK Mini.
# 1. Pon la mitad en bootloader (combo QK_BOOT o doble-tap reset físico)
# 2. Corre este comando; espera hasta 30s al volumen RPI-RP2, monta, copia y sync.
# Uso: just tbk-flash    (repite para la otra mitad)
tbk-flash:
    #!/usr/bin/env bash
    set -euo pipefail
    FW=$(tbk-mini-flash | awk '/Firmware:/ { print $2; exit }')
    if [ ! -f "$FW" ]; then
      echo "No encontré el firmware ($FW)" >&2
      exit 1
    fi
    echo "Firmware: $FW"
    echo "Esperando al volumen RPI-RP2 (pulsa reset o el combo QK_BOOT)…"
    DEV=""
    for _ in $(seq 1 60); do
      DEV=$(lsblk -rno NAME,LABEL | awk '$2 == "RPI-RP2" { print "/dev/" $1; exit }')
      [ -n "$DEV" ] && break
      sleep 0.5
    done
    if [ -z "$DEV" ]; then
      echo "No se detectó ninguna mitad en 30s. Aborto." >&2
      exit 1
    fi
    echo "Detectado: $DEV"
    sudo mkdir -p /mnt/rpi
    sudo mount "$DEV" /mnt/rpi
    sudo cp "$FW" /mnt/rpi/
    sync
    sudo umount /mnt/rpi 2>/dev/null || true
    echo "OK — la mitad se reinicia sola. Si queda otra, repite: just tbk-flash"
