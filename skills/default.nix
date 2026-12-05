{ withSystem, ... }:

let
  getScript =
    system: name: withSystem system ({ self', ... }: "${self'.packages.${name}}/bin/${name}");
  claudeSkillPath = ".claude/skills";
  createSkillPath = name: claudeSkillPath + "/" + name + "/SKILL.md";
  createSkillScriptPath = name: script: claudeSkillPath + "/" + name + "/scripts/" + script;
in
{
  flake.homeModules.agentSkills = { system, ... }: {
    # post-commit-option-nixos-rebuild
    home.file.${createSkillPath "post-commit-option-nixos-rebuild"}.source =
      ../skills/post-commit-option-nixos-rebuild.md;
    home.file.${createSkillScriptPath "post-commit-option-nixos-rebuild" "git-repository-name"}.source =
      getScript system "git-repository-name";
    home.file.${createSkillScriptPath "post-commit-option-nixos-rebuild" "nixos-rebuild-build"}.source =
      getScript system "nrbb";

    # format-commit-message
    home.file.${createSkillPath "format-commit-message"}.source = ../skills/format-commit-message.md;
    home.file.${createSkillScriptPath "format-commit-message" "git-repository-name"}.source =
      getScript system "git-repository-name";

    # neovim-build
    home.file.${createSkillPath "build-neovim"}.source = ../skills/build-neovim.md;
    home.file.${createSkillScriptPath "build-neovim" "git-repository-name"}.source =
      getScript system "git-repository-name";
    home.file.${createSkillScriptPath "build-neovim" "build-neovim"}.source =
      getScript system "build-neovim";

    # refactor-homemanager-package-modules
    home.file.${createSkillPath "refactor-homemanager-package-modules"}.source =
      ../skills/refactor-homemanager-package-module.md;
    home.file.${createSkillScriptPath "refactor-homemanager-package-modules" "git-repository-name"}.source =
      getScript system "git-repository-name";
  };
}
