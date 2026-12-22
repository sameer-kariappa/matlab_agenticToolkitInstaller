function groups = requiredGroups(kit)
% The skill groups that always come with a toolkit ("MATK", "SATK" or "PATK"), as the
% installer sets them up. matlab-core is an ordinary choice since MATK-2026.12.a.
switch kit
    case "SATK", groups = "model-based-design-core";
    case "PATK", groups = ["polyspace-core", "polyspace-static-core"];
    otherwise,   groups = strings(1, 0);
end
end
