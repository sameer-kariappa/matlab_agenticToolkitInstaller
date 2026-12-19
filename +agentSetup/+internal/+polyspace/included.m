function tf = included()
% True when the Polyspace toolkit is set up too: the user chose it, the installer's
% agents are set up (the other agents do not get Polyspace), and it is installed.
import agentSetup.internal.*
tf = polyspace.saved() && savedMode() == "all" && ...
    isfile(fullfile(catalog.toolkitsRoot(), "polyspace-agentic-toolkit", "manifest.yaml"));
end
