function m = managed(storage)
% What the MathWorks installer itself manages, from its state.yaml (written when
% its own "configure" step has run):
%   m.dirs    the agent folders it copies skills into (".claude", ".codex", ...)
%   m.groups  the skill groups it set up there
import agentSetup.internal.*
m = struct("dirs", strings(1, 0), "groups", strings(1, 0));
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yaml.listItems(fileread(stateFile));
base = "agentic-registrations/";
m.dirs = unique(items(items(:, 1) == base + "agent-skills/user/directories", 2), "stable").';
m.groups = unique(items(startsWith(items(:, 1), base + "agent-skills/user/skill-groups/"), 2), "stable").';
end
