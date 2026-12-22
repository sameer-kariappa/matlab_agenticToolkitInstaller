function folders = agentFolders(newFolders)
% Extra folders to look in for the agents' commands: the AgentFolders option of
% agenticMATLAB_setup and agenticMATLAB_registerSkills, saved in the MatlabAgenticToolkits pref.
% For agents that are not on the system PATH, for example agents a company portal
% manages. They are searched before the usual folders and the PATH.
%
%   folders = agentFolders()     the saved folders that exist (1-by-n string)
%   agentFolders(newFolders)     save these folders as full paths ([] clears)
import agentSetup.internal.util.*
if nargin > 0
    f = reshape(string(newFolders), 1, []);
    f = f(strtrim(f) ~= "");
    for k = 1:numel(f)
        if isempty(regexp(f(k), "^([\\/]|[A-Za-z]:[\\/])", "once"))   % relative: from the current folder
            f(k) = fullfile(pwd, f(k));
        end
        f(k) = tidyPath(f(k));
    end
    if isempty(f)
        if ispref("MatlabAgenticToolkits", "AgentFolders"), rmpref("MatlabAgenticToolkits", "AgentFolders"); end
    else
        setpref("MatlabAgenticToolkits", "AgentFolders", cellstr(unique(f, "stable")));
    end
end
folders = strings(1, 0);
if ispref("MatlabAgenticToolkits", "AgentFolders")
    f = reshape(string(getpref("MatlabAgenticToolkits", "AgentFolders")), 1, []);
    folders = f(isfolder(f));
end
end
