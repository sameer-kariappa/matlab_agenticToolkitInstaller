function s = installedVersion(root)
% The version of the scripts in root (default: these). s has the fields
%   root     their folder
%   kind     "release" (downloaded from a release: it has +agentSetup/release.json),
%            "clone" (a Git repository), or "unknown", for example a "Source code" download
%   version  such as "v0.5.0", and commit; "" unless kind is "release"
%   files    table of the files that belong to this version: path and sha256
%   text     the version, to show
arguments
    root (1,1) string = string(fileparts(fileparts(fileparts(fileparts(mfilename("fullpath"))))))
end
import agentSetup.internal.*
s = struct("root", root, "kind", "unknown", "version", "", "commit", "", ...
    "files", table(strings(0, 1), strings(0, 1), VariableNames=["path", "sha256"]), "text", "unknown version");
if isfolder(fullfile(root, ".git")) || isfile(fullfile(root, ".git"))   % a file in a Git worktree
    s.kind = "clone";
    s.text = "development copy (Git)";
    return
end
try
    m = selfupdate.readManifest(root);
catch
    return                             % missing or damaged: unknown, so an update repairs it
end
s.kind = "release";
s.version = m.version;
s.commit = m.commit;
s.files = m.files;
s.text = m.version;
end
