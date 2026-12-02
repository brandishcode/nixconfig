# Java language server (eclipse jdt.ls) via nvim-jdtls, with optional JDK runtimes.
#
# jdtls itself needs JDK 17+, so it always runs on jdk17. The jdk8/jdk17 flags
# only register the corresponding JDKs as project runtimes (JavaSE-1.8 /
# JavaSE-17) for the Java projects being edited.
#
# Each project gets its own jdtls workspace under ~/.java_workspaces, and
# lombok is loaded as a Java agent.
{
  jdk8 ? false,
  jdk17 ? false,
}:

{ pkgs, lib, ... }:

let
  runtimes =
    lib.optional jdk8 {
      name = "JavaSE-1.8";
      path = pkgs.jdk8.home;
      default = !jdk17;
    }
    ++ lib.optional jdk17 {
      name = "JavaSE-17";
      path = pkgs.jdk17.home;
      default = true;
    };

  jdtls = pkgs.writeShellApplication {
    name = "jdtls";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      export JAVA_HOME=${pkgs.jdk17.home}

      root="$PWD"
      workspace="$HOME/.java_workspaces/$(basename "$root")-$(printf '%s' "$root" | sha1sum | cut -c1-8)"
      mkdir -p "$workspace"

      exec ${pkgs.jdt-language-server}/bin/jdtls \
        --jvm-arg=-javaagent:${pkgs.lombok}/share/java/lombok.jar \
        -data "$workspace" \
        "$@"
    '';
  };
in
{
  plugins = {
    lsp.enable = true;
    jdtls = {
      enable = true;
      settings = {
        cmd = [ "${jdtls}/bin/jdtls" ];
        settings.java.configuration.runtimes = runtimes;
      };
    };
  };
}
