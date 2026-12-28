function n = cleanUpOldSetup(folders, toolkitsRoot)
% Remove what older versions of these scripts made: links that point into a
% toolkit's skills-catalog, and copies marked .copied-by-setup. Never deletes
% through a link and never touches anything else. agenticMATLAB_setup runs it before
% the installer, so nothing is in the installer's way; agenticMATLAB_registerSkills runs it
% in the folders it sets up.
import agentSetup.internal.legacy.*
import agentSetup.internal.util.*
n = 0;
for f = folders
    if ~isfolder(f), continue; end
    nHere = 0;
    [links, ok] = listLinks(f);
    if ~ok
        printWarn("Could not list the links in " + f + ": old links there were not checked.");
    end
    linkNames = strings(1, 0);
    for k = 1:size(links, 1)
        [~, nm, ext] = fileparts(links(k, 1));
        linkNames(end+1) = nm + ext; %#ok<AGROW>
        if isOurLink(links(k, 1), links(k, 2), toolkitsRoot)
            removeLink(links(k, 1));
            nHere = nHere + 1;
        end
    end
    for d = dir(f).'
        if d.isdir && ~startsWith(d.name, ".") && ~any(strcmpi(linkNames, d.name)) && ...
                isfile(fullfile(f, d.name, ".copied-by-setup"))
            rmdir(fullfile(f, d.name), "s");
            nHere = nHere + 1;
        end
    end
    if nHere > 0
        printInfo(sprintf("Removed %d skill link%s made by an earlier version of this setup from %s.", ...
            nHere, plural(nHere), f));
    end
    n = n + nHere;
end
end
