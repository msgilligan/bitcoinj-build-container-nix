{
  description = "Docker image with Gradle + JDK 25 toolchain for secp256k1-jdk reference builds";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/release-25.11";
  };

  outputs = { self, nixpkgs }:
    let
      system = "aarch64-linux"; # change to xxx-linux if needed
      pkgs = import nixpkgs {
        inherit system;
      };
    in {
      packages.${system}.dockerImage =
        let
          jdk = pkgs.graalvmPackages.graalvm-ce;
          gradle = (pkgs.gradle_9.override {
                java = jdk;    # Run Gradle with this JDK
          });
        in
        pkgs.dockerTools.buildImage {
          name = "secp-jdk-nix-gradle-jdk-25";
          tag = "latest";
          contents = [
            pkgs.bashInteractive
            jdk
            gradle
            pkgs.secp256k1
          ];
          config = {
            Env = [
              "JAVA_HOME=${jdk}/lib/openjdk"
              "PATH=${gradle}/bin:${jdk}/bin:/bin"
              "LD_LIBRARY_PATH=${pkgs.secp256k1}/lib"
            ];
            Cmd = [ "bash" ];
            WorkingDir = "/workspace";
          };
          extraCommands = ''
            # create /tmp with proper sticky permissions
            mkdir -p tmp
            chmod 1777 tmp
          '';
        };
    };
}
