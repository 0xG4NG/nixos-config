#!/usr/bin/env python3
"""Junta nodes.json (sale de extract.nix) + extra.json (lo que Nix no sabe:
sitio, posición en el mapa, hardware, nodos externos/planificados, enlaces)
y lo inyecta en template.html -> index.html.

    nix eval --impure --json --file infra-map/extract.nix > infra-map/nodes.json
    python3 infra-map/build.py
"""
import json, pathlib, subprocess

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent

# Qué significa cada servicio en el mapa (nombre visible + puertos típicos)
SERVICE_INFO = {
    "openssh": ("SSH", "22/tcp"),
    "sunshine": ("Sunshine (Moonlight)", "47984-48010 tcp/udp"),
    "syncthing": ("Syncthing", "22000 · GUI 8384"),
    "tor": ("Tor (cliente SOCKS5)", "9050 local"),
    "flatpak": ("Flatpak", ""),
    "tailscale": ("Tailscale", "41641/udp"),
    "greetd": ("greetd + tuigreet", ""),
    "power-profiles-daemon": ("power-profiles-daemon", ""),
    "udisks2": ("udisks2", ""),
    "uptime-kuma": ("Uptime Kuma", "3001"),
    "grafana": ("Grafana", "3000"),
    "prometheus": ("Prometheus", "9090"),
    "caddy": ("Caddy", "80/443"),
    "nginx": ("nginx", "80/443"),
    "jellyfin": ("Jellyfin", "8096"),
    "adguardhome": ("AdGuard Home", "53 · 3000"),
}


def first_ip(n):
    for addrs in (n.get("interfaces") or {}).values():
        if addrs:
            return addrs[0]
    for a in (n.get("nmProfiles") or {}).values():
        if a:
            return a
    return None


def main():
    extra = json.loads((HERE / "extra.json").read_text())
    nix = json.loads((HERE / "nodes.json").read_text())
    nodes = []

    for hid, n in sorted(nix.items()):
        ann = extra["hosts"].get(hid, {})
        fw = n.get("firewall") or {}
        iface = next(iter(n.get("interfaces") or {}), None)
        mode = "NetworkManager" if n.get("networkmanager") else "estática (networkd)"
        if n.get("networkmanager") and n.get("nmProfiles"):
            mode += " · perfil " + ", ".join(n["nmProfiles"])
        nodes.append({
            "id": hid, "name": n.get("hostName") or hid, "state": "nixos",
            "site": ann.get("site"), "kind": ann.get("kind", "server"),
            "gx": ann.get("gx", 0), "gy": ann.get("gy", 0),
            "ip": first_ip(n) or ann.get("ip") or "¿?",
            "net": mode, "iface": iface, "gateway": n.get("gateway"),
            "dns": n.get("nameservers") or [],
            "role": ann.get("role", ""), "hw": ann.get("hw", ""),
            "status": ann.get("status", ""),
            "stateVersion": n.get("stateVersion"),
            "services": [
                {"id": s, "name": SERVICE_INFO.get(s, (s, ""))[0],
                 "ports": SERVICE_INFO.get(s, ("", ""))[1]}
                for s in n.get("services") or []],
            "open": {
                "tcp": [str(p) for p in fw.get("tcp", [])] + fw.get("tcpRanges", []),
                "udp": [str(p) for p in fw.get("udp", [])] + fw.get("udpRanges", []),
            },
            "misc": n.get("misc") or [],
            "virt": list((n.get("virtualisation") or {}).keys()),
            "containers": n.get("containers") or [],
            "desktop": list((n.get("desktop") or {}).keys()),
            "secrets": n.get("secrets") or [],
            "notes": ann.get("notes", []),
            "issues": ann.get("issues", []),
            "files": [str(p.relative_to(ROOT)) for p in sorted((ROOT / "hosts" / hid).glob("*.nix"))],
        })

    for e in extra["external"]:
        nodes.append({"services": [], "open": {"tcp": [], "udp": []}, "misc": [],
                      "virt": [], "containers": [], "desktop": [], "secrets": [],
                      "notes": [], "issues": [], "files": [], **e})

    try:
        rev = subprocess.run(["git", "-C", str(ROOT), "log", "-1", "--format=%h · %cd",
                              "--date=format:%d/%m/%Y %H:%M"],
                             capture_output=True, text=True, check=True).stdout.strip()
    except Exception:
        rev = ""

    infra = {"repo": extra["repo"], "branch": extra["branch"], "rev": rev,
             "sites": extra["sites"], "nodes": nodes, "links": extra["links"]}
    blob = json.dumps(infra, ensure_ascii=False).replace("</", "<\\/")
    tpl = (HERE / "template.html").read_text()
    a, b = "/*INFRA*/", "/*END*/"
    i, j = tpl.index(a) + len(a), tpl.index(b)
    (HERE / "index.html").write_text(tpl[:i] + blob + tpl[j:])
    print(f"index.html: {len(nodes)} nodos, {len(infra['links'])} enlaces")


if __name__ == "__main__":
    main()
