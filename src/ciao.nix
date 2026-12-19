{
  ciaoSrc ? null,
  caldbSrc ? null,
}:
_: {
  perSystem =
    { pkgs, ... }:
    {
      packages.caldb = import ./caldb.nix (
        { inherit pkgs; } // pkgs.lib.optionalAttrs (caldbSrc != null) { inherit caldbSrc; }
      );
      packages.ciao = import ./package.nix ({ inherit pkgs; } // pkgs.lib.optionalAttrs (ciaoSrc != null) { inherit ciaoSrc; });
    };
}
