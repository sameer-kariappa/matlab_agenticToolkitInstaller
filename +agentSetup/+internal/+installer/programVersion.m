function v = programVersion(exe)
% "github.com/matlab/agentic-toolkit-installer v0.4.0" -> "v0.4.0"
import agentSetup.internal.*
import agentSetup.internal.util.*
restoreTerminal = installer.plainTerminal(); %#ok<NASGU> until this function ends
v = "";
[st, out] = system(sprintf('%s version', q(exe)));
if st ~= 0, return; end
tok = regexp(out, "(v\d+\.\d+\S*)", "tokens", "once");
if ~isempty(tok), v = string(tok{1}); end
end
