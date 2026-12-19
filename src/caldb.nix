# CXC's platform-independent main calibration database, separate from CIAO.
{
  pkgs,
  caldbSrc ? {
    version = "4.12.4";
    url = "https://cxc.cfa.harvard.edu/conda/ciao/noarch/caldb_main-4.12.4-0.conda";
    sha256 = "73ee7078bec056663176985f60bc4923d181b58dce695395e9ea353d77ea063d";
  },
}:
pkgs.runCommand "chandra-caldb-${caldbSrc.version}"
  {
    src = pkgs.fetchurl { inherit (caldbSrc) url sha256; };
    nativeBuildInputs = [
      pkgs.unzip
      pkgs.zstd
      pkgs.gnutar
    ];
  }
  ''
    set -o pipefail
    mkdir -p "$out/nix-support"
    unzip -p "$src" 'pkg-*.tar.zst' | zstd -dc | tar -xf - -C "$out" --strip-components=1 CALDB

    for path in software/tools/{caldb.config,alias_config.fits} data/chandra/{acis,hrc}/caldb.indx; do
      test -s "$out/$path" || { echo "Missing CALDB file: $path" >&2; exit 1; }
    done

    substitute ${./caldb-setup-hook.sh} "$out/nix-support/setup-hook" \
      --replace-fail '@caldb@' "$out"
  ''
