{ ... }:

# cmatrix solo acepta colores ANSI con nombre, no hex; el tono final lo pone
# el esquema de colores de la terminal.
{
  programs.zsh.shellAliases = {
    cmatrix = "cmatrix -C blue";
  };
}
