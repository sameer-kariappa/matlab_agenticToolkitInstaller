function txt = report(info, installerAgents)
% Print what polyspace.findInstall found, with a warning when the Polyspace tools will not
% work in the agents. Returns it in a few words, for the tests and the summary.
% installerAgents: this run sets up the installer's agents. Their entry does not name the
% Polyspace folder, so they find Polyspace only by the variable or the PATH.
import agentSetup.internal.util.*
if info.root == ""
    txt = "WARN: Polyspace not found on this computer";
    printWarn(["Polyspace was not found on this computer. Its tools and skills are still set up in your", ...
        "agents, but they will not work until a Polyspace product (R2025a or later) is installed."]);
    printInfo("To leave Polyspace out, run setup again without ""patk"".");
    return
end
txt = "found at " + info.root;
printOK("Polyspace " + ternary(info.release == "", "", info.release + " ") + "found: " + info.root);
printKV("Polyspace products", strjoin(info.names, ", "));
if info.release ~= "" && info.release < "R2025a"
    txt = "WARN: Polyspace " + info.release + " is too old (R2025a or later needed)";
    printWarn("The Polyspace tools need R2025a or later, so they might not work with this release.");
elseif ~info.visible && installerAgents
    txt = "WARN: " + txt + ", but not on the PATH";
    printWarn(["Polyspace is not on the PATH, so the Polyspace tools in Claude Code, Codex, GitHub Copilot and OpenCode", ...
        "will not find it. Add its folder to the PATH or set MW_MCP_SERVER_POLYSPACE_ROOT, then restart the agents:"]);
    printInfo("  - Add this folder to your system PATH: " + fullfile(info.root, "polyspace", "bin"));
    printInfo("  - Set the environment variable MW_MCP_SERVER_POLYSPACE_ROOT to: " + info.root);
end
end
