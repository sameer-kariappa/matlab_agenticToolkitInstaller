function folder = setupFolder()
% The folder of these scripts in your home folder: the downloaded Agentic Toolkit
% Installer, its older versions (archive) and the log files (logs).
import agentSetup.internal.util.*
folder = string(fullfile(homeFolder(), ".matlab-agentic-setup"));
end
