{
  config,
  pkgs,
  platform,
  ...
}:

{
  imports = [
    ./${platform.parsed.kernel.name}.nix
  ];

  # Service rather than a bare package: the CLI is useless without tailscaled.
  # Unstable keeps the client close to the coordination server's version.
  services.tailscale = {
    enable = true;
    package = pkgs.unstable.tailscale;
  };

  home-manager.users.${config.primaryUser.username}.home.packages =
    (with pkgs; [
      # Shell and file utilities
      aria2
      bat
      btop
      dyff
      eza
      fastfetch
      fd
      fzf
      gnupg
      jq
      mosh
      nnn
      ripgrep
      yazi
      yq-go
      zoxide

      # Editor
      neovim
      tree-sitter

      # Git and forge
      gh
      git-lfs

      # Media
      ffmpeg
      imagemagick
      yt-dlp

      # Security
      bitwarden-cli
      openssl
      sslscan
      step-cli
      trivy
      zizmor
      (pass.withExtensions (ext: with ext; [ pass-otp ]))
      rbw

      # Build tooling
      act
      cmake
      go-task
      jsonnet
      jsonnet-bundler
      protobuf

      # Kubernetes
      argocd
      cmctl
      helm-ls
      k3d
      kind
      kubectl
      kubectl-tree
      kubectl-view-allocations
      kubectx
      kubernetes-helm
      kubernetes-helmPlugins.helm-unittest
      unstable.kubie
      kustomize
      operator-sdk
      oras
      skaffold
      sofka
      thanos

      # Infrastructure as code
      chart-testing
      opentofu
      terraform-docs
      terragrunt

      # Languages
      go
      lua
      nodejs_24
      pnpm
      python3
      cargo
      rustc
      uv

      # Language servers and formatters
      alejandra
      bash-language-server
      buf
      clippy
      cmake-language-server
      delve
      docker-compose-language-service
      emmet-language-server
      gopls
      gotools
      hclfmt
      jsonfmt
      jsonnet-language-server
      lua-language-server
      unstable.marksman
      nixd
      nixfmt
      pyright
      ruff
      rust-analyzer
      rustfmt
      stylua
      terraform-ls
      tflint
      typescript-language-server
      vscode-langservers-extracted
      yaml-language-server
      yamllint
    ])
    ++ (with pkgs.unstable; [
      # AI agents, tracked on unstable so they stay current
      claude-code
      github-copilot-cli
      grok-build
      rtk
      skillshare

      # MCP servers
      mcp-grafana
      playwright-mcp
    ]);
}
