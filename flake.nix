{
  description = "Grist CLI (grist-cli, Rust), upstream gristctl and Community Edition OCI image";
  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };
  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          # Pin managed by update.sh (git-head lane): rev, hash, version.
          gristCliSrc = pkgs.fetchFromGitHub {
            owner = "RogerNavelsaker";
            repo = "grist-cli";
            rev = "ea9af90a97ab536b2cc978876543cf2a94511422";
            hash = "sha256-Ff7nRkAzlV7GpGKk0kf8i2uCv0HsCQtjzgltKbnRmfw=";
          };
          grist-cli = pkgs.rustPlatform.buildRustPackage {
            pname = "grist-cli";
            version = "0.1.0";
            src = gristCliSrc;
            cargoLock.lockFile = "${gristCliSrc}/Cargo.lock";
            # aws-lc-sys (via rustls) builds bundled AWS-LC and needs cmake.
            nativeBuildInputs = [ pkgs.cmake ];
            dontUseCmakeConfigure = true;
            preBuild = "unset AWS_LC_SYS_USE_SYSTEM";
            meta = {
              description = "Rust CLI for Grist REST APIs with OAuth and API-key profiles";
              license = with pkgs.lib.licenses; [ mit asl20 ];
              mainProgram = "grist";
            };
          };
          # Upstream Go gristctl (grist-ctl), kept for migration.
          gristctl = pkgs.stdenvNoCC.mkDerivation {
            pname = "gristctl";
            version = "1.7.0";
            src = pkgs.fetchurl {
              url = "https://github.com/Ville-Eurometropole-Strasbourg/grist-ctl/releases/download/v1.7.0/exec_files.tar.gz";
              hash = "sha256-MnCMIVZYSnHcWXAvEXgK0l0RgmPPhRzY3mBK6cEf6Zg=";
            };
            nativeBuildInputs = [ pkgs.gnutar ];
            sourceRoot = ".";
            installPhase = ''
              mkdir -p $out/bin
              install -m755 build/linux-amd64/gristctl $out/bin/gristctl
            '';
          };
          grist = pkgs.dockerTools.buildLayeredImage {
            name = "ghcr.io/rogernavelsaker/grist";
            tag = "community";
            fromImage = pkgs.dockerTools.pullImage {
              imageName = "gristlabs/grist";
              imageDigest = "sha256:5a64d8ab13357582e7846a0fb12b18b23f3273416a62b524d73f174b4353d827";
              sha256 = "sha256-LseQwOXEcN9HU8cTwHmpf5WD3D3IOegKbWgtPTXHPG0=";
              finalImageName = "gristlabs/grist";
              finalImageTag = "1.7.23";
            };
            config = {
              WorkingDir = "/grist";
              Entrypoint = [ "./sandbox/docker_entrypoint.sh" ];
              Cmd = [ "./sandbox/run.sh" ];
              ExposedPorts = { "8484/tcp" = { }; };
              Volumes = { "/persist" = { }; };
              Env = [
                "PORT=8484"
                "GRIST_ORG_IN_PATH=true"
                "GRIST_HOST=0.0.0.0"
                "GRIST_SERVE_SAME_ORIGIN=true"
                "GRIST_DATA_DIR=/persist/docs"
                "GRIST_INST_DIR=/persist"
                "GRIST_SESSION_COOKIE=grist_core"
                "GRIST_ALLOW_AUTOMATIC_VERSION_CHECKING=false"
                "GRIST_EXT_FULL_EDITION_BASE_URL=https://grist-static.com/grist-full-edition"
                "GVISOR_FLAGS=-unprivileged -ignore-cgroups"
                "NODE_OPTIONS=--no-deprecation --disable-proto=delete"
                "NODE_ENV=production"
                "TYPEORM_DATABASE=/persist/home.sqlite3"
                "GRIST_DOCKER_USER=grist"
                "GRIST_DOCKER_GROUP=grist"
              ];
            };
          };
        in { inherit grist grist-cli gristctl; };
    in {
      packages = forAllSystems (system: packagesFor system // { default = (packagesFor system).grist-cli; image = (packagesFor system).grist; });
      apps = forAllSystems (system: {
        default = { type = "app"; program = "${(packagesFor system).grist-cli}/bin/grist"; };
        grist-cli = { type = "app"; program = "${(packagesFor system).grist-cli}/bin/grist"; };
        gristctl = { type = "app"; program = "${(packagesFor system).gristctl}/bin/gristctl"; };
      });
      checks = forAllSystems (system: packagesFor system);
    };
}
