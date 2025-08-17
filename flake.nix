{
  description = "Docker image with Gradle + JDK 25 toolchain for secp256k1-jdk reference builds";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "aarch64-linux"; # change to xxx-linux if needed
      allowedUnfree = [ "graalvm-oracle" ]; # list of allowed unfree packages
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg:
          builtins.elem (pkgs.lib.getName pkg) allowedUnfree;
      };
    in {
      packages.${system}.dockerImage =
        pkgs.dockerTools.buildImage {
          name = "secp-jdk-nix-gradle-jdk-25";
          tag = "latest";
          contents = with pkgs ; [
            graalvmPackages.graalvm-oracle_25-ea
            (gradle.override {   # Gradle runs using an internally-linked JDK
                java = graalvmPackages.graalvm-oracle_25-ea; # Run Gradle with this JDK
            })
            bashInteractive
          ];
          config = {
            Env = [
              "JAVA_HOME=${pkgs.graalvmPackages.graalvm-oracle_25-ea}/lib/openjdk"
              "PATH=${pkgs.gradle}/bin:${pkgs.graalvmPackages.graalvm-oracle_25-ea}/bin:/bin"
            ];
            Cmd = [ "bash" ];
            WorkingDir = "/workspace";
          };
        };
    };
}
