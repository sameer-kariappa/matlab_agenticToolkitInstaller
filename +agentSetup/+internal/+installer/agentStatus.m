function rows = agentStatus(exe)
% [agent, user settings] for each agent in the installer's "status" output, e.g.
% ["Claude Code", "MCP configured, 2 active skill groups"].
import agentSetup.internal.*
import agentSetup.internal.util.*
rows = strings(0, 2);
[st, out] = installer.run(exe, "status");
if st ~= 0, return; end
tok = regexp(stripTerminalCodes(out), "\n  (\S[^\n]*?)\s*(?:\([^)\n]*\))?\n    User Settings:\s*([^\n]*)", "tokens");
for k = 1:numel(tok)
    rows(end+1, :) = [string(tok{k}{1}), strtrim(string(tok{k}{2}))]; %#ok<AGROW>
end
end
