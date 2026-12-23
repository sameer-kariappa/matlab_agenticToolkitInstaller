function stop = collectWarnings()
% Keep the warnings of this run until the returned object is cleared. [] when a run is
% already keeping them (agenticMATLAB_setup runs agenticMATLAB_registerSkills: one list,
% shown by the outer run).
import agentSetup.internal.*
stop = [];
if logs.warnings("running"), return; end
logs.warnings("start");
stop = onCleanup(@() logs.warnings("stop"));
end
