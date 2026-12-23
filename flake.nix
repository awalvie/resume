{
  description = "my résumé";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
      texFor = pkgs: pkgs.texliveSmall.withPackages (ps: with ps; [
        latexmk titlesec textpos isodate substr xltxtra xunicode realscripts
        metalogo cite fancyhdr ulem
      ]);
      fontsFor = pkgs: pkgs.makeFontsConf { fontDirectories = [ pkgs.inter ]; };
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          name = "resume.pdf";
          src = self;
          nativeBuildInputs = [ (texFor pkgs) ];
          FONTCONFIG_FILE = fontsFor pkgs;
          buildPhase = ''
            export HOME=$TMPDIR
            latexmk -xelatex -interaction=nonstopmode -halt-on-error resume.tex
          '';
          installPhase = "cp resume.pdf $out";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [ (texFor pkgs) ];
          FONTCONFIG_FILE = fontsFor pkgs;
        };
      });
    };
}
