{ pkgs, ... }: {
  programs.driftwm.enable = true;
  environment.gnome.excludePackages = [ pkgs.nautilus ];
  environment.systemPackages = with pkgs.kdePackages; [ pkgs.brightnessctl pkgs.fuzzel pkgs.swaylock dolphin kio-extras kio-fuse kdegraphics-thumbnailers ];
  qt = { enable = true; platformTheme = "gnome"; style = "adwaita"; };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.pluseight = { pkgs, lib, ... }: {
      home.stateVersion = "26.11";
      xdg.configFile."driftwm/config.toml".source = ./driftwm.toml;
      home.activation.dolphinDefault = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${pkgs.xdg-utils}/bin/xdg-mime default org.kde.dolphin.desktop inode/directory
      '';
      dconf.settings."org/gnome/desktop/peripherals/touchpad" = {
        tap-to-click = true;
        natural-scroll = true;
        speed = 0.15;
      };
    };
  };
}
