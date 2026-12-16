function tf = isOurLink(p, target, toolkitsRoot)
% A link made by these scripts: it points into a toolkit's skills-catalog.
import agentSetup.internal.util.*
t = tidyPath(target);
tf = contains(t, "skills-catalog") && ...
    (startsWith(t, tidyPath(toolkitsRoot), "IgnoreCase", ispc) || ~isfolder(p));
end
