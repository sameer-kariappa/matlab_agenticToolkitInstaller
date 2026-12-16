function reg = claudeMcpStatus(claudeExe)
% Parse "claude mcp get matlab": scope, status, command and arguments.
import agentSetup.internal.util.*
reg = struct("found", false, "scope", "", "status", "", "command", "", "args", "");
[st, out] = system(sprintf('%s mcp get matlab', q(claudeExe)));
if st ~= 0, return; end
out = stripTerminalCodes(out);
reg.found = true;
reg.scope = outputField(out, "Scope");
reg.status = outputField(out, "Status");
reg.command = outputField(out, "Command");
% The exact command and arguments come from Claude's user config (~/.claude.json,
% where user-scope MCP servers live), because the printed Args line can wrap.
cfgDir = string(getenv("CLAUDE_CONFIG_DIR"));
if cfgDir == "", cfgDir = string(getenv(ternary(ispc, "USERPROFILE", "HOME"))); end
try
    cfg = jsondecode(fileread(fullfile(cfgDir, ".claude.json")));
    server = cfg.mcpServers.matlab;
    reg.command = string(server.command);
    reg.args = strjoin(string(server.args), " ");
catch
    reg.args = outputField(out, "Args");   % fall back to the printed line
end
end

function v = outputField(out, name)
% Value of a "  Name: value" line ("" if there is none).
tok = regexp(out, "\n\s*" + name + ":[ \t]*([^\r\n]*)", "tokens", "once");
if isempty(tok), v = ""; else, v = strtrim(string(tok{1})); end
end
