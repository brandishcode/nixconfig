{ lib, ... }:

let
  # Every module in lua/tnv/ is published on the runtimepath, so
  # `require('tnv.<name>')` works from any custom Lua config.
  dir = ./tnv;
  files = lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".lua" n) (builtins.readDir dir);
in
{
  extraFiles = lib.mapAttrs' (
    n: _: lib.nameValuePair "lua/tnv/${n}" { source = dir + "/${n}"; }
  ) files;
}
