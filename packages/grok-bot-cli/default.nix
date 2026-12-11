{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  libsecret,
  nodejs_22,
}:

buildNpmPackage rec {
  pname = "grok-bot-cli";
  version = "0.12.5";

  # Build from the git tag: only the git tree ships `package-lock.json`.
  src = fetchFromGitHub {
    owner = "ScriptedAlchemy";
    repo = "grok-bot-cli";
    rev = "v${version}";
    hash = "sha256-6eU6qm+OmevLcNvcBIflhtJ5Anz59vYwFD8Hqk0j/sA=";
  };

  npmDepsHash = "sha256-Oaon+GAR6ahAqf0i1983bgB5yOkp4CFM4BprZZgwK+E=";
  npmDepsFetcherVersion = 2;

  patches = [
    # Local: preserve optional live runtime state in JSON agent summaries.
    ./runtime-state.patch
  ];

  # `npm run build` (agent-bundle build) compiles TS into dist/.
  npmBuildScript = "build";

  # engines.node >= 22.19.0
  nodejs = nodejs_22;

  nativeBuildInputs = [ makeWrapper ];

  # gbot decrypts the desktop app's keyring-backed gateway descriptor on Linux
  # by exec'ing `secret-tool` from PATH at runtime. buildInputs /
  # nativeBuildInputs only affect the build environment, so the installed bins
  # are wrapped to put libsecret's bin dir on PATH instead.
  postInstall = ''
    root="$out/lib/node_modules/grok-bot-cli/dist"
    for bin in gbot grok-bot gbot-install; do
      wrapProgram "$out/bin/$bin" --prefix PATH : ${lib.makeBinPath [ libsecret ]}
    done

    # Expose the bundled `grok-bot` stdio MCP server (dist/mcp.json) as a bin.
    # Its filename carries a content hash, so resolve it from mcp.json.
    mcpEntry=$(${lib.getExe' nodejs_22 "node"} -e \
      'const m=require(process.argv[1]);const a=m.mcpServers["grok-bot"].args;if(a.length!==1)process.exit(1);console.log(a[0])' \
      "$root/mcp.json")
    test -f "$root/$mcpEntry"
    makeWrapper ${lib.getExe' nodejs_22 "node"} "$out/bin/gbot-mcp" \
      --add-flags "$root/$mcpEntry" \
      --set AGENT_BUNDLE_PLUGIN_ROOT "$root" \
      --chdir "$root" \
      --prefix PATH : ${lib.makeBinPath [ libsecret ]}
  '';

  meta = {
    description = "CLI for Grok Bot agents and groups";
    homepage = "https://github.com/ScriptedAlchemy/grok-bot-cli";
    license = lib.licenses.mit;
    mainProgram = "gbot";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
