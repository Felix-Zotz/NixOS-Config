{ ... }: {
  programs.opencode = {
    enable = true;
    validateFiles.config = true;
    web = {
      enable = true;
      extraArgs = [
        "--hostname"
        "0.0.0.0"
        "--port"
        "4096"
      ];
      environmentFile = "/home/felix/.config/opencode-web.env";
    };
    settings = {
      autoupdate = false;
      model = "llama-cpp/Qwen4-35B";
      provider = {
        llama-cpp = {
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
    };
  };
}
