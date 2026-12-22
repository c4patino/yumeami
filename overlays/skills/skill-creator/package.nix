{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "skill-creator-skill";
  # anthropics/skills publishes no releases, so this tracks a commit by date.
  version = "0-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "719bc4d770751e89b8937629f83a2f87bcdef070";
    hash = "sha256-xpSuQcB2C81rJ4PZmTVooP7ZImtxVAbYtRzOsiNC2/I=";
  };

  sourceRoot = "${src.name}/skills/skill-creator";

  # Runs the eval scripts through `opencode run` instead of `claude -p`, and
  # rewrites SKILL.md for OpenCode's skill discovery, subagents, and model IDs
  # instead of Claude Code, Claude.ai, and Cowork.
  patches = [./patches/opencode.patch];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    cp -r . $out

    runHook postInstall
  '';

  meta = {
    description = "Agent skill for creating, testing, and tuning skills, adapted for OpenCode";
    homepage = "https://github.com/anthropics/skills/tree/main/skills/skill-creator";
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
  };
}
