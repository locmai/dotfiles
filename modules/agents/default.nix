{
  config,
  lib,
  pkgs,
  ...
}:

let
  username = config.primaryUser.username;
  dotfilesRoot = config.dotfilesRoot;
in
{
  config.home-manager.users.${username} =
    { config, lib, ... }:

    let
      invocationDir = builtins.getEnv "DOTFILES_DIR";
      repoRoot =
        if invocationDir != "" then invocationDir else "${config.home.homeDirectory}/${dotfilesRoot}";
      skillshareRoot = "${repoRoot}/modules/agents/skillshare";
      skillsRepo = "${config.home.homeDirectory}/projects/locmai/skills";
      skillsCheckout = "${skillsRepo}/skills";
      agentSetup = "${config.home.homeDirectory}/projects/lmai/agent-setup";
    in
    {
      # config.yaml lives in the module tree; skills/ is a symlink into
      # ~/projects/locmai/skills (created before linkGeneration).
      home.file = {
        ".config/skillshare/config.yaml".source =
          config.lib.file.mkOutOfStoreSymlink "${skillshareRoot}/config.yaml";
        ".config/skillshare/skills".source = config.lib.file.mkOutOfStoreSymlink "${skillshareRoot}/skills";
      };

      home.activation.skillshareSkills = lib.hm.dag.entryBefore [ "linkGeneration" ] ''
        skillshareSkills="${skillshareRoot}/skills"
        skillsCheckout="${skillsCheckout}"
        if [ -d "${skillsRepo}" ]; then
          run mkdir -p "${skillshareRoot}"
          if [ -e "$skillshareSkills" ] && [ ! -L "$skillshareSkills" ]; then
            echo "home-manager: ${skillshareRoot}/skills is not a symlink; refusing to replace" >&2
            exit 1
          fi
          run ln -sfn "$skillsCheckout" "$skillshareSkills"
        elif [ -L "$skillshareSkills" ]; then
          run rm -f "$skillshareSkills"
        fi
      '';

      # Private work-only agent config (CLAUDE.md, settings, MCP, and internal
      # skills) lives in a separate checkout. Link it at activation time only
      # when that checkout is present so non-work hosts have no dangling links.
      home.activation.agentSetup = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        homeDir="${config.home.homeDirectory}"
        agentSetup="${agentSetup}"
        skillsSrc="${skillshareRoot}/skills"

        # Clean up legacy per-skill symlinks written directly into ~/.claude/skills
        # before skillshare took over distribution.
        claudeSkills="$homeDir/.claude/skills"
        if [ -d "$claudeSkills" ]; then
          for link in "$claudeSkills"/*; do
            [ -L "$link" ] || continue
            case "$(readlink "$link")" in
              "$agentSetup"/*) run rm -f "$link" ;;
            esac
          done
        fi

        # Clean up legacy agent-setup MCP symlinks so skillshare sync mcp can
        # manage the native regular files directly.
        for legacyMcp in \
          "$homeDir/.mcp.json" \
          "$homeDir/.cursor/mcp.json" \
          "$homeDir/.copilot/mcp-config.json"
        do
          if [ -L "$legacyMcp" ]; then
            case "$(readlink "$legacyMcp")" in
              "$agentSetup"/*) run rm -f "$legacyMcp" ;;
            esac
          fi
        done

        skillshareMcp="$homeDir/.config/skillshare/mcp.yaml"
        if [ -d "$agentSetup" ]; then
          link_if_exists() {
            src="$1"
            dst="$2"
            if [ -e "$src" ]; then
              run mkdir -p "$(dirname "$dst")"
              run ln -sfn "$src" "$dst"
            fi
          }

          link_if_exists "$agentSetup/CLAUDE.md" "$homeDir/.claude/CLAUDE.md"
          link_if_exists "$agentSetup/settings.json" "$homeDir/.claude/settings.json"
          link_if_exists "$agentSetup/settings.local.json" "$homeDir/.claude/settings.local.json"
          link_if_exists "$agentSetup/mcp/skillshare.yaml" "$skillshareMcp"

          # Expose work skills to skillshare via gitignored first-level links
          # (requires follow_source_links: true in config.yaml).
          if [ -d "$skillsSrc" ]; then
            if [ -d "$agentSetup/skills" ]; then
              run ln -sfn "$agentSetup/skills" "$skillsSrc/_agent-setup"
            fi
            if [ -d "$agentSetup/cursor-team-kit" ]; then
              run ln -sfn "$agentSetup/cursor-team-kit" "$skillsSrc/_cursor-team-kit"
            fi
          fi
        else
          # Remove stale local links if the private checkout is absent
          for name in _agent-setup _cursor-team-kit; do
            if [ -L "$skillsSrc/$name" ]; then
              run rm -f "$skillsSrc/$name"
            fi
          done
          if [ -L "$skillshareMcp" ]; then
            run rm -f "$skillshareMcp"
          fi
        fi

        # Ensure sources.mcp exists even on hosts without agent-setup so
        # `skillshare sync --all` and `skillshare mcp` succeed everywhere.
        if [ ! -e "$skillshareMcp" ]; then
          run mkdir -p "$(dirname "$skillshareMcp")"
          run sh -c 'printf "servers: {}\n" > "$1"' _ "$skillshareMcp"
        fi
      '';

      home.activation.skillshareSync = lib.hm.dag.entryAfter [ "agentSetup" ] ''
        if [ -f "${config.home.homeDirectory}/.config/skillshare/config.yaml" ]; then
          run ${pkgs.unstable.skillshare}/bin/skillshare sync -g --all --quiet || true
        fi
      '';
    };
}
