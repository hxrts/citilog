{
  description = "Prolog development environment with citilog hello world example";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            swi-prolog
          ];

          shellHook = ''
            echo "Prolog development environment ready"
            echo "Run 'swipl -t start citilog.pl' to start the demo"
            echo "Run 'swipl -t main test.pl' to run tests"
            echo "Or 'swipl citilog.pl' for interactive mode"
          '';
        };

        packages.default = pkgs.stdenv.mkDerivation {
          pname = "citilog";
          version = "1.0.0";
          src = ./.;

          buildInputs = [ pkgs.swi-prolog ];

          installPhase = ''
            mkdir -p $out/bin
            cp citilog.pl test.pl $out/bin/

            cat > $out/bin/citilog << EOF
            #!/bin/bash
            exec ${pkgs.swi-prolog}/bin/swipl -t "start" $out/bin/citilog.pl
            EOF
            chmod +x $out/bin/citilog
            
            cat > $out/bin/citilog-test << EOF
            #!/bin/bash
            exec ${pkgs.swi-prolog}/bin/swipl -t "main" $out/bin/test.pl
            EOF
            chmod +x $out/bin/citilog-test
          '';
        };
      }
    );
}
