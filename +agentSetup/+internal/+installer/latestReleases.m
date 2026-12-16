function latest = latestReleases(repos)
% Latest release tag of each github.com/matlab/<repo> ("" if GitHub cannot be reached).
import agentSetup.internal.util.*
latest = containers.Map();
o = weboptions("ContentType", "json", "Timeout", 15, ...
    "HeaderFields", {'User-Agent', 'MATLAB-setupMatlabAgents'; 'Accept', 'application/vnd.github+json'});
for r = repos
    try
        rel = webread("https://api.github.com/repos/matlab/" + r + "/releases/latest", o);
        latest(char(r)) = string(rel.tag_name);
    catch err
        printWarn("Could not get the latest " + r + " release: " + err.message);
    end
end
end
