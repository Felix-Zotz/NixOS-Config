{ pkgs, ... }:
let
  projectDir = "/srv/agent-projects";
  stateDir = "/var/lib/opencode";

  opencodeConfig = (pkgs.formats.json { }).generate "opencode-sandbox.json" {
    "$schema" = "https://opencode.ai/config.json";

    autoupdate = false;
    model = "openrouter/~deepseek/deepseek-flash-latest";

    provider = {
      "llama-cpp" = {
        npm = "@ai-sdk/openai-compatible";
        name = "llama.cpp";
        options.baseURL = "http://127.0.0.1:8012/v1";
        models."Qwen4-35B" = {
          name = "Qwen4 35B-A3B";
          limit = {
            context = 65536;
            output = 8192;
          };
        };
      };
      openrouter.options.apiKey = "{env:OPENROUTER_API_KEY}";
    };

    mcp.servers.tavily = {
      type = "remote";
      url = "https://mcp.tavily.com/mcp/";
      oauth = false;
      headers.Authorization = "Bearer {env:TAVILY_API_KEY}";
    };

    permissions = [
      {
        action = "*";
        resource = "*";
        effect = "allow";
      }
    ]
    ++ [
      {
        action = "read";
        resource = "**/.env*";
        effect = "deny";
      }
      {
        action = "read";
        resource = "*.env*";
        effect = "deny";
      }
      {
        action = "read";
        resource = "**/*.pem";
        effect = "deny";
      }
      {
        action = "read";
        resource = "*.pem";
        effect = "deny";
      }
      {
        action = "read";
        resource = "/proc/*/environ";
        effect = "deny";
      }
      {
        action = "read";
        resource = "/etc/opencode/*";
        effect = "deny";
      }
      {
        action = "read";
        resource = "/var/lib/opencode/*";
        effect = "deny";
      }
      {
        action = "shell";
        resource = "git push*";
        effect = "deny";
      }
      {
        action = "external_directory";
        resource = "*";
        effect = "deny";
      }
      {
        action = "external_directory";
        resource = "/tmp";
        effect = "allow";
      }
      {
        action = "external_directory";
        resource = "/tmp/**";
        effect = "allow";
      }
    ];
  };
in
{
  users.users.opencode = {
    isSystemUser = true;
    group = "opencode";
    home = stateDir;
  };
  users.groups.opencode = { };

  systemd.tmpfiles.rules = [
    "d ${projectDir} 0750 opencode opencode -"
    "Z ${projectDir} - opencode opencode -"
    "d /etc/opencode 0750 root root -"
  ];

  systemd.services.opencode-web = {
    description = "OpenCode server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    path = with pkgs; [
      bashInteractive
      clang
      coreutils
      curl
      deadnix
      diffutils
      fd
      file
      gawk
      gcc
      git
      gnumake
      gnutar
      gzip
      jq
      nix
      nixfmt
      nodejs
      patch
      pkg-config
      procps
      python3
      ripgrep
      ruff
      statix
      unzip
      uv
      which
      xz
      yq-go
      zip
    ];

    serviceConfig = {
      ExecStart = "${pkgs.opencode}/bin/opencode serve --hostname 127.0.0.1 --port 4096";

      User = "opencode";
      Group = "opencode";
      StateDirectory = "opencode";
      StateDirectoryMode = "0700";
      WorkingDirectory = projectDir;

      Environment = [
        "HOME=${stateDir}"
        "XDG_CONFIG_HOME=${stateDir}/.config"
        "XDG_DATA_HOME=${stateDir}/.local/share"
        "XDG_CACHE_HOME=${stateDir}/.cache"
        "OPENCODE_CONFIG=${opencodeConfig}"
        "OPENCODE_DISABLE_AUTOUPDATE=true"
        # Project config loads after OPENCODE_CONFIG. Without this, a repo
        # could add plugins/MCP servers or loosen the permission rules above.
        "OPENCODE_DISABLE_PROJECT_CONFIG=1"
        "SHELL=${pkgs.bashInteractive}/bin/bash"
      ];
      EnvironmentFile = "/etc/opencode/opencode.env";

      Restart = "always";
      RestartSec = 5;
      UMask = "0077";

      ProtectSystem = "strict";
      ProtectHome = true;
      InaccessiblePaths = [ "/mnt" ];
      PrivateTmp = true;
      PrivateDevices = true;
      NoNewPrivileges = true;
      ReadWritePaths = [
        projectDir
        "/tmp"
      ];
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;
      ProtectProc = "invisible";
      ProcSubset = "pid";
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
        "AF_UNIX"
        "AF_NETLINK"
      ];
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      RemoveIPC = true;
      LockPersonality = true;
      CapabilityBoundingSet = "";
      SystemCallFilter = [
        "@system-service"
        "~@privileged"
        "~@resources"
      ];
      # Return EPERM instead of killing the process on a filtered syscall;
      # some runtimes probe setrlimit/nice at startup.
      SystemCallErrorNumber = "EPERM";
      SystemCallArchitectures = "native";

      IPAddressDeny = [
        "10.0.0.0/8"
        "172.16.0.0/12"
        "192.168.0.0/16"
        "169.254.0.0/16"
        "fc00::/7"
        "fe80::/10"
      ];
    };
  };
}
