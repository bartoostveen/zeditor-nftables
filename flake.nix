{
  description = "nftables plugin for the Zed editor";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    systems.url = "github:nix-systems/default";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [
        inputs.treefmt-nix.flakeModule
      ];

      perSystem =
        {
          self',
          pkgs,
          ...
        }:

        {
          treefmt = {
            programs.nixfmt.enable = true;
            programs.statix.enable = true;
            programs.deadnix.enable = true;
            programs.keep-sorted.enable = true;
            programs.prettier.enable = true;
            settings.formatter.prettier.excludes = [ "pnpm-lock.yaml" ];
            programs.clang-tidy.enable = true;
          };

          packages = {
            default = pkgs.callPackage (
              { tree-sitter }:

              tree-sitter.buildGrammar {
                language = "nftables";
                version = "0.1.0";
                src = ./.;
              }
            ) { };
            wasi-sdk = pkgs.callPackage ./wasi-sdk.nix { };
            run-editor = pkgs.writeShellApplication {
              name = "run-editor";
              runtimeInputs = [
                pkgs.git
                pkgs.nodejs
                pkgs.tree-sitter
                pkgs.zed-editor
                self'.packages.wasi-sdk
              ];
              text = ''
                export WASI_SDK_PATH="${self'.packages.wasi-sdk}"

                root="$(git rev-parse --show-toplevel)"
                state="$root/.dev"
                repo="$state/grammar-repo"
                stage="$state/extension"
                mkdir -p "$stage"

                rm -rf "$repo"
                mkdir -p "$repo"
                cp --no-preserve=mode "$root/grammar.js" "$root/tree-sitter.json" "$root/package.json" "$repo/"
                (
                  cd "$repo"
                  tree-sitter generate
                  git init -q
                  git add -A
                  git -c user.name=dev -c user.email=dev@localhost commit -q -m dev
                )
                rev="$(git -C "$repo" rev-parse HEAD)"

                rm -rf "$stage/languages"
                cp -r --no-preserve=mode "$root/languages" "$root/extension.toml" "$stage/"
                sed -i \
                  -e "s|^repository = \"file://[.]\"|repository = \"file://$repo\"|" \
                  -e "s|^rev = .*|rev = \"$rev\"|" \
                  "$stage/extension.toml"

                echo "First run: command palette -> 'zed: install dev extension' -> $stage"
                echo "After edits: re-run this script, then press Rebuild on the Extensions page."
                exec zeditor --foreground --user-data-dir "$state/zed-data" "$root/example.nft"
              '';
            };
          };

          checks = {
            inherit (self'.packages) default;
          };

          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.tree-sitter
              pkgs.pnpm_12
              pkgs.nodejs_26
              pkgs.node-gyp
              pkgs.python314
              self'.packages.run-editor
            ];
          };
        };
    };
}
