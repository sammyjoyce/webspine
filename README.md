# webspine

`webspine` turns a public documentation site into a reflowable EPUB 3 book. It renders pages in Chromium, caches the extracted content and images, then builds and checks the book. You can rebuild the book after the site goes offline.

## Make a book

With Nix flakes enabled, replace the example URL with the entry page of your documentation:

```sh
nix run github:sammyjoyce/webspine -- https://docs.example.com/ -o dist/example-docs.epub
```

To run from a checkout instead, use `nix run . --` in place of `nix run github:sammyjoyce/webspine --`. To install the command, run `nix profile add github:sammyjoyce/webspine`.

The flake supplies Chromium, EPUBCheck, and fonts on `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin` (Apple silicon). Intel Macs are not supported. Outside Nix, put `epubcheck` on `PATH`. For the browser, put `chromium` on `PATH` or set `WEBSPINE_CHROMIUM` to the executable. On macOS, use Playwright's `chrome-headless-shell` rather than the full Chrome app.

## Rebuild offline

A URL as the first argument is shorthand for `run`. Give the workspace a name to reuse it later. Otherwise webspine writes to `.webspine/<host>-<path>/`.

```sh
webspine doctor --json
webspine run https://docs.example.com/ --workspace .webspine/example -o dist/example-docs.epub --json
webspine inspect report --workspace .webspine/example --json
```

`run` writes `report.json` and exits with code 0 when all stages pass. The separate commands below write their own results, not `report.json`. Run `scrape` to capture a site without building a book. Skip it if you already have a workspace.

```sh
webspine scrape https://docs.example.com/ --workspace .webspine/example
webspine build --workspace .webspine/example -o dist/rebuilt.epub
webspine validate dist/rebuilt.epub --workspace .webspine/example --json
```

`build` reads only the cache. `validate` runs EPUBCheck and checks the packaged XHTML for broken links, missing image descriptions, and skipped heading levels. It tests for horizontal overflow at 320, 390, and 768 pixels with text at 100%, 150%, and 200%, respectively.

Pass the source workspace to check page coverage and compare the book with `llms-full.txt` when available. Look in the workspace's `checks/` directory for the results.

## Choose what to capture

`webspine` discovers pages from the sitemap and navigation within the entry path. It keeps sidebar order, expands details and tabs, and rewrites cross-page links to local chapters. It targets public, single-version sites, not login flows or multilingual collections.

Pass CSS selectors to try specific containers before the default article and navigation selectors:

```sh
webspine scrape https://docs.example.com/ --workspace .webspine/custom \
  --content-selector 'main article' --nav-selector 'aside nav'
webspine inspect pages --workspace .webspine/custom --json
```

Use `--force` with `scrape` to recapture cached pages. `--max-pages` sets a limit on discovered URLs. The default is 500.

## Use webspine in another flake

Add `inputs.webspine.url = "github:sammyjoyce/webspine";` to your flake. Use `webspine.packages.${system}.default` for the packaged CLI. Set `inputs.webspine.inputs.nixpkgs.follows = "nixpkgs";` to share your nixpkgs input.

To use your own package set without the flake's dependency overrides, add `webspine.overlays.default` to `nixpkgs.overlays` and use `pkgs.webspine` in `environment.systemPackages` or `home.packages`.

## Development

`webspine` is a single C++23 binary. It controls Chromium over the DevTools pipe and uses libxml2, libvips, libcurl, and libzip. See [CONTRIBUTING.md](CONTRIBUTING.md) for build and test commands and [SECURITY.md](SECURITY.md) for private reporting instructions.

## License

[MIT](LICENSE)
