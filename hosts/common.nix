# Shared base for all hosts (thinkpad, blade): nix settings, user, boot,
# locale/keyboard, gaming and laptop services. The graphical session lives in
# ./modules/desktop.nix.
{ pkgs, ... }:

{
  imports = [ ./modules/desktop.nix ];

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "kaleb"
        "@wheel"
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };
  };

  nixpkgs.config.allowUnfree = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "de";
  services.xserver.xkb.layout = "de";

  services.xserver.enable = false;

  users.users.kaleb = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "dialout"
    ];
    shell = pkgs.zsh;
  };

  security.sudo.wheelNeedsPassword = false;
  programs.zsh.enable = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    brightnessctl
    acpi
    lm_sensors
  ];

  programs.steam = {
    enable = true;

    protontricks.enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.bluetooth.enable = true;

  services.acpid.enable = true;
  services.upower.enable = true;
  services.resolved.enable = true;

  # PlatformIO udev rules: flash Arduino/ESP32 boards without root
  services.udev.packages = with pkgs; [
    platformio-core.udev
  ];
}
