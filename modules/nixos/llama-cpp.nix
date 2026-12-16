{ pkgs, ... }:
let
  modelsPreset = pkgs.writeText "llama-cpp-models.ini" ''
    version = 1

    [*]
    dedup-cache-models = true

    [Qwen4-35B]
    hf-repo = ukisai/Swift-Qwen4-35B-A3B-GGUF:IQ4_XS
    alias = Qwen4-35B
    jinja = true

    n-gpu-layers = 0
    threads = 6
    threads-batch = 12

    ctx-size = 65536
    parallel = 1
    cache-ram = 2048
    ctx-checkpoints = 8

    load-mode = mmap
    lazy-mode = on
    override-tensor = per_layer_token_embd=CPU

    spec-type = draft-mtp
    spec-draft-n-max = 2

    temp = 1.0
    top-p = 0.95
    top-k = 20
    min-p = 0.0
    presence-penalty = 0.0

    load-on-startup = false

    [Shell Command Completion]
    hf-repo = ThorOdinson246/nl2sh-1.5b-Q4_K_M
    alias = Shell Command Completion
    jinja = true

    n-gpu-layers = 0
    threads = 6

    ctx-size = 8192
    parallel = 1
    cache-ram = 512

    load-mode = mmap
    lazy-mode = on

    temp = 0
    repeat-penalty = 1.08
    repeat-last-n = 64
    n-predict = 64

    load-on-startup = false
  '';
in
{
  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp;

    settings = {
      host = "127.0.0.1";
      port = 8012;
      models-preset = "${modelsPreset}";
      models-max = 2;
    };
  };
}
