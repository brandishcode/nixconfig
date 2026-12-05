{ withSystem, ... }:

let
  getScript =
    system: name: withSystem system ({ self', ... }: "${self'.packages.${name}}/bin/${name}");
in
{
  flake.homeModules.agentSkills = { system, ... }: {
    # post-commit-option-nixos-rebuild
    home.file.".claude/skills/post-commit-option-nixos-rebuild/SKILL.md".source =
      ../skills/post-commit-option-nixos-rebuild.md;
    home.file.".claude/skills/post-commit-option-nixos-rebuild/scripts/git-repository-name".source =
      getScript system "git-repository-name";

    # format-commit-message
    home.file.".claude/skills/format-commit-message/SKILL.md".source =
      ../skills/format-commit-message.md;
    home.file.".claude/skills/format-commit-message/scripts/git-repository-name".source =
      getScript system "git-repository-name";

    # neovim-build
    home.file.".claude/skills/build-neovim/SKILL.md".source = ../skills/build-neovim.md;
    home.file.".claude/skills/build-neovim/scripts/git-repository-name".source =
      getScript system "git-repository-name";
    home.file.".claude/skills/build-neovim/scripts/build-neovim".source =
      getScript system "build-neovim";
  };
}
