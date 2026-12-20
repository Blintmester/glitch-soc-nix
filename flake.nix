{
  description = "glitch-soc Mastodon fork packaged for NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.11";
  };

  outputs = { self, nixpkgs }:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

    # The packaged glitch-soc release. Bump this and run `make refresh` to
    # regenerate gemset.nix, yarn-missing-hashes.json and both hashes below.
    version = "5.0.4";
  in {
    packages.${system}.default = pkgs.mastodon.override {
      pname = "glitch-soc";
      inherit version;

      srcOverride = pkgs.applyPatches {
        name = "glitch-soc-${version}-src";
        src = pkgs.fetchFromGitHub {
          owner = "glitch-soc";
          repo  = "mastodon";
          rev   = "v${version}";
          hash  = "sha256-N4MVISXULa3J/Tzjt3der0spEet+XImSEY0uAijZtSg=";
        };
        # bundlerEnv copies only Gemfile + lock, so `ruby file: '.ruby-version'` can't resolve.
        postPatch = ''
          substituteInPlace Gemfile \
            --replace-fail "ruby file: '.ruby-version'" "ruby '>= 4.0.0', '< 4.1.0'"
        '';
      };

      # glitch-soc v5 needs Ruby 4.0; nixpkgs' mastodon still pins 3.4.
      ruby_3_4 = pkgs.ruby_4_0;

      gemset = ./gemset.nix;
      yarnHash = "sha256-jr1zg8bu6G6Xw+t+nOgjkMoMJi+RwRVgCWyYpv4Mfrw=";
      yarnMissingHashes = ./yarn-missing-hashes.json;

      # nixpkgs' yarn is too old for this release; see yarn-berry.nix.
      yarn-berry_4 = import ./yarn-berry.nix { inherit pkgs; };
    };
  };
}
