{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = { self, nixpkgs }: {

    packages.x86_64-linux.hello = nixpkgs.legacyPackages.x86_64-linux.hello;

    packages.x86_64-linux.default = self.packages.x86_64-linux.hello;
    pkgs.stdenv.mkDerivation = {
        pname = "my-package";
        version = "1.0";
        src = ./.; # 源代码目录
        buildInputs = [ ]; # 添加依赖
        installPhase = ''
          mkdir -p $out/bin
          cp my-executable $out/bin/
        '';
      };
  };
}
