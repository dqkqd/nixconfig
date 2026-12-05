{
  pkgs ? let
    lock = builtins.fromJSON (builtins.readFile ./flake.lock);
    nixpkgsLocked = lock.nodes.${lock.nodes.root.inputs.nixpkgs}.locked;
  in
    import (builtins.fetchTarball {
      url = "https://github.com/NixOS/nixpkgs/archive/${nixpkgsLocked.rev}.tar.gz";
      sha256 = nixpkgsLocked.narHash;
    }) {},
}:
pkgs.mkShellNoCC {
  packages = with pkgs; [
    # existing
    tombi
    vscode-langservers-extracted
    prettierd
    jq

    # formatting
    alejandra
    treefmt
    biome
    prettier
    stylua
    taplo
    shfmt

    # linting
    statix
    deadnix
    gitleaks
    markdownlint-cli2
    shellcheck
    typos
    # typescript
    nodejs
    typescript
    eslint
    # local ci testing
    act

    just
  ];
}
