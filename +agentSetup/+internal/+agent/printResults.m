function anySetUp = printResults(rows)
% Print the rows of agent.results, and help for agents that were not found: they are often
% installed, but in a folder that neither these scripts nor the installer can know.
import agentSetup.internal.*
import agentSetup.internal.util.*
fprintf("\n  Agents\n");
for r = rows.'
    fprintf("    %-16s %-10s %s\n", r(1), r(2), r(3));
end
for r = rows(rows(:, 2) == "Failed", :).'
    logs.warnings("add", r(1) + " was not set up completely: " + r(3) + ".");
end
anySetUp = any(rows(:, 2) == "Set up");
missing_ = rows(:, 2) == "Not found";
if ~any(missing_), return; end
kits = """" + toolkit.chosen() + """";
if isscalar(kits), kits = kits(1); else, kits = "[" + strjoin(kits, ",") + "]"; end
call = "agenticMATLAB_setup(" + kits + ",AgentFolders=""<folder>"")";
if any(ismember(rows(:, 2), ["Set up", "Failed"]))
    fprintf("\n  Is an agent you have ""Not found""? Give the folder that contains its command:\n    %s\n", call);
    return
end
fprintf("\n");
printWarn(["No coding agent was found, so none was set up. If you have one, its command is probably in a", ...
    "folder that is not on the PATH. This is usual for agents that a company portal manages."]);
which_ = ternary(ispc, "where", "which");
fprintf("\n  If you have an agent:\n");
fprintf("    1. Open the terminal where it works and find its command, for example:  %s claude\n", which_);
fprintf("       (or codex, copilot, cursor, grok, devin). If that finds nothing, ask your IT or portal team\n");
fprintf("       for the folder. For OpenCode, start it once instead.\n");
fprintf("    2. Run setup again with the folder that contains the command:\n");
fprintf("       %s\n", call);
fprintf("  If you have none, install one, then run setup again.\n");
end
