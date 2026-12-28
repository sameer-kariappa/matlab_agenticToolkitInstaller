function keys = chosen(newKeys)
% The toolkits of this run. agenticMATLAB_setup and agenticMATLAB_registerSkills set them
% at the start with chosen(newKeys); everything they call then reads them here.
import agentSetup.internal.*
persistent current
if nargin > 0, current = toolkit.parse(newKeys); end
keys = current;
if isempty(keys), keys = toolkit.remembered(); end
end
