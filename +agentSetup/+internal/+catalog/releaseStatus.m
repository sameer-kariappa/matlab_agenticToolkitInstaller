function s = releaseStatus(kit)
if kit.installed == ""
    s = "Not installed: run setupMatlabAgents";
elseif kit.source ~= "GitHub"
    s = "Installed";
elseif kit.installed == kit.tag
    s = "Up to date";
else
    s = "Update available (" + kit.installed + " -> " + kit.tag + "): run setupMatlabAgents";
end
end
