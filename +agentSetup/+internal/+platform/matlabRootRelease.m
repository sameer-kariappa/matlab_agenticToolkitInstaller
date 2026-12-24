function rel = matlabRootRelease(root)
% Release ("R2026b") of the MATLAB installation at root. Errors when root is not a
% MATLAB installation, or is older than R2023a: these scripts and the toolkits they
% set up support R2023a and later only.
import agentSetup.internal.util.*
root = tidyPath(root);
if samePath(root, matlabroot)
    rel = "R" + string(version("-release"));
    return
end
if ~isfolder(root)
    error("agenticMATLAB_setup:badRoot", "MatlabRoot does not exist: %s", root);
end
rel = "";
info = fullfile(root, "VersionInfo.xml");
if isfile(info)
    tok = regexp(fileread(info), "<release>\s*(R\d{4}[ab])\s*</release>", "tokens", "once");
    if ~isempty(tok), rel = string(tok{1}); end
end
if rel == ""
    hint = "";
    if endsWith(lower(root), ["/bin", "\bin"])
        hint = " Do not include the bin folder.";
    end
    error("agenticMATLAB_setup:badRoot", ...
        "MatlabRoot is not a MATLAB installation (no release in VersionInfo.xml): %s.%s", root, hint);
end
if rel < "R2023a"
    error("agenticMATLAB_setup:oldRelease", ...
        "MatlabRoot is MATLAB %s. These scripts need MATLAB R2023a or later: %s", rel, root);
end
end
