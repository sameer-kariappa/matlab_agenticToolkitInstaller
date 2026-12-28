function tf = recordIsCurrent(mode)
% Whether the choices in the installer's state.yaml (installer.registration) are the ones
% to go by. Not when only Cursor, Grok Build and Devin are set up (mode "Cursor"), when
% none of the installer's agents is on this computer, or when the last configure run from
% here failed: then the installer saved nothing, and the skills list has the choices.
import agentSetup.internal.*
failed = ispref("MatlabAgenticToolkits", "ConfigureFailed") && getpref("MatlabAgenticToolkits", "ConfigureFailed");
tf = mode == "all" && ~failed && ~isempty(installer.agentsFound(platform.detect()));
end
