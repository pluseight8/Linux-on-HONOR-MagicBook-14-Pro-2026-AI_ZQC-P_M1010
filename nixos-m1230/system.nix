{ pkgs, ... }: {
  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    optimise.automatic = true;
    gc = { automatic = true; dates = "weekly"; options = "--delete-older-than 120d"; };
  };
  boot.loader.systemd-boot.configurationLimit = 8;
  boot.loader.timeout = 0;
  networking.firewall.enable = true;
  zramSwap = { enable = true; memoryPercent = 25; algorithm = "zstd"; };
  services.fstrim.enable = true;
  services.flatpak.enable = true;
  systemd.services.flathub = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      ${pkgs.flatpak}/bin/flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    '';
  };
  programs.appimage = { enable = true; binfmt = true; };
  programs.nix-ld.enable = true;
  programs.steam.enable = true;
  environment.systemPackages = [ pkgs.heroic ];
}
