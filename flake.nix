{
  description = "nftables plugin for the Zed editor";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    bart-packages = {
      url = "git+https://git.bartoostveen.nl/bart/nix-packages.git";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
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
          inputs',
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
            settings.formatter.prettier.excludes = [
              "pnpm-lock.yaml"
              "src/grammar.json"
              "src/node-types.json"
            ];
            programs.clang-tidy.enable = true;
            settings.formatter.markdownlint = {
              command = pkgs.markdownlint-cli2;
              options = [ "--fix" ];
              includes = [ "*.md" ];
              excludes = [
                "CHANGELOG.md"
                "changelog.d/**"
              ];
            };
          };

          packages = {
            default = pkgs.callPackage (
              { tree-sitter }:

              tree-sitter.buildGrammar {
                language = "nftables";
                version = "1.1.0";
                src = ./.;
              }
            ) { };
            inherit (inputs'.bart-packages.packages) wasi-sdk;
            towncrier-build = pkgs.writeShellApplication {
              name = "towncrier-build";
              runtimeInputs = [ pkgs.python3Packages.towncrier ];
              text = ''
                version=$(nix eval --raw .#default.version)
                towncrier build --version "$version" --yes --date "$(date +%Y-%m-%d)" "$@"
              '';
            };
            get-changelog = pkgs.writeShellApplication {
              name = "get-changelog";
              runtimeInputs = [
                pkgs.coreutils
                pkgs.git
              ];
              text = ''
                git diff HEAD~3 HEAD -- CHANGELOG.md | grep '^[+]' | sed 's/^+//' | tail -n +3
              '';
            };
            tag-release = pkgs.writeShellApplication {
              name = "tag-release";
              runtimeInputs = [
                pkgs.git
                pkgs.jq
                pkgs.yq
                pkgs.moreutils
                self'.packages.towncrier-build
              ];
              text = ''
                towncrier-build

                version=$(nix eval --raw .#default.version)

                jq ".version = \"$version\"" package.json | sponge package.json
                jq ".metadata.version = \"$version\"" tree-sitter.json | sponge tree-sitter.json
                tomlq -t ".version = \"$version\"" extension.toml | sponge extension.toml

                nix fmt
                git add .
                git commit -m "chore: Release $version"
                commit=$(git rev-parse HEAD)
                tomlq -t ".grammars.nftables.repository = \"https://git.bartoostveen.nl/bart/zeditor-nftables\" | .grammars.nftables.rev = \"$commit\"" extension.toml | sponge extension.toml

                git add .
                git commit -m "chore: point nftables grammar to release commit of $version"
                commit=$(git rev-parse HEAD)
                git tag "v$version" -m "Release $version" "$@"

                git revert --no-commit "$commit"
                git commit -m "chore: point nftables grammar to development tree"

                git diff HEAD~3
              '';
            };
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
                  git -c commit.gpgsign=false -c user.name=dev -c user.email=dev@localhost commit -q -m dev
                )
                rev="$(git -C "$repo" rev-parse HEAD)"

                rm -rf "$stage/languages" "$stage/snippets"
                cp -r --no-preserve=mode "$root/languages" "$root/snippets" "$root/extension.toml" "$stage/"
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
              pkgs.python3Packages.towncrier
              self'.packages.run-editor
              self'.packages.tag-release
            ];
          };
        };
    };
}
