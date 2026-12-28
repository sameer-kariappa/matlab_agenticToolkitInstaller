function tf = included()
% True when Polyspace is one of the toolkits of this run, and its toolkit is installed.
import agentSetup.internal.*
tf = any(toolkit.chosen() == "patk") && ...
    isfile(fullfile(catalog.toolkitsRoot(), "polyspace-agentic-toolkit", "manifest.yaml"));
end
