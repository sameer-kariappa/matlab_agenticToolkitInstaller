function tf = hasLocal(kit, toolkitsRoot)
% True when the installed toolkit has what the window needs: its manifest.yaml.
tf = toolkitsRoot ~= "" && isfile(fullfile(toolkitsRoot, kit.repo, "manifest.yaml"));
end
