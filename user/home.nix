{
  config,
  pkgs,
  inputs,
  username,
  ...
}: {
  imports = [
    ./firefox.nix
    ./gh.nix
    ./git.nix
    ./opencode.nix
    ./pi
    ./sway.nix
    ./tmux.nix
    ./zsh.nix
  ];
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = username;
  home.homeDirectory = "/home/${username}";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # packages
  home.packages = with pkgs; [
    # secrets
    age
    sops

    brightnessctl
    just
    uv

    kdePackages.okular

    # fonts
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.fira-code
    font-awesome
    source-han-sans
    source-han-serif

    # wayland
    wl-clipboard
    slurp
    grim

    # nvim
    inputs.nvim-nixos.packages.${pkgs.stdenv.hostPlatform.system}.default

    (anki.withAddons [
      ankiAddons.passfail2
      ankiAddons.review-heatmap
      ankiAddons.anki-connect
      # ankiAddons.local-audio-yomichan
    ])
    mpv

    xdg-utils

    dufs

    # agents tools
    tree
    jq

    foliate

    imagemagick
  ];

  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "latte";
    firefox.enable = false;
  };

  programs.zathura.enable = true;
  programs.dbeaver.enable = true;
  programs.yazi.enable = true;
  programs.eza.enable = true;
  programs.bat.enable = true;
  programs.zoxide.enable = true;
  programs.fzf.enable = true;
  programs.gpg.enable = true;
  programs.fuzzel.enable = true;
  programs.fd.enable = true;
  programs.ripgrep.enable = true;
  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "FiraCode Nerd Font Mono";
      keybind = [
        # https://pi.dev/docs/latest/terminal-setup#ghostty
        "alt+backspace=text:\\x1b\\x7f"
      ];
    };
  };
  programs.obsidian = {
    enable = true;
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  programs.discord.enable = true;
  programs.starship = {
    enable = true;
    presets = ["nerd-font-symbols"];
  };
  services.mako.enable = true;
  services.syncthing.enable = true;
  xdg.enable = true;
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";
    };
  };
  xdg.autostart.enable = true;
  home.sessionVariables = {
    EDITOR = "nvim";
    # fcitx5
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
  };
  # expiring
  services.home-manager = {
    autoExpire = {
      enable = true;
      frequency = "weekly";
      store.cleanup = true;
      timestamp = "-7 days";
    };
  };

  xdg.configFile = {
    ".cabal/config" = {
      # https://cabal.readthedocs.io/en/3.4/nix-integration.html
      text = "nix: True";
      force = true;
    };
  };

  sops = {
    age.keyFile = "/var/lib/sops-nix/keys.txt";
    defaultSopsFile = ../secrets/secrets.yaml;

    secrets.npm_token = {};
    templates."npmrc" = {
      content = ''
        //registry.npmjs.org/:_authToken=${config.sops.placeholder.npm_token}
      '';
      path = "${config.home.homeDirectory}/.npmrc";
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
