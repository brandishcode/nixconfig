let
  commonTags = [
    "nix"
    "linux"
  ];
in
[
  "separator"
  {
    name = "Nix sites";
    toolbar = true;
    bookmarks = [
      {
        name = "nix language";
        tags = [
          "programming language"
        ]
        ++ commonTags;
        keyword = "nix-language";
        url = "https://nix.dev/tutorials/nix-language";
      }
      {
        name = "nix dev";
        tags = [
          "wiki"
        ]
        ++ commonTags;
        keyword = "nix-dev-reference";
        url = "https://nix.dev/manual/nix/2.36/";
      }
      {
        name = "flake-parts.nix";
        tags = [
          "flake-parts"
        ]
        ++ commonTags;
        keyword = "flake-parts";
        url = "https://flake.parts/index.html";
      }
      {
        name = "nixos wiki";
        tags = [
          "wiki"
        ]
        ++ commonTags;
        keyword = "nixos-wiki";
        url = "https://wiki.nixos.org/wiki/NixOS_Wiki";
      }
      {
        name = "home manager manual";
        tags = [
          "home-manager"
        ]
        ++ commonTags;
        keyword = "home-manager";
        url = "https://home-manager.dev/manual/26.05/";
      }
    ];
  }
]
