function r = registration(scope, project)
% The choices the MathWorks installer saved in its state.yaml when its configure last ran,
% for all projects (scope "user") or for one project folder. Its own prompts preselect
% these. Read only: never write state.yaml.
%   r.found     there is a record
%   r.toolkits  toolkit keys, "matk", "satk", "patk"
%   r.groups    [short, group] rows, for example ["MATK", "radar"], required groups too
arguments
    scope (1,1) string {mustBeMember(scope, ["user", "project"])}
    project (1,1) string = ""
end
import agentSetup.internal.*
import agentSetup.internal.util.*
r = struct("found", false, "toolkits", strings(1, 0), "groups", strings(0, 2));
root = catalog.toolkitsRoot();
if root == "", return; end
stateFile = fullfile(fileparts(root), "state.yaml");
if ~isfile(stateFile), return; end
items = yaml.listItems(fileread(stateFile));
base = "agentic-registrations/agent-skills/" + scope;
if scope == "project"      % one list item per project: "path: <folder>", then its toolkits and groups
    first = find(items(:, 1) == base & startsWith(items(:, 2), "path:"));
    paths = strip(strip(strtrim(extractAfter(items(first, 2), "path:")), """"), "'");
    hit = find(arrayfun(@(p) samePath(p, project), paths), 1);
    if isempty(hit), return; end
    last = size(items, 1);
    if hit < numel(first), last = first(hit + 1) - 1; end
    items = items(first(hit):last, :);
end
kits = toolkit.list(["matk", "satk", "patk"]);
named = items(items(:, 1) == base + "/toolkits", 2);
for k = kits
    groups = items(items(:, 1) == base + "/skill-groups/" + k.repo, 2);
    r.groups = [r.groups; repmat(k.short, numel(groups), 1), groups];
end
r.toolkits = [kits(ismember([kits.repo], named)).key];
if isempty(named) && ~isempty(r.groups)
    % Records of installer v0.4 name no toolkits: the ones with groups. The MATLAB toolkit
    % was always set up then, even without a group.
    r.toolkits = [kits(ismember([kits.short], ["MATK"; r.groups(:, 1)])).key];
end
r.found = ~isempty(r.toolkits);
end
