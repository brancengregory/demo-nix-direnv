{
  description = "Development environment for Rust and PostgreSQL";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		crane.url = "github:ipetkov/crane";
  };

  outputs = { self, nixpkgs, crane }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
			packages = forAllSystems (system:
				let
	        pkgs = nixpkgs.legacyPackages.${system};
	        craneLib = crane.mkLib pkgs;
	        commonArgs = {
            src = craneLib.cleanCargoSource (craneLib.path ./.);
		        strictDeps = true;
		        buildInputs = with pkgs; [ openssl ];
		        nativeBuildInputs = with pkgs; [ pkg-config ];
	        };
	      in
				{
          default = craneLib.buildPackage commonArgs;
				}
			);
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            # 1. System packages, compilers, and core tools
            buildInputs = with pkgs; [
							cowsay
							mise
              rustc
              cargo
              postgresql_15
              openssl
              pkg-config
							sqlx-cli
            ];

            # 2. Nix-specific environment variables for building
            shellHook = ''
              export PKG_CONFIG_PATH="${pkgs.openssl.dev}/lib/pkgconfig"
              echo "🛠️  Nix environment loaded: Rust & PostgreSQL ready."
            '';
          };
        }
      );
    };
}
