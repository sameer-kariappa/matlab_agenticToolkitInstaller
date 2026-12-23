function found = agentsFound(plat)
% Names of the agents on this computer that the MathWorks installer can set up.
import agentSetup.internal.*
a = installer.supportedAgents(plat);
found = [a([a.where] ~= "").name];
if isempty(found), found = strings(1, 0); end
end
