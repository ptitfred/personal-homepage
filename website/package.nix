{ stdenv
, zola
, baseUrl
, cacert
, tzdata
, gitignoreSource
}:

stdenv.mkDerivation {
  name = "personal-homepage-website";

  nativeBuildInputs = [
    zola
    cacert
    tzdata
  ];

  # Zola >= 0.23 eagerly builds a reqwest client (for the `load_data` function,
  # which can fetch remote data files). In the Nix build sandbox there are no
  # system CA certificates, so the client build panics with
  # "No CA certificates were loaded from the system" even for sites that never
  # call `load_data`. rustls-native-certs honours SSL_CERT_FILE/SSL_CERT_DIR.
  env.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";

  # Zola >= 0.23 uses jiff for date formatting with timezones, which reads the
  # system zoneinfo database (/usr/share/zoneinfo & friends). The Nix sandbox
  # has none of those paths, so point jiff at the tzdata package via TZDIR.
  env.TZDIR = "${tzdata}/share/zoneinfo";

  src = gitignoreSource ./.;

  buildPhase = ''
    zola build -u ${baseUrl}
  '';

  installPhase = ''
    mkdir $out
    cp -r public/. $out/
  '';
}
