function info = findInstall(parents)
% Where Polyspace is installed on this computer. Looks where the Polyspace MCP server
% looks (the MW_MCP_SERVER_POLYSPACE_ROOT variable, then the PATH), then in the usual
% install folders, which the server does not search: the Polyspace* folders in parents,
% newest release first.
%   info.root      its folder ("" if not found)
%   info.release   "R2026a" ("" if not known)
%   info.visible   the MCP server finds it too (by the variable or the PATH)
%   info.names     the products found there
%   info.groups    their skill groups
arguments
    parents (1,:) string = defaultParents()
end
import agentSetup.internal.*
import agentSetup.internal.util.*
info = struct("root", "", "release", "", "visible", true, "names", strings(1, 0), "groups", strings(1, 0));
p = polyspace.products();
ext = ternary(ispc, ".exe", "");
roots = string(getenv("MW_MCP_SERVER_POLYSPACE_ROOT"));
for d = split(string(getenv("PATH")), pathsep).'
    for c = [p.commands]
        f = fullfile(d, c + ext);
        if d ~= "" && isfile(f)        % <root>/polyspace/bin/<command>, links resolved
            roots(end+1) = string(fileparts(fileparts(fileparts(javaCanonical(f))))); %#ok<AGROW>
        end
    end
end
nVisible = numel(roots);
for parent = parents
    for pattern = ["Polyspace*", fullfile("Polyspace*", "R20*")]
        d = dir(fullfile(parent, pattern));
        d = d([d.isdir]);
        roots = [roots, sort(string(fullfile({d.folder}, {d.name})), "descend")]; %#ok<AGROW>
    end
end
for k = 1:numel(roots)
    if roots(k) == "", continue; end
    has = arrayfun(@(x) any(isfile(fullfile(roots(k), "polyspace", "bin", x.commands + ext))), p);
    if ~any(has), continue; end
    info.root = roots(k);
    info.release = releaseOf(roots(k));
    info.visible = k <= nVisible;
    info.names = [p(has).name];
    info.groups = [p(has).group];
    return
end
end

function parents = defaultParents()
% The folders Polyspace is usually installed in.
if ispc
    parents = string(getenv("ProgramFiles"));
elseif ismac
    parents = "/Applications";
else
    parents = ["/usr/local", "/opt"];
end
end

function rel = releaseOf(root)
% The release in VersionInfo.xml, in the root or in its polyspace folder.
rel = "";
for f = fullfile(root, ["VersionInfo.xml", fullfile("polyspace", "VersionInfo.xml")])
    if ~isfile(f), continue; end
    tok = regexp(fileread(f), "<release>\s*(R\d{4}[ab])", "tokens", "once");
    if ~isempty(tok), rel = string(tok{1}); return; end
end
end
