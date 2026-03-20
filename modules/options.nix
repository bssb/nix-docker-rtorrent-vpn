{ config, lib, pkgs, ... }:

let
  cfg = config.my.rtorrent;
in {
  options.my.rtorrent = {

    openvpnUser = lib.mkOption {
      type = lib.types.str;
      # default = no default currently
      description = "OpenVPN User";
    };

    openvpnPassword = lib.mkOption {
      type = lib.types.str;
      # default = no default currently
      description = "OpenVPN Password";
    };

    vpnServiceProvider = lib.mkOption {
      type = lib.types.str;
      default = "protonvpn";
      description = "Name of the VPN Provider (default is protonvpn)";
    };

    timeZone = lib.mkOption {
      type = lib.types.str;
      default = "America/New_York";
      description = "Time zone (default New York)";
    };

    rtorrentConfigDir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/rtorrent";
      description = "Directory to store rtorrent data, config, and passwords";
    };

    downloadDir = lib.mkOption {
      type = lib.types.str;
      # default = /home/user/Downloads/rtorrent
      description = "Directory to store rtorrent downloads";
    };
  };

  config = {
    virtualisation.oci-containers.containers."rtorrent-gluetun".environment = {
      "OPENVPN_USER" = cfg.openvpnUser;
      "OPENVPN_PASSWORD" = cfg.openvpnPassword;
      "VPN_SERVICE_PROVIDER" = cfg.vpnServiceProvider;
    };
    virtualisation.oci-containers.containers."rtorrent-rutorrent".environment = {
      "TZ" = cfg.timeZone;
    };
    virtualisation.oci-containers.containers."geoip-updater".environment = {
      "TZ" = cfg.timeZone;
    };
  };
}
