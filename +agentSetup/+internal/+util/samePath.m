function tf = samePath(a, b)
% Compare two paths: same text after tidying, or the same real location.
import agentSetup.internal.util.*
a = tidyPath(a); b = tidyPath(b);
if a == "" || b == "", tf = false; return; end
if ispc, tf = strcmpi(a, b); else, tf = a == b; end
if ~tf
    try
        ca = string(java.io.File(a).getCanonicalPath());
        cb = string(java.io.File(b).getCanonicalPath());
        if ispc, tf = strcmpi(ca, cb); else, tf = ca == cb; end
    catch
        % no Java: keep the text comparison
    end
end
end
