function s = releaseStatus(kit)
if kit.installed == ""
    s = "Not installed: run agenticMATLAB_setup";
elseif kit.source ~= "GitHub"
    s = "Installed";
elseif kit.installed == kit.tag
    s = "Up to date";
else
    s = "Update available (" + kit.installed + " -> " + kit.tag + "): run agenticMATLAB_setup";
end
end
