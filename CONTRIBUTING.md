# Contributing

Bug reports and pull requests are welcome.

## Report a bug

Search the [existing issues](https://github.com/sammyjoyce/webspine/issues) first. A new issue needs:

- The command you ran and the documentation URL, if the site is public.
- The output of `webspine doctor --json`.
- The expected and the actual result. For a failed run, attach `report.json` from the workspace.

## Build and test

The Nix dev shell supplies the compiler, libraries, Chromium, EPUBCheck, and the hegel-cpp engine.

```sh
nix develop --cores 4 --max-jobs 2
cmake -S . -B build -G Ninja
cmake --build build -j4
ctest --test-dir build --output-on-failure
build/webspine doctor --json
```

CTest runs unit tests, [Hegel](https://github.com/hegeldev/hegel-cpp) property tests, and browser tests against a local fixture site. The browser tests create the images and sitemap that the fixture needs.

CI runs `nix flake check -L` on each pull request to `main`. On `x86_64-linux` and `aarch64-linux`, the sandbox runs all three suites and checks formatting. On `aarch64-darwin`, the sandbox blocks Chromium and the fixture server. CI keeps the unit, property, and formatting checks in the sandbox and runs CTest again in the dev shell outside it.

To test the packaged command, run:

```sh
nix build -L .#default --cores 4 --max-jobs 2
./result/bin/webspine doctor --json
```

## Send a pull request

- Keep one change per pull request.
- Add a test that fails without your change. Use a property test in `tests/property_test.cpp` for URL, path, or naming rules. Use a fixture page in `tests/fixtures/site/` for extraction or EPUB output.
- Format C++ with `clang-format -i <files>`. The dev shell provides it, and `nix flake check` fails on unformatted code.
- Run `nix flake check -L --cores 4 --max-jobs 2` before you push.

By contributing, you agree that your contribution is licensed under the [MIT License](LICENSE).
