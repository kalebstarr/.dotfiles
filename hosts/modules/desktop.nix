{ config, pkgs, ... }:

{
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
  ];

  environment.systemPackages = with pkgs; [
    playerctl
    pavucontrol
    pamixer
    xwayland-satellite
    papirus-icon-theme
    bibata-cursors
    piper
  ];

  # Logitech G502 X Plus: ratbagd/Piper write DPI, buttons and lighting to the
  # mouse's onboard memory; Solaar handles the Lightspeed receiver and battery.
  services.ratbagd.enable = true;

  programs = {
    niri.enable = true;
    dux-shell.enable = true;
    dux-search.enable = true;
    dux-files = {
      enable = true;
      portal.enable = true;
    };
    openvpn3.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
  };

  services.displayManager.dux-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = config.users.users.kaleb.home;
  };

  xdg.portal = {
    enable = true;
    config.common.default = [
      "gnome"
      "gtk"
    ];
    config.niri."org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];
    extraPortals = [
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  services.gnome.gnome-keyring.enable = true;

  # Mount removable drives (e.g. NTFS external SSDs) without sudo
  services.udisks2.enable = true;
  boot.supportedFilesystems = [ "ntfs" ];

  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  security.rtkit.enable = true;
}
