{ config, lib, ... }:

{
  config.home-manager.users.${config.primaryUser.username} =
    { config, lib, ... }:

    let
      # Agent configuration lives in its own repository so it can be shared with
      # non-Nix machines. Symlink into that checkout when it is present.
      agentSetup = "${config.home.homeDirectory}/projects/lmai/agent-setup";

      link = path: {
        force = true;
        source = config.lib.file.mkOutOfStoreSymlink "${agentSetup}/${path}";
      };
    in
    {
      home.file = {
        ".claude/CLAUDE.md" = link "CLAUDE.md";
        ".claude/settings.json" = link "settings.json";
        ".claude/settings.local.json" = link "settings.local.json";
        ".mcp.json" = link ".mcp.json";
        # Generated from .mcp.json by agent-setup/scripts/gen-mcp.py because
        # Cursor and Copilot CLI use different schemas than Claude Code.
        ".cursor/mcp.json" = link "mcp/cursor.json";
        ".copilot/mcp-config.json" = link "mcp/copilot.json";
      };

      # Claude Code searches only ~/.claude/skills, so the locally owned skills/
      # and the cursor-team-kit/ copies have to be flattened into that one directory,
      # one symlink per skill. Done in activation instead of home.file so the
      # skill list is read at activation time rather than at eval time, which
      # would make evaluation depend on a checkout outside the flake.
      home.activation.claudeSkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        skills="${config.home.homeDirectory}/.claude/skills"
        if [ -d "${agentSetup}" ]; then
          # An earlier generation managed this path as a single store symlink
          if [ -L "$skills" ]; then
            run rm -f "$skills"
          fi
          run mkdir -p "$skills"

          # Drop links for skills that no longer exist in the checkout
          for link in "$skills"/*; do
            [ -L "$link" ] || continue
            case "$(readlink "$link")" in
              ${agentSetup}/*) [ -e "$link" ] || run rm -f "$link" ;;
            esac
          done

          for src in "${agentSetup}"/skills/*/ "${agentSetup}"/cursor-team-kit/*/; do
            [ -d "$src" ] || continue
            run ln -sfn "''${src%/}" "$skills/$(basename "$src")"
          done
        fi
      '';
    };
}
