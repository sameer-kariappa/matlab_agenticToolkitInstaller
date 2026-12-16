function v = programVersion(exe)
% "github.com/matlab/agentic-toolkit-installer v0.4.0" -> "v0.4.0"
import agentSetup.internal.util.*
v = "";
[st, out] = system(sprintf('%s version', q(exe)));
if st ~= 0, return; end
tok = regexp(out, "(v\d+\.\d+\S*)", "tokens", "once");
if ~isempty(tok), v = string(tok{1}); end
end
