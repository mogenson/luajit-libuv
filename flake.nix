{
  description = "libuv FFI bindings for LuaJIT";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    lua-async.url = "github:mogenson/lua-async";
  };

  outputs =
    {
      self,
      nixpkgs,
      lua-async,
    }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.luajit.pkgs.buildLuaPackage {
            pname = "luajit-libuv";
            version = "0.1.0";
            src = self;
            dontBuild = true;
            installPhase = ''
              runHook preInstall
              install -Dm644 libuv.lua $out/share/lua/${pkgs.luajit.luaversion}/libuv.lua
              runHook postInstall
            '';
          };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          lua = pkgs.luajit.withPackages (p: [
            p.busted
            lua-async.packages.${system}.default
          ]);
          libPath = pkgs.lib.makeLibraryPath [
            pkgs.libuv
          ];
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.libuv
              lua
              pkgs.lua-language-server
            ];

            shellHook = ''
              export DYLD_LIBRARY_PATH="${libPath}''${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
              export LD_LIBRARY_PATH="$DYLD_LIBRARY_PATH"

              mkdir -p .direnv/lua-libs
              ln -sfn ${lua-async.packages.${system}.default}/share/lua/${pkgs.luajit.luaversion}/async.lua .direnv/lua-libs/async.lua
            '';
          };
        }
      );
    };
}
