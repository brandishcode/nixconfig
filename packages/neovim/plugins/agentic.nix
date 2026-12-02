{ pkgs, lib, ... }:

let
  agentic-nvim = pkgs.vimUtils.buildVimPlugin {
    pname = "agentic-nvim";
    version = "unstable-4750d6c";
    src = pkgs.fetchFromGitHub {
      owner = "carlos-algms";
      repo = "agentic.nvim";
      rev = "4750d6ce4298b3018dd67f975a1457afbeeaa09f";
      hash = "sha256-LfjVF0Elq0VQLxO3LQZKjt6IdsK2JvUlW8mw1EeA+Hk=";
    };
  };

  agentic = fn: lib.nixvim.mkRaw "function() require('agentic').${fn}() end";
in
{
  extraPlugins = [ agentic-nvim ];

  # ACP provider CLI (copilot); clipboard helpers for image paste on Linux (macOS uses built-ins).
  extraPackages = [
    pkgs.github-copilot-cli
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.wl-clipboard
    pkgs.xclip
  ];

  extraConfigLua = ''
    require("agentic").setup({ provider = "copilot-acp" })
  '';

  # Keys mirror claudecode.nix. mkBefore keeps these ahead of claudecode's maps,
  # so claudecode wins on any conflict if both plugins are enabled.
  keymaps = lib.mkBefore [
    {
      mode = [
        "n"
        "v"
        "i"
      ];
      key = "<C-\\>";
      action = agentic "toggle";
      options.desc = "Toggle Agentic Chat";
    }
    {
      mode = "n";
      key = "<leader>ac";
      action = agentic "toggle";
      options.desc = "Toggle Agentic Chat";
    }
    {
      mode = "n";
      key = "<leader>ar";
      action = agentic "restore_session";
      options.desc = "Resume session";
    }
    {
      mode = "n";
      key = "<leader>an";
      action = agentic "new_session";
      options.desc = "New session";
    }
    {
      mode = "n";
      key = "<leader>ab";
      action = agentic "add_selection_or_file_to_context";
      options.desc = "Add current buffer";
    }
    {
      mode = "v";
      key = "<leader>as";
      action = agentic "add_selection_or_file_to_context";
      options.desc = "Send to Agentic";
    }
    {
      mode = "n";
      key = "<leader>ad";
      action = agentic "add_current_line_diagnostics";
      options.desc = "Add line diagnostics";
    }
  ];
}
