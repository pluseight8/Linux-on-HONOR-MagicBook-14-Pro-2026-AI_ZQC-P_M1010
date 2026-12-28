{ pkgs, lib, ... }: {
  # Mutter sends BT.2100 PQ to Xe via DRM. No debugfs writes.
  environment.etc."xdg/monitors.xml".source = ./monitors.xml;
  boot.kernelModules = [ "i2c-dev" "uhid" "hid-multitouch" ];
  services.udev.extraRules = ''
    SUBSYSTEM=="i2c-dev", KERNELS=="0000:00:15.1", SYMLINK+="honorpad", TAG+="systemd"
    SUBSYSTEM=="i2c-dev", KERNELS=="0000:00:15.2", SYMLINK+="honorscreen", TAG+="systemd"
    SUBSYSTEM=="gpio", KERNEL=="gpiochip*", KERNELS=="INTC10BC:02", SYMLINK+="honorgpio", TAG+="systemd"
  '';
  systemd.services = lib.genAttrs [ "honor-touchpad" "honor-touchscreen" ] (name:
    let
      pad = name == "honor-touchpad";
      bus = if pad then "honorpad" else "honorscreen";
      devices = [ "dev-${bus}.device" "dev-honorgpio.device" ];
      driver = pkgs.runCommandCC "honor-hid-m1230" {} ''
        mkdir -p "$out/bin"
        $CC -std=gnu17 -O2 -Wall -Wextra -Werror ${./honor-hid.c} -o "$out/bin/honor-hid"
      '';
    in {
      description = "HONOR M1230 HID transport for ${name}";
      wantedBy = [ "multi-user.target" ];
      requires = devices;
      after = devices ++ [ "systemd-modules-load.service" "systemd-udev-trigger.service" ];
      unitConfig = {
        ConditionKernelCommandLine = "!honor.no_input";
        StartLimitIntervalSec = 60;
        StartLimitBurst = 4;
      };
      serviceConfig = {
        ExecStart = "${driver}/bin/honor-hid ${if pad then "pad" else "screen"}";
        Restart = "on-failure";
        RestartSec = 3;
        RestartPreventExitStatus = [ 2 3 4 5 6 ];
        DevicePolicy = "closed";
        DeviceAllow = [ "/dev/${bus} rw" "/dev/honorgpio r" "/dev/uhid rw" ];
        NoNewPrivileges = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        PrivateNetwork = true;
        CapabilityBoundingSet = "";
      };
    });
  services.fprintd = {
    enable = true;
    enablePam = false;
    package = import ./fingerprint.nix { inherit pkgs lib; };
  };
  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = [ pkgs.intel-media-driver ];
    };
  };
  boot.initrd.luks.devices."luks-REPLACE-LUKS-UUID".allowDiscards = true;
  services.power-profiles-daemon.enable = true;
  services.libinput = {
    enable = true;
    touchpad = { tapping = true; naturalScrolling = true; accelProfile = "adaptive"; };
  };
}
