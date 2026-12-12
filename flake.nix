{
  description = "Grist CLI and Community Edition OCI image";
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
              Env = [ "PORT=8484" "GRIST_DATA_DIR=/persist/docs" ];
            };
          };
        in { inherit gristctl grist; };
    in {
      packages = forAllSystems (system: packagesFor system // { default = (packagesFor system).gristctl; image = (packagesFor system).grist; });
      apps = forAllSystems (system: {
        default = { type = "app"; program = "${(packagesFor system).gristctl}/bin/gristctl"; };
      });
      checks = forAllSystems (system: packagesFor system);
    };
}
