# Razer Blade 14 (2021, RZ09-0370): Ryzen 9 5900HX + RTX 3070 Mobile.
# Everything Razer-specific lives here; the shared base is ../common.nix.
{ pkgs, lib, ... }:

let
  # Headphone amp + headset mic fix for the Realtek ALC897 (subsystem 1a58:2014).
  # [pincfg]: declare pin 0x19 as the combo-jack mic (firmware marks it unconnected).
  # [verb]:   GPIO 0-2 mask/direction/data high to switch on the external headphone amp.
  # Loaded by the HDA patch loader; codecs that don't match the [codec] line ignore it.
  hpAmpFw = "razer-blade14-2021-hp-amp.fw";
  hpAmpFirmware =
    pkgs.writeTextFile {
      name = "razer-blade14-2021-hp-amp";
      destination = "/lib/firmware/${hpAmpFw}";
      text = ''
        [codec]
        0x10ec0897 0x1a582014 0

        [pincfg]
        0x19 0x03a1113c

        [verb]
        0x01 0x716 0x07
        0x01 0x717 0x07
        0x01 0x715 0x07
      '';
    }
    # Keep the file uncompressed so the patch loader finds it under its plain name.
    // {
      compressFirmware = false;
    };
in
{
  # Headphone jack and headset mic
  hardware.firmware = [ hpAmpFirmware ];
  boot.extraModprobeConfig = ''
    options snd-hda-intel patch=${hpAmpFw},${hpAmpFw},${hpAmpFw}
  '';

  # AMD iGPU + NVIDIA dGPU in PRIME offload mode
  hardware.amdgpu.initrd.enable = true;
  services.xserver.videoDrivers = [
    "amdgpu"
    "nvidia"
  ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement = {
      enable = true;
      finegrained = true;
    };
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      # lspci 0000:04:00.0 / 0000:01:00.0, in decimal
      amdgpuBusId = "PCI:4:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # NVIDIA caps each shader disk cache at 1 GiB and prunes past that, so DXVK/vkd3d games
  # with huge shader sets recompile and stutter every session. Steam's own
  # per-launch SKIP_CLEANUP isn't enough; it has to be set session-wide, together with a
  # bigger size (setting the size only for some apps makes the others shrink and wipe it).
  # https://github.com/ValveSoftware/steam-for-linux/issues/11392
  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "10737418240"; # 10 GiB
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  # The HDMI/DP ports are wired to the NVIDIA dGPU. When docked, render niri there so
  # frames for the external display aren't drawn on the iGPU and copied across (adds
  # latency). Undocked, leave niri on the iGPU so the dGPU can sleep.
  # niri picks its render device only at startup, so this is decided per login:
  # plugging in or unplugging mid-session takes effect at the next login.
  systemd.user.services.niri.serviceConfig.ExecStartPre = toString (
    pkgs.writeShellScript "niri-pick-render-device" ''
      out="$HOME/.config/niri/host.kdl"
      if grep -qx connected /sys/bus/pci/devices/0000:01:00.0/drm/card*/card*-*/status 2>/dev/null; then
        printf '%s\n' \
          '// Written by niri-pick-render-device at login: docked, rendering on the dGPU' \
          'debug {' \
          '    render-drm-device "/dev/dri/by-path/pci-0000:01:00.0-render"' \
          '}' > "$out"
      else
        echo '// Written by niri-pick-render-device at login: undocked, default render device' > "$out"
      fi
    ''
  );

  # Firmware for Intel AX210 Wi-Fi/Bluetooth and amdgpu
  hardware.enableRedistributableFirmware = true;

  # Keyboard/logo lighting (1532:0270)
  hardware.openrazer = {
    enable = true;
    users = [ "kaleb" ];
  };

  environment.systemPackages = with pkgs; [
    alsa-tools # hda-verb, for checking the headphone fix
    pciutils
    nvtop
    polychromatic # GUI/CLI for openrazer lighting
    powertop
  ];
}
