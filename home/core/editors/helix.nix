{
  pkgs,
  lib,
  ...
}:
{
  programs.helix = {
    enable = true;
    package = pkgs.helix;

    settings = {
      theme = "zed_onedark";
      editor = {
        line-number = "relative";
        cursorline = true;
        color-modes = true;

        # Tab strip for open buffers.
        bufferline = "multiple";

        # Show dotfiles in the picker; project-wide ignores still apply.
        file-picker.hidden = false;

        lsp = {
          display-messages = true;
          display-progress-messages = true;
          display-inlay-hints = true;
          auto-signature-help = true;
        };

        # Save to disk on focus loss and after idle (helps LSP see disk changes).
        auto-save = {
          focus-lost = true;
          after-delay = {
            enable = true;
            timeout = 2000;
          };
        };

        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };
        indent-guides.render = true;
      };
      keys.normal = {
        space = {
          space = "file_picker_in_current_buffer_directory";
          w = ":w";
          q = ":q";
          x = ":bc";
        };
        esc = [
          "collapse_selection"
          "keep_primary_selection"
        ];
        # Keep Ctrl+o free for the shell; use C-S-o for the jumplist.
        "C-S-o" = "jump_backward";
      };
      # keys.insert = {
      #   j.k = "normal_mode";
      # };
    };
  };
}
