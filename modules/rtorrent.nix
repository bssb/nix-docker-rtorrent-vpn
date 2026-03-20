{ pkgs, lib, ... }:
{
  # Runtime
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };
  virtualisation.oci-containers.backend = "docker";

  # Containers
  virtualisation.oci-containers.containers."geoip-updater" = {
    auto-start = false;
    image = "crazymax/geoip-updater:latest";
    environment = {
      "DOWNLOAD_PATH" = "/data";
      "EDITION_IDS" = "GeoLite2-City,GeoLite2-Country";
      "LICENSE_KEY" = #censored
      "LOG_JSON" = "false";
      "LOG_LEVEL" = "info";
      "SCHEDULE" = "0 0 * * 0";
      # "TZ" = "America/New_York"; #option
    };
    volumes = [
      "${cfg.rtorrentConfigDir}/data/geoip:/data:rw" #option
    ];
    log-driver = "journald";
    extraOptions = [
      "--network-alias=geoip-updater"
      "--network=rtorrent_default"
    ];
  };
  systemd.services."docker-geoip-updater" = {
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
      RestartMaxDelaySec = lib.mkOverride 90 "1m";
      RestartSec = lib.mkOverride 90 "100ms";
      RestartSteps = lib.mkOverride 90 9;
    };
    after = [
      "docker-network-rtorrent_default.service"
    ];
    requires = [
      "docker-network-rtorrent_default.service"
    ];
    partOf = [
      "docker-rtorrent-root.target"
    ];
    wantedBy = [
      "docker-rtorrent-root.target"
    ];
  };
  virtualisation.oci-containers.containers."rtorrent-gluetun" = {
    auto-start = false;
    image = "qmcgaw/gluetun";
    environment = {
      "PORT_FORWARD_ONLY" = "on";
      "VPN_PORT_FORWARDING" = "on";
      "VPN_SERVICE_PROVIDER" = "protonvpn"; #option
      "VPN_TYPE" = "openvpn";
    };
    ports = [
      "8001:8000/tcp"
      "8002:8002/tcp"
      "8080:8080/tcp"
      "9000:9000/tcp"
    ];
    log-driver = "journald";
    extraOptions = [
      "--cap-add=NET_ADMIN"
      "--device=/dev/net/tun:/dev/net/tun:rwm"
      "--network-alias=gluetun"
      "--network=rtorrent_default"
    ];
  };
  systemd.services."docker-rtorrent-gluetun" = {
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
      RestartMaxDelaySec = lib.mkOverride 90 "1m";
      RestartSec = lib.mkOverride 90 "100ms";
      RestartSteps = lib.mkOverride 90 9;
    };
    after = [
      "docker-network-rtorrent_default.service"
    ];
    requires = [
      "docker-network-rtorrent_default.service"
    ];
    partOf = [
      "docker-rtorrent-root.target"
    ];
    wantedBy = [
      "docker-rtorrent-root.target"
    ];
  };
  virtualisation.oci-containers.containers."rtorrent-rutorrent" = {
    auto-start = false;
    image = "crazymax/rtorrent-rutorrent:latest";
    environment = {
      "AUTH_DELAY" = "0s";
      "LOG_ACCESS" = "true";
      "LOG_IP_VAR" = "remote_addr";
      "MAX_FILE_UPLOADS" = "50";
      "MEMORY_LIMIT" = "256M";
      "OPCACHE_MEM_SIZE" = "128";
      "PGID" = "1000";
      "PUID" = "1000";
      "REAL_IP_FROM" = "0.0.0.0/32";
      "REAL_IP_HEADER" = "X-Forwarded-For";
      "RT_DHT_PORT" = "6881";
      "RT_INC_PORT" = "52837"; #option
      "RT_LOG_EXECUTE" = "false";
      "RT_LOG_LEVEL" = "info";
      "RT_LOG_XMLRPC" = "false";
      "RUTORRENT_AUTHBASIC_STRING" = "ruTorrent restricted access";
      "RUTORRENT_PORT" = "8080"; #option
      "RU_DO_DIAGNOSTIC" = "true";
      "RU_FORBID_USER_SETTINGS" = "false";
      "RU_HTTP_TIME_OUT" = "30";
      "RU_HTTP_USER_AGENT" = "Mozilla/5.0 (Windows NT 6.0; WOW64; rv:12.0) Gecko/20100101 Firefox/12.0";
      "RU_HTTP_USE_GZIP" = "true";
      "RU_LOCALE" = "UTF8";
      "RU_LOG_FILE" = "/data/rutorrent/rutorrent.log";
      "RU_LOG_RPC_CALLS" = "false";
      "RU_LOG_RPC_FAULTS" = "true";
      "RU_OVERWRITE_UPLOADED_TORRENTS" = "false";
      "RU_PHP_GZIP_LEVEL" = "2";
      "RU_PHP_USE_GZIP" = "false";
      "RU_RPC_TIME_OUT" = "5";
      "RU_SAVE_UPLOADED_TORRENTS" = "true";
      "RU_SCHEDULE_RAND" = "10";
      "TZ" = "America/New_York"; #option (pre existing)
      "UPLOAD_MAX_SIZE" = "16M";
      "WAN_IP_CMD" = "false";
      "WEBDAV_AUTHBASIC_STRING" = "WebDAV restricted access";
      "WEBDAV_PORT" = "9000";
      "XMLRPC_AUTHBASIC_STRING" = "rTorrent XMLRPC restricted access";
      "XMLRPC_PORT" = "8002";
    };
    volumes = [
      "${cfg.rtorrentConfigDir}/data:/data:rw"
      "${cfg.rtorrentConfigDir}/passwd:/passwd:rw"
      "${cfg.downloadDir}:/downloads:rw"
    ];
    dependsOn = [
      "rtorrent-gluetun"
    ];
    log-driver = "journald";
    extraOptions = [
      "--network=container:rtorrent-gluetun"
    ];
  };
  systemd.services."docker-rtorrent-rutorrent" = {
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
      RestartMaxDelaySec = lib.mkOverride 90 "1m";
      RestartSec = lib.mkOverride 90 "100ms";
      RestartSteps = lib.mkOverride 90 9;
    };
    partOf = [
      "docker-rtorrent-root.target"
    ];
    wantedBy = [
      "docker-rtorrent-root.target"
    ];
  };
  virtualisation.oci-containers.containers."rtorrent-rutorrent-logs" = {
    auto-start = false;
    image = "bash";
    volumes = [
      "${cfg.rtorrentConfigDir}/log:/log:rw" #option
    ];
    cmd = [ "bash" "-c" "tail -f /log/*.log" ];
    dependsOn = [
      "rtorrent-rutorrent"
    ];
    log-driver = "journald";
    extraOptions = [
      "--network=none"
    ];
  };
  systemd.services."docker-rtorrent-rutorrent-logs" = {
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
      RestartMaxDelaySec = lib.mkOverride 90 "1m";
      RestartSec = lib.mkOverride 90 "100ms";
      RestartSteps = lib.mkOverride 90 9;
    };
    partOf = [
      "docker-rtorrent-root.target"
    ];
    wantedBy = [
      "docker-rtorrent-root.target"
    ];
  };

  # Networks
  systemd.services."docker-network-rtorrent_default" = {
    path = [ pkgs.docker ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStop = "docker network rm -f rtorrent_default";
    };
    script = ''
      docker network inspect rtorrent_default || docker network create rtorrent_default
    '';
    partOf = [ "docker-rtorrent-root.target" ];
    wantedBy = [ "docker-rtorrent-root.target" ];
  };

  # Root service
  # When started, this will automatically create all resources and start
  # the containers. When stopped, this will teardown all resources.
  systemd.targets."docker-rtorrent-root" = {
    unitConfig = {
      Description = "rtorrent Docker stack";
    };
    wantedBy = [ "multi-user.target" ];
  };
}
