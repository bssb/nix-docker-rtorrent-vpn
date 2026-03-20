{
  description = "rTorrent Docker stack for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosModules.rtorrent = import ./modules/rtorrent.nix;
  };
}
