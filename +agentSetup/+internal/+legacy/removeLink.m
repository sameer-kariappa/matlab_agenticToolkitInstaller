function removeLink(p)
% Removes only the link itself, never the files it points to.
import agentSetup.internal.util.*
if ispc
    [~, ~] = system(sprintf('rmdir %s', q(p)));
else
    [~, ~] = system(sprintf('rm %s', q(p)));
end
end
