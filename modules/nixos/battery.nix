{ ... }: {
  services.upower.enable = true; # TODO: update `batt` alias
  home-manager.users.felix.home.shellAliases.batt = "cat /sys/class/power_supply/BAT*/capacity";
}
