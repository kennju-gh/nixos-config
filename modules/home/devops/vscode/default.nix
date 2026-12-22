{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.vscode;
in
{
  options.my.home.vscode = {
    enable = lib.mkEnableOption "vscode";
  };

  config = lib.mkIf cfg.enable {
    programs.vscode = {
      enable = true;
      package = pkgs.vscode;

      profiles.default = {
        enableUpdateCheck = false;
        enableExtensionUpdateCheck = false;

        extensions =
          (with pkgs.vscode-extensions; [
            mhutchie.git-graph
            golang.go
            hashicorp.terraform
            jnoortheen.nix-ide
            mkhl.direnv
            ms-azuretools.vscode-containers
            ms-kubernetes-tools.vscode-kubernetes-tools
            ms-python.python
            ms-python.debugpy
            ms-python.vscode-pylance
            ms-python.vscode-python-envs
            ms-vscode.makefile-tools
            redhat.ansible
            redhat.vscode-yaml
            rust-lang.rust-analyzer
            # saoudrizwan.claude-dev
            timonwong.shellcheck
            skellock.just
            ms-vscode-remote.remote-ssh
            cweijan.dbclient-jdbc
            cweijan.vscode-database-client2
          ])
          ++ [
            (pkgs.vscode-utils.buildVscodeMarketplaceExtension {
              mktplcRef = {
                name = "hadolint";
                publisher = "exiasr";
                version = "1.2.0";
                hash = "sha256-gHCt8bEi1YECL0k4n2Maj4vgG9VdapiyS24ttBq27Uw=";
              };
            })
          ];

        userSettings = {
          "git.enableSmartCommit" = true;
          "git.confirmSync" = false;
          "git.ignoreRebaseWarning" = true;
          "git.useIntegratedAskPass" = false;
          "git.postCommitCommand" = "none";
          "git.blame.editorDecoration.enabled" = true;
          "files.trimTrailingWhitespace" = true;
          "files.insertFinalNewline" = true;
          "editor.formatOnSave" = true;
          "explorer.confirmDragAndDrop" = false;
          "explorer.confirmDelete" = false;
          "workbench.browser.showInTitleBar" = true;
          "chat.titleBar.openInAgentsWindow.enabled" = false;
          "chat.titleBar.signIn.enabled" = false;
          "makefile.configureOnOpen" = true;
          "ansible.lightspeed.enabled" = false;
          "ansible.lightspeed.suggestions.enabled" = false;
          "nix.formatterPath" = "nixfmt";
          "nix.serverPath" = "nixd";
          "nix.enableLanguageServer" = true;
          "nix.hiddenLanguageServerErrors" = [
            "textDocument/definition"
            "textDocument/references"
            "textDocument/typeDefinition"
            "textDocument/hover"
          ];
          "terminal.integrated.env.linux" = {
            NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
          };
          "go.toolsManagement.autoUpdate" = false;
          "go.useGoProxyToCheckForToolUpdates" = false;
          "go.useLanguageServer" = true;
          "go.lintTool" = "golangci-lint";
          "go.lintOnSave" = "package";
          "go.formatTool" = "gofmt";
          "[go]" = {
            "editor.codeActionsOnSave" = {
              "source.organizeImports" = "explicit";
            };
          };
          "gopls" = {
            "ui.semanticTokens" = true;
            "analyses" = {
              "unusedparams" = true;
              "shadow" = true;
            };
          };
          "rust-analyzer.check.command" = "clippy";
          "rust-analyzer.cargo.features" = "all";
          "[rust]" = {
            "editor.formatOnSave" = true;
            "editor.defaultFormatter" = "rust-lang.rust-analyzer";
          };
        };
      };
    };
  };
}
