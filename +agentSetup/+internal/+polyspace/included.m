function tf = included()
% True when the Polyspace toolkit is set up too: the user chose it, and the toolkit is
% installed.
import agentSetup.internal.*
tf = polyspace.saved() && ...
    isfile(fullfile(catalog.toolkitsRoot(), "polyspace-agentic-toolkit", "manifest.yaml"));
end
