{
  lib,
  pkgs,
  ...
}:
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = true;
    # Keep keymap.json editable in Zed; Home Manager seeds/merges these bindings.
    mutableUserKeymaps = true;
    userKeymaps = [
      {
        context = "Workspace";
        bindings = {
          "alt-t" = [
            "task::Rerun"
            { reevaluate_context = true; }
          ];
        };
      }
      {
        context = "Editor && (vim_mode == helix_normal || vim_mode == helix_select) && !menu && !BufferSearchBar";
        bindings = {
          "shift-s" = [
            "editor::SplitSelectionIntoLines"
            { keep_selections = true; }
          ];
          "space h" = "editor::FindAllReferences";
          "space shift-d" = "diagnostics::Deploy";
          "space shift-c" = "editor::ToggleBlockComments";
          "space shift-y" = "editor::Copy";
          "space ?" = "command_palette::Toggle";
          "space '" = "workspace::ReopenLastPicker";
          "space g" = "git_panel::ToggleFocus";
          "space shift-e" = "pane::RevealInProjectPanel";
          "space q" = "pane::CloseActiveItem";
          "space x" = "pane::CloseActiveItem";
          "g f" = "file_finder::Toggle";
          "g |" = "vim::GoToColumn";
          "z z" = "editor::ScrollCursorCenter";
          "z t" = "editor::ScrollCursorTop";
          "z b" = "editor::ScrollCursorBottom";
          "z m" = "editor::ScrollCursorCenter";
          "z j" = "vim::ScrollDown";
          "z k" = "vim::ScrollUp";
          "&" = "editor::AlignSelections";
          "(" = "editor::RotateSelectionsBackward";
          ")" = "editor::RotateSelectionsForward";
          "ctrl-shift-o" = "pane::GoBack";
          "space w" = "workspace::Save";
          "space w v" = null;
          "space w s" = null;
          "space w h" = null;
          "space w j" = null;
          "space w k" = null;
          "space w l" = null;
          "space w q" = null;
          "space w r" = null;
          "space w d" = null;
          "ctrl-w" = null;
          "ctrl-w s" = "pane::SplitDown";
          "ctrl-w v" = "pane::SplitRight";
          "ctrl-w q" = "pane::CloseActiveItem";
          "ctrl-w h" = "workspace::ActivatePaneLeft";
          "ctrl-w j" = "workspace::ActivatePaneDown";
          "ctrl-w k" = "workspace::ActivatePaneUp";
          "ctrl-w l" = "workspace::ActivatePaneRight";
          "ctrl-shift-h" = "workspace::SwapPaneLeft";
          "ctrl-shift-j" = "workspace::SwapPaneDown";
          "ctrl-shift-k" = "workspace::SwapPaneUp";
          "ctrl-shift-l" = "workspace::SwapPaneRight";
        };
      }
      {
        context = "Editor && vim_mode == helix_normal && !menu && !BufferSearchBar";
        bindings = {
          "g j" = "editor::MoveLineDown";
          "g k" = "editor::MoveLineUp";
          "escape" = "vim::HelixCollapseSelection";
        };
      }
      {
        context = "Editor && vim_mode == helix_select && !menu && !BufferSearchBar";
        bindings = {
          "g j" = "editor::SelectDownByLines";
          "g k" = "editor::SelectUpByLines";
          "j" = [
            "vim::Down"
            { display_lines = true; }
          ];
          "down" = [
            "vim::Down"
            { display_lines = true; }
          ];
          "k" = [
            "vim::Up"
            { display_lines = true; }
          ];
          "up" = [
            "vim::Up"
            { display_lines = true; }
          ];
        };
      }
    ];

    userSettings = {
      # Language-specific settings
      languages = {
        Python = {
          formatter.language_server.name = "ruff";
          language_servers = [
            "ty"
            "ruff"
            "!basedpyright"
            "!pyrefly"
            "!pyright"
            "!pylsp"
          ];
        };
        Rust = {
          hard_tabs = false;
          formatter.language_server.name = "rust-analyzer";
          language_servers = [
            "rust-analyzer"
            "!rustc"
          ];
        };
        Go = {
          formatter.language_server.name = "gopls";
          language_servers = [
            "gopls"
            "!goimports"
          ];
        };
      };

      # Terminal
      terminal.shell.with_arguments = {
        program = lib.getExe pkgs.fish;
        args = [ ];
      };

      # Editor behavior
      auto_signature_help = true;
      autosave = "on_focus_change";
      code_lens = "on";
      completion_menu_item_kind = "symbol";
      completions.lsp_fetch_timeout_ms = 2000;
      diagnostics.inline.enabled = true;
      document_folding_ranges = "off";
      inlay_hints.enabled = true;
      minimap.show = "auto";
      relative_line_numbers = "enabled";
      semantic_tokens = "combined";
      soft_wrap = "editor_width";
      vertical_scroll_margin = 5.0;
      which_key.enabled = true;
      indent_guides = {
        background_coloring = "indent_aware";
        coloring = "indent_aware";
      };

      # Search
      search.regex = true;
      use_smartcase_search = true;

      # Formatting
      prettier.allowed = true;

      # UI chrome
      tabs = {
        file_icons = true;
        git_status = true;
      };
      title_bar = {
        show_branch_status_icon = true;
        show_menus = false;
        show_user_menu = true;
      };

      # Git
      git.inline_blame.show_commit_summary = true;

      # Modal editing
      helix_mode = true;
      vim = {
        use_smartcase_find = true;
        toggle_relative_line_numbers = true;
      };

      # Fonts: the families this machine already uses elsewhere (GTK UI font and
      # the kitty terminal font), not the ones copied from upstream.
      ui_font_family = lib.mkDefault "Microsoft YaHei UI";
      ui_font_size = lib.mkDefault 16.0;
      buffer_font_family = lib.mkDefault "Source Code Pro";
      buffer_font_fallbacks = lib.mkDefault [ "Microsoft YaHei" ];
      buffer_font_size = lib.mkDefault 14.0;
      agent_ui_font_size = lib.mkDefault 16.0;
      agent_buffer_font_size = lib.mkDefault 15.0;

      # App behavior
      auto_update = false;
      cli_default_open_behavior = "existing_window";

      # AI/editor integrations
      agent.play_sound_when_agent_done = "when_hidden";
      agent_servers = {
        opencode.type = "registry";
        codex-acp.type = "registry";
      };

      # Privacy
      edit_predictions.allow_data_collection = "no";
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
    };

    extensions = [
      "catppuccin"
      "dockerfile"
      "just"
      "nix"
      # "terraform"
      "toml"
    ];
  };
}
