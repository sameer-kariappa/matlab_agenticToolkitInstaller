function archived = swapIn(newFile, exe)
% Put a newly downloaded installer in place of exe. When exe is another version, it is
% kept first, as archive/<name>-<version> next to it. archived is that file ("" if none).
import agentSetup.internal.*
import agentSetup.internal.util.*
archived = "";
if isfile(exe)
    old = installer.programVersion(exe);
    if old == "" || old ~= installer.programVersion(newFile)
        if old == ""                   % it does not run: use the date it was downloaded
            d = dir(exe);
            old = string(datetime(d.datenum, "ConvertFrom", "datenum", "Format", "yyyy-MM-dd_HHmmss"));
        end
        [folder, name, ext] = fileparts(exe);
        archive = fullfile(folder, "archive");
        if ~isfolder(archive), mkdir(archive); end
        archived = string(fullfile(archive, name + "-" + old + ext));
        [ok, msg] = copyfile(exe, archived, "f");
        if ~ok
            delete(newFile);
            error("agenticMATLAB_setup:archiveFailed", "Could not keep the old installer as %s: %s", archived, msg);
        end
    end
end
[ok, msg] = movefile(newFile, exe, "f");
if ~ok
    delete(newFile);
    error("agenticMATLAB_setup:replaceFailed", "Could not replace %s: %s\n" + ...
        "If the installer is running, close it, then run setup again.", exe, msg);
end
end
