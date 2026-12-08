{ pkgs, ... }:

{
  imports = [
    ./modules/shell/zsh.nix
    ./modules/shell/starship.nix
    ./modules/shell/fzf.nix
    ./modules/shell/zoxide.nix
    ./modules/shell/direnv.nix
    ./modules/shell/scripts.nix
    ./modules/git.nix
    ./modules/ssh.nix
    ./modules/tmux.nix
    ./modules/esp32.nix

    ./modules/terminal/ghostty.nix

    ./modules/desktop/niri.nix
    ./modules/desktop/dux.nix

    ./modules/nixvim
  ];

  home = {
    username = "kaleb";
    homeDirectory = "/home/kaleb";
    stateVersion = "26.05";

    packages = with pkgs; [
      # CLI
      htop
      fastfetch
      yazi
      ripgrep
      fd
      lazygit
      devenv
      python3
      proton-pass-cli
      proton-drive-cli
      bubblewrap

      # Desktop
      brave-origin
      obsidian
      discord
      proton-vpn
      papirus-folders

      base16-schemes
    ];

    sessionPath = [ "$HOME/.local/bin" ];

    sessionVariables = {
      PROTON_PASS_LINUX_KEYRING = "dbus";
      USE_BUILTIN_RIPGREP = "0";
    };
  };

  programs.home-manager.enable = true;
}
