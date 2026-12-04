{...}: final: prev: let
  ollamaAttrs = old: {
    version = "v0.40.21-rc0";

    src = prev.fetchFromGitHub {
      owner = "ollama";
      repo = "ollama";
      rev = "e0e730131950d51c7a75b4381237212d9d1652e1";
      hash = "sha256-Xz5NVnrMuJIWb5iMhsDB/66d2V4rzuiRJUI7nxVaznk=";
    };

    vendorHash = "sha256-uve9hwFUf+AJC05tu8R5jii6llDGyEe3ZCxnnvede78=";

    passthru =
      old.passthru
      // {
        llamaCppVersion = "b12973";
        llamaCppSrc = prev.fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          tag = "b12973";
          hash = "sha256-sgTY3x8G5wCiMdUd33k+OYpYAS4Z6Z3jnHBx0GTHZrc=";
        };
      };
  };
in {
  ollama = prev.ollama.overrideAttrs ollamaAttrs;
  ollama-cuda = prev.ollama-cuda.overrideAttrs (
    old:
      (ollamaAttrs old)
      // {
        buildInputs = (old.buildInputs or []) ++ [prev.cudaPackages.cuda_nvml_dev];
      }
  );
}
