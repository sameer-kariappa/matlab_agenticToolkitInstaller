function r = registered(rows)
% What the user has after registering these [kit, group, skill] rows:
%   kind      "none", "basic" (only the groups a toolkit requires) or "chosen"
%   nGroups, nSkills
%   basicFor  the products with required groups in rows, for example "Simulink"
import agentSetup.internal.*
basic = false(size(rows, 1), 1);
for kit = toolkit.list()
    basic = basic | (rows(:, 1) == kit.short & ismember(rows(:, 2), skills.requiredGroups(kit.short)));
end
kits = toolkit.list();
r = struct("kind", "chosen", "nGroups", numel(unique(rows(:, 2))), "nSkills", size(rows, 1), ...
    "basicFor", [kits(ismember([kits.short], rows(basic, 1))).product]);
if isempty(rows), r.kind = "none"; elseif all(basic), r.kind = "basic"; end
end
