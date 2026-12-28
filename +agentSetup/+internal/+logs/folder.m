function f = folder()
% Where the log files are: next to the downloaded installer.
import agentSetup.internal.util.*
f = string(fullfile(setupFolder(), "logs"));
end
