# infra-map

Mapa isométrico interactivo de la infra, generado desde este flake.

```sh
nix eval --impure --json --file infra-map/extract.nix > infra-map/nodes.json
python3 infra-map/build.py        # escribe infra-map/index.html
```

- `extract.nix`: evalúa cada `nixosConfiguration` (IPs, firewall, servicios, `misc.*`, secretos…).
- `extra.json`: lo que Nix no sabe: sitio, posición en la isla (`gx`/`gy`), hardware, problemas, nodos externos/planificados y enlaces.
- `template.html`: la página; `build.py` inyecta los datos entre `/*INFRA*/` y `/*END*/`.

Para publicarlo en GitHub Pages, sube `index.html` desde una Action tras el `nix eval`.
