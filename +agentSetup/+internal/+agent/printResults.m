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
missing_ = rows(rows(:, 2) == "Not found", 1);
if isempty(missing_), return; end
if any(ismember(rows(:, 2), ["Set up", "Failed"]))
    printMissing(missing_);
else
    printNoAgent();
end
end

function printMissing(names)
% Some agents were not found, which is normal: only a note.
hasOpenCode = any(names == "OpenCode");
names(names == "OpenCode") = [];       % a folder does not help: the installer looks for its settings
fprintf("\n");
if ~isempty(names)
    fprintf("  Not found: %s\n", strjoin(names, ", "));
    fprintf("  If you have any of these and expected them to be set up, their folder is probably\n");
    fprintf("  not on the system PATH. This is common when a company portal such as DevAI manages\n");
    fprintf("  them. Ask your IT team or administrator which folder contains the agent's command,\n");
    fprintf("  for example %s, then run setup again with it:\n", exampleFolder());
    fprintf("    %s\n", setupCall());
end
if hasOpenCode
    fprintf("  Have OpenCode? Start it once, then run setup again.\n");
end
end

function printNoAgent()
import agentSetup.internal.util.*
fprintf("\n");
printWarn(["No coding agent was found, so none was set up. If you have one, its command is probably in a", ...
    "folder that is not on the PATH. This is usual for agents that a company portal such as DevAI manages."]);
which_ = ternary(ispc, "where", "which");
fprintf("\n  If you have an agent:\n");
fprintf("    1. Open the terminal where it works and find its command, for example:  %s claude\n", which_);
fprintf("       (or codex, copilot, cursor, grok, devin). If that finds nothing, ask your IT or portal team\n");
fprintf("       for the folder, for example %s. For OpenCode, start it once instead.\n", exampleFolder());
fprintf("    2. Run setup again with the folder that contains the command:\n");
fprintf("       %s\n", setupCall());
fprintf("  If you have none, install one, then run setup again.\n");
end

function call = setupCall()
% The command to run again: this run's toolkits, and the saved folders too, because a new
% AgentFolders value replaces them.
import agentSetup.internal.*
call = "agenticMATLAB_setup(" + quoted(toolkit.chosen()) + ",AgentFolders=" + quoted([agentFolders(), "<folder>"]) + ")";
end

function txt = quoted(values)
% "a" or ["a","b"], as typed in MATLAB.
txt = strjoin("""" + values + """", ",");
if ~isscalar(values), txt = "[" + txt + "]"; end
end

function f = exampleFolder()
% Only an example of what such a folder looks like on this system.
if ispc
    f = "C:\Users\<you>\DevAI\bin";
elseif ismac
    f = "/Users/<you>/DevAI/bin";
else
    f = "/home/<you>/DevAI/bin";
end
end
