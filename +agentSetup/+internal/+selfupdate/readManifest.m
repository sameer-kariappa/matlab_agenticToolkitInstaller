function m = readManifest(root)
% The +agentSetup/release.json of the release in root: version, commit, and files, a
% table of every other file in the release with its path (with "/") and sha256.
data = jsondecode(fileread(fullfile(root, "+agentSetup", "release.json")));
m.version = string(data.version);
m.commit = string(data.commit);
paths = reshape(string({data.files.path}), [], 1);
m.files = table(paths, reshape(lower(string({data.files.sha256})), [], 1), VariableNames=["path", "sha256"]);
% The files are written to and deleted from the user's folder: never outside it.
bad = paths == "" | startsWith(paths, "/") | contains(paths, ["\", ":"]) | ~cellfun(@isempty, regexp(cellstr(paths), "(^|/)\.\.?(/|$)", "once"));
if any(bad)
    error("agenticMATLAB_selfUpdate:badRelease", "The release lists a file outside its folder: %s", paths(find(bad, 1)));
end
end
