function latest = latestReleases(repos)
% Latest release tag of each GitHub repo, in a map keyed by repo name ("" if GitHub
% cannot be reached). Give each repo as "org/repo", or as "repo" for github.com/matlab.
import agentSetup.internal.util.*
latest = containers.Map();
o = weboptions("ContentType", "json", "Timeout", 15, ...
    "HeaderFields", {'User-Agent', 'MATLAB-agenticMATLAB_setup'; 'Accept', 'application/vnd.github+json'});
for r = string(repos)
    if ~contains(r, "/"), r = "matlab/" + r; end %#ok<FXSET> the full name to ask for
    name = extractAfter(r, "/");
    try
        rel = webread("https://api.github.com/repos/" + r + "/releases/latest", o);
        latest(char(name)) = string(rel.tag_name);
    catch err
        printWarn("Could not get the latest " + name + " release: " + err.message);
    end
end
end
