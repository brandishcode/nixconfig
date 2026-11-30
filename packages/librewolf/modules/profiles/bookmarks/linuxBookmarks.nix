let
  commonTags = [ "linux" ];
in
[
  "separator"
  {
    name = "Linux sites";
    toolbar = true;
    bookmarks = [
      {
        name = "archlinux";
        tags = [
          "os"
        ]
        ++ commonTags;
        keyword = "archlinux";
        url = "https://archlinux.org";
      }
    ];
  }
]
