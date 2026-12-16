function names = markedFolders(folder, markers)
% Names of the sub-folders of folder that contain any of these marker files.
names = strings(1, 0);
if ~isfolder(folder), return; end
for d = dir(folder).'
    if d.isdir && ~startsWith(d.name, ".") && any(isfile(fullfile(folder, d.name, markers)))
        names(end+1) = string(d.name); %#ok<AGROW>
    end
end
end
