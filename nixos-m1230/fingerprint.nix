{ pkgs, lib }:
let
  rev = "2d7c5277de08c6b29b3fac7447f17a516fbc4d1c";
  driver = pkgs.libfprint.overrideAttrs (old: {
    version = "1.94.10-sdcp-05aa";
    src = pkgs.fetchurl {
      name = "sdcp.tar.gz";
      url = "https://gitlab.freedesktop.org/libfprint/libfprint/-/archive/${rev}/libfprint-${rev}.tar.gz";
      hash = "sha256-H3hjVxwRej5XNDjZRhzvPFdSvw8iK+wKwfXKQNr7Gp0=";
    };
    postPatch = old.postPatch + "\nsed -i '/usb:v1C7Ap05A5/a usb:v1C7Ap05AA*' data/autosuspend.hwdb\n";
    patches = map (name: ./patches + "/${name}")
      (lib.filter (lib.hasSuffix ".patch") (builtins.attrNames (builtins.readDir ./patches)));
  });
in pkgs.fprintd.override { libfprint = driver; }
