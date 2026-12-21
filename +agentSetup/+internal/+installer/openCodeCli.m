function exe = openCodeCli()
% OpenCode v2's command: opencode, or the opencode2 alias its install script adds,
% or on macOS the CLI inside the OpenCode desktop app ("" if none is found).
import agentSetup.internal.util.*
exe = findCommand("opencode");
if exe == "", exe = findCommand("opencode2"); end
if exe == "" && ismac
    for apps = ["/Applications", fullfile(homeFolder(), "Applications")]
        cli = fullfile(apps, "OpenCode.app", "Contents", "Resources", "opencode-cli");
        if isfile(cli), exe = string(cli); return; end
    end
end
end
