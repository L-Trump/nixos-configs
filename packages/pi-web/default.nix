{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs_22,
  noto-fonts-lgc-plus,
}:

# Built from the git tag: `npm run build` runs `next build --webpack` here, so
# `.next` is compiled in this derivation instead of being lifted from the npm
# tarball. Building from source also means the two local changes below live in a
# plain `.patch` against readable TypeScript (`lib/request-security.ts` for
# `PI_WEB_ALLOWED_HOSTS` wildcards, `app/layout.tsx` to keep the font offline)
# instead of a script rewriting minified webpack bundles.
#
# Offline notes:
#  * `@next/swc-linux-x64-gnu` is an optional dependency in the lockfile, so the
#    SWC binary comes from `npmDeps` and `next build` never reaches for the npm
#    registry.
#  * `next/font/google` would download Noto Sans Mono from fonts.googleapis.com
#    during the build. Like the other Next.js packages in nixpkgs (umami,
#    linkwarden, karakeep, ...), the patch swaps it for `next/font/local` and
#    `postPatch` copies the font out of a nixpkgs font package. `noto-fonts`
#    installs the variable face as `NotoSansMono.ttf` (the `[wdth,wght]` suffix
#    is stripped by its `rename` step).
#  * `next build` embeds a random buildId, so the output is not byte-reproducible
#    and a rebuild produces a new store path. Nothing depends on that.
#
# Upstream's package `files` list ships `.next`, so the install hook picks the
# freshly built bundle up without any manual copying.
buildNpmPackage rec {
  pname = "pi-web";
  version = "0.22.1";

  # Only the git tree ships `package-lock.json`, which `npmDepsHash` needs to pin
  # the dependency closure reproducibly.
  src = fetchFromGitHub {
    owner = "agegr";
    repo = "pi-web";
    rev = "v${version}";
    hash = "sha256-FoGFHIce6ohlHsFt6xpbeuTjW4VxfeEJP0tWGBEFnj0=";
  };

  npmDepsHash = "sha256-x7EDjDdjQY2tXxT534oipaBAWDOE/pAaQqtf0E2FJmA=";
  npmDepsFetcherVersion = 2;

  npmDeps = fetchNpmDeps {
    inherit src;
    name = "${pname}-${version}-npm-deps";
    hash = npmDepsHash;
    fetcherVersion = npmDepsFetcherVersion;
  };

  # `bin/node-version.js` refuses to start on anything older than 22.19.0.
  nodejs = nodejs_22;

  # Applied in the patch phase, before the npm hooks install node_modules. If an
  # upstream release moves these lines the patch fails to apply and the build
  # stops, rather than silently dropping wildcard hosts or the local font.
  patches = [ ./allow-hosts-wildcards-and-local-font.patch ];

  # The variable Noto Sans Mono face the patched layout points `next/font/local`
  # at; `noto-fonts` strips the `[wdth,wght]` suffix from the file name.
  postPatch = ''
    cp ${noto-fonts-lgc-plus}/share/fonts/noto/NotoSansMono.ttf app/noto-sans-mono.ttf
  '';

  # `npm run build` is `next build --webpack` (kept; dontNpmBuild stays false).
  # Next writes telemetry and caches under $HOME, which the build sandbox lacks.
  preBuild = ''
    export HOME=$TMPDIR
    export NEXT_TELEMETRY_DISABLED=1
  '';

  meta = {
    description = "Web UI for the pi coding agent";
    homepage = "https://github.com/agegr/pi-web";
    license = lib.licenses.mit;
    mainProgram = "pi-web";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
