{ pkgs, config, ... }:
let
  userName = config.userConfiguration.name;
in
{
  virtualisation.docker.enable = true;
  virtualisation.docker.daemon.settings.registry-mirrors = [ "https://docker.arvancloud.ir" ];
  virtualisation.docker.daemon.settings.ipv6 = false;

  virtualisation.docker.rootless.daemon.settings.registry-mirrors = [ "https://docker.arvancloud.ir" ];
  virtualisation.docker.rootless.daemon.settings.ipv6 = false;
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
  # RootlessKit binds published ports on the host as the plain user: lower the
  # privileged-port threshold so 80/443 can be bound (0-79 stay root-only).
  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 80;

  virtualisation.docker.daemon.settings.data-root = "/var/lib/d22";
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      runAsRoot = true;
      swtpm.enable = true;
    };
  };
  programs.virt-manager.enable = true;
  home-manager.users.${userName} = {
    dconf.settings = {
      "org/virt-manager/virt-manager/connections" = {
        autoconnect = [ "qemu:///system" ];
        uris = [ "qemu:///system" ];
      };
    };
  };
  # environment.systemPackages = [ pkgs.vagrant ];
  users.users.${userName}.extraGroups = [ "libvirtd" ];

}
