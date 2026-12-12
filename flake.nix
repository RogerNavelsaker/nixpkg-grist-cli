{
  description = "Grist CLI and Community Edition OCI image";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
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
              imageName = "ghcr.io/gristlabs/grist";
              imageDigest = "sha256:5c532fb5c884cebcdf79aed319903ed0e49f0f7b06fe5c42eaab35c45ab5070a";
              sha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
              finalImageName = "gristlabs/grist";
              finalImageTag = "1.7.9";
            };
            config = {
              ExposedPorts = { "8484/tcp" = { }; };
              Volumes = { "/persist" = { }; };
              Env = [ "PORT=8484" "GRIST_DATA_DIR=/persist" ];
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
