{
  inputs,
  pkgs,
  config,
  ...
}: let
  pi = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi;
  piExampleExtensions = "${pi}/libexec/pi/examples/extensions";

  piReviewSrc = pkgs.fetchFromGitHub {
    owner = "earendil-works";
    repo = "pi-review";
    rev = "f1de050504936046c0f85b21fec0e0a93ef394eb";
    hash = "sha256-bvdJjLudTd9YQF8ip30jIvi6MY3MAcw5GXVONx1DLuQ=";
  };
in {
  home.packages =
    [
      pi
    ]
    ++ (with pkgs; [
      # require for web search skill
      nodejs
    ]);

  sops.secrets.opencode_api_key = {};
  sops.secrets.openrouter_api_key = {};
  sops.secrets.exa_api_key = {};
  programs.zsh.initContent = ''
    export OPENCODE_API_KEY="$(cat ${config.sops.secrets.opencode_api_key.path})"
    export OPENROUTER_API_KEY="$(cat ${config.sops.secrets.openrouter_api_key.path})"
    export EXA_API_KEY="$(cat ${config.sops.secrets.exa_api_key.path})"
    export PI_SKIP_VERSION_CHECK=1
  '';

  home.file = {
    ".pi/agent/AGENTS.md".source = ./AGENTS.md;
  };

  sops.secrets."pi/default_provider" = {};
  sops.secrets."pi/default_model" = {};
  sops.templates."pi-settings" = {
    path = "${config.home.homeDirectory}/.pi/agent/settings.json";
    mode = "0400";
    content = builtins.toJSON {
      defaultProvider = config.sops.placeholder."pi/default_provider";
      defaultModel = config.sops.placeholder."pi/default_model";
      defaultThinkingLevel = "max";
      hideThinkingBlock = true;
      theme = "catppuccin-latte";
      extensions = [
        ./extensions
        "${piReviewSrc}/review.ts"
        "${piExampleExtensions}/questionnaire.ts"
        "${piExampleExtensions}/todo.ts"
      ];
      skills = [
        ./skills
      ];
      prompts = [
        ./prompts
      ];
      themes = [
        ./themes/catppuccin-latte.json
      ];
      enableAnalytics = false;
    };
  };
}
