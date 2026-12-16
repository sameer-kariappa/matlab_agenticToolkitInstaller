function copies = unmarkedSkillCopies(folder, mwSkills, linkPaths)
% Skill folders in folder that have a MathWorks skill's name but no
% .mathworks-managed marker and are not links: copies made by hand or by an older
% setup. The installer will not replace them.
copies = strings(1, 0);
if isempty(mwSkills) || ~isfolder(folder), return; end
[~, linkNames, linkExt] = fileparts(linkPaths);
linkNames = string(linkNames) + string(linkExt);
for d = dir(folder).'
    if d.isdir && ~startsWith(d.name, ".") && any(mwSkills == d.name) && ~any(linkNames == d.name) ...
            && ~isfile(fullfile(folder, d.name, ".mathworks-managed"))
        copies(end+1) = string(d.name); %#ok<AGROW>
    end
end
end
