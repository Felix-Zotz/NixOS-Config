{ pkgs, hostName, lib, ... }:
let
  flake = "~/.config/nixos#${hostName}";
  isWorkstationServer = hostName == "Workstation-Server";
  aiScript = pkgs.writeText "zsh-ai-llama.zsh" (
    lib.replaceStrings
      [
        "@CURL@"
        "@JQ@"
        "@ZSH_AI_PLUGIN@"
      ]
      [
        "${pkgs.curl}/bin/curl"
        "${pkgs.jq}/bin/jq"
        "${pkgs.zsh-ai}/share/zsh-ai/zsh-ai.plugin.zsh"
      ]
      (builtins.readFile ./zsh/ai.zsh)
  );
in
{
  programs = {
    bash.enable = true;
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion = {
        enable = true;
        strategy = [
          "history"
          "completion"
        ];
        highlight = "fg=8";
      };
      syntaxHighlighting.enable = true;
      history = {
        size = 100000;
        save = 100000;
        share = true;
        extended = true;
        ignoreDups = true;
        ignoreSpace = true;
      };
      setOptions = [
        "INTERACTIVE_COMMENTS"
        "NO_BEEP"
      ];
      initContent = lib.mkOrder 960 (
        ''
          # Keep completion menus navigable and the prompt dynamic.
          setopt auto_menu prompt_subst
        ''
        + lib.optionalString isWorkstationServer ''
          source ${aiScript}
        ''
      );
    };
    starship = {
      enable = true;
      enableZshIntegration = true;
    };
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    bat
    ddcutil
    spotify-player
    pulseaudio
    tmux
    coreutils
    curl
    jq
  ];
  services.playerctld.enable = true;

  programs.home-manager.enable = true;

  home.shellAliases = {
    down = "systemctl poweroff";
    sus = "systemctl suspend";
    nix_update = "nix flake update --flake ~/.config/nixos";
    nix_build = "sudo nixos-rebuild build --flake ${flake}";
    nix_switch = "sudo nixos-rebuild switch --flake ${flake}";
    nix_dry-run = "sudo nixos-rebuild dry-run --flake ${flake}";
    nix_test = "sudo nixos-rebuild test --flake ${flake}";
  };
}
