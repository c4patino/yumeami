{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  nvidiaCfg = getAttrByNamespace config "${namespace}.hardware.nvidia";
  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "ollama";
  port = resolveServicePort networkCfg.registry "ollama" 11434;
in {
  config = mkIf isEnabled {
    services.ollama = {
      enable = true;
      package =
        if nvidiaCfg.enable
        then pkgs.ollama-cuda
        else pkgs.ollama;

      host = "0.0.0.0";
      port = port;

      syncModels = true;
      loadModels = [
        "hf.co/ggml-org/Qwen4-35B-A3B-GGUF:Q4_K_M"
        "hf.co/unsloth/Qwen3.8-27B-GGUF:UD-Q4_K_XL"
        "qwen3.5:9b"
      ];

      environmentVariables = {
        CUDA_VISIBLE_DEVICES = "0";

        OLLAMA_CONTEXT_LENGTH = "65536";
        OLLAMA_KEEP_ALIVE = "20m";
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_NUM_THREADS = "6";
      };
    };

    systemd.services.ollama = mkMerge [
      waitForNetwork
      {
        serviceConfig = {
          Restart = "on-failure";
          RestartSec = "1s";
        };
      }
    ];
  };
}
