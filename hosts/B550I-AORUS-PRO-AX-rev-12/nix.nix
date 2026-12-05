{ ... }:

{
  nix.settings.bash-prompt-prefix = "\\[\\033[43m\\]\\[\\033[1;30m\\](nix-develop)";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
