function kit = fetchLatest(kit)
% Latest release -> its manifest.yaml -> its file tree (all SKILL.md paths).
import agentSetup.internal.*
import agentSetup.internal.util.*
api = "https://api.github.com/repos/" + kit.org + "/" + kit.repo;
jsonOpts = weboptions("ContentType", "json", "Timeout", 30, ...
    "HeaderFields", {'User-Agent', 'MATLAB-agenticMATLAB_registerSkills'; 'Accept', 'application/vnd.github+json'});
textOpts = weboptions("ContentType", "text", "Timeout", 30, ...
    "HeaderFields", {'User-Agent', 'MATLAB-agenticMATLAB_registerSkills'});

rel = webread(api + "/releases/latest", jsonOpts);
kit.tag = string(rel.tag_name);
kit.date = string(datetime(rel.published_at, "InputFormat", "yyyy-MM-dd'T'HH:mm:ss'Z'", ...
    "TimeZone", "UTC", "Format", "yyyy-MM-dd"));
kit.url = string(rel.html_url);
printOK("Latest release " + kit.tag + " (" + kit.date + ")");

manifest = webread("https://raw.githubusercontent.com/" + kit.org + "/" + kit.repo + "/" + kit.tag + "/manifest.yaml", textOpts);
kit.groups = catalog.parseManifest(manifest);

tree = webread(api + "/git/trees/" + kit.tag + "?recursive=1", jsonOpts);
items = tree.tree;
if iscell(items)
    paths = string(cellfun(@(s) s.path, items, "UniformOutput", false));
else
    paths = string({items.path});
end
tok = regexp(paths, "^skills-catalog/([^/]+)/([^/]+)/SKILL\.md$", "tokens", "once");
tok = tok(~cellfun(@isempty, tok));
kit.skills = sortrows(reshape(string([tok{:}]), 2, []).');   % [group, skill]
kit.groups = catalog.addMissingGroups(kit.groups, kit.skills);
kit.source = "GitHub";
printOK(sprintf("Read manifest.yaml and %d SKILL.md files from the release.", size(kit.skills, 1)));
end
