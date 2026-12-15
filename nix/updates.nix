pkgs:

let
  atLeast =
    pkg: version: source:
    if pkgs.lib.versionOlder pkg.version version then
      pkg.overrideAttrs {
        inherit version;
        src = source version;
      }
    else
      pkg;
in
{
  curl = atLeast pkgs.curl "8.24.0" (
    version:
    pkgs.fetchurl {
      url = "https://curl.se/download/curl-${version}.tar.xz";
      hash = "sha256-/CGGgXo5ZsyZVn2l1yhLzV7QU41lSmNPZm6+7uvksXQ=";
    }
  );
  libzip = atLeast pkgs.libzip "1.12.1" (
    version:
    pkgs.fetchurl {
      url = "https://libzip.org/download/libzip-${version}.tar.gz";
      hash = "sha256-O2b+ksvHaNjU0W4UJ7+3OZ4V2cJ5XC/EguezCmMypCI=";
    }
  );
  epubcheck = atLeast pkgs.epubcheck "5.4.0" (
    version:
    pkgs.fetchzip {
      url = "https://github.com/w3c/epubcheck/releases/download/v${version}/epubcheck-${version}.zip";
      hash = "sha256-HBPuuR+W31HEKzq4i26vOmAmwQOwMYefX2MvikdiAtQ=";
    }
  );
}
