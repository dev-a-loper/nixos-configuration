{
  config,
  pkgs,
  fenix,
  unstable,
  ...
}:
let
  userName = config.userConfiguration.name;
  userFullName = config.userConfiguration.fullName;
  userEmail = config.userConfiguration.email;
  vls = unstable.callPackage ./vls.nix { };
in
{
  imports = [
    ./editors.nix
    ./virtualisation.nix
    ./claude-code.nix
    ./opencode.nix
  ];
  # git
  home-manager.users.${userName} = {
    programs = {
      git = {
        enable = true;
        settings.user.name = userFullName;
        settings.user.email = userEmail;
        settings.init = {
          defaultBranch = "main";
        };
      };
    };
  };
  programs.git.config = {
    init = {
      defaultBranch = "main";
    };
  };

  nixpkgs.overlays = [ fenix.overlays.default ];

  environment.systemPackages = with pkgs; [
    unstable.go
    glab
    vls
    sqlite
    unstable.turso
    pv
    unstable.telegram-bot-api
    unstable.pnpm
    unstable.nodejs_24
    python313
    python313Packages.huggingface-hub
    git
    gcc
    unstable.bun
    unstable.deno
    cloc
    postgresql_16
    lazygit
    typescript
    python314Packages.jupyterlab
    # unstable.claude-code
    # unstable.aider-chat
    unstable.deepseek-harness
    unstable.vlang
    unstable.lazysql
    unstable.sqlit-tui
    lazydocker
    pkgs.ansible

    uv
    cargo-watch
    mdbook
    mdbook-d2
    mdbook-pdf
    # 0.11.1's snapshot tests don't match pandoc 3.11 (the pairing both
    # nixpkgs channels ship), so Hydra never caches it and a local build dies
    # in checkPhase. 53/59 tests pass; the diffs are cosmetic pandoc-writer
    # changes (line-break style, a LaTeX table preamble line). Drop once
    # nixpkgs ships an mdbook-pandoc that matches its pandoc again.
    (mdbook-pandoc.overrideAttrs (old: { doCheck = false; }))
    d2
    nixfmt-tree
    (pkgs.fenix.stable.withComponents [
      "cargo"
      "clippy"
      "rust-src"
      "rustc"
      "rustfmt"
    ])
    pre-commit
    android-tools
  ];

  services.postgresql.package = pkgs.postgresql_17;
  # services.pgadmin.enable = true;
  # services.pgadmin.initialEmail = "test@mail.com";
  # services.pgadmin.initialPasswordFile = "/etc/pgadminpassword";

}
