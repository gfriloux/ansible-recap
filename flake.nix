{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (pkgs: rec {
      ansible-recap = pkgs.callPackage ./package.nix {};
      default = ansible-recap;
    });

    checks = forAllSystems (pkgs: {
      tests = pkgs.runCommand "ansible-recap-tests" {
        nativeBuildInputs = [pkgs.bats pkgs.shellcheck pkgs.jq pkgs.glow];
      } ''
        cp -r ${./.} src && chmod -R u+w src && cd src
        patchShebangs ansible-recap
        shellcheck ansible-recap
        bats tests
        touch $out
      '';
    });

    devShells = forAllSystems (pkgs: {
      default = pkgs.mkShell {packages = with pkgs; [jq glow bats shellcheck];};
    });

    overlays.default = final: _prev: {
      ansible-recap = self.packages.${final.stdenv.hostPlatform.system}.ansible-recap;
    };
  };
}
