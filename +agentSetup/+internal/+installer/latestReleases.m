function latest = latestReleases(repos)
% Latest release tag of each GitHub repo, in a map keyed by repo name (no key if GitHub
% cannot be reached). Give each repo as "org/repo", or as "repo" for github.com/matlab.
% One warning for all that failed; after GitHub's hourly limit the others are not asked.
import agentSetup.internal.util.*
latest = containers.Map();
o = weboptions("ContentType", "json", "Timeout", 15, ...
    "HeaderFields", {'User-Agent', 'MATLAB-agenticMATLAB_setup'; 'Accept', 'application/vnd.github+json'});
failed = strings(1, 0);
why = "";
for r = string(repos)
    if ~contains(r, "/"), r = "matlab/" + r; end %#ok<FXSET> the full name to ask for
    name = extractAfter(r, "/");
    try
        rel = webread("https://api.github.com/repos/" + r + "/releases/latest", o);
        latest(char(name)) = string(rel.tag_name);
    catch err
        if contains(err.message, "rate limit")
            printWarn("Could not check for newer versions: GitHub's hourly limit for this network is used up." + ...
                " Nothing is wrong with the setup; to see the latest versions, run it again in an hour.");
            return
        end
        failed(end+1) = name; %#ok<AGROW>
        why = string(err.message);
    end
end
if ~isempty(failed)
    printWarn("Could not get the latest release of " + strjoin(failed, ", ") + ": " + why);
end
end
