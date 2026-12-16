function info = readInstalled(plat, setupDir, installerPath)
% What is installed now: storage folder and versions (map repo -> version).
% Uses the installer's own "status" when an installer is already on this computer,
% otherwise the installer's state.yaml in its default storage folder.
import agentSetup.internal.*
info = struct("storage", "", "versions", containers.Map());
cands = strings(1, 0);
if installerPath ~= "", cands(end+1) = installerPath; end
saved = savedPref("InstallerPath");
if saved ~= "", cands(end+1) = saved; end
cands(end+1) = string(fullfile(setupDir, plat.exeName));
for c = cands
    if isfile(c)
        info = installer.status(c);
        if info.storage ~= "", return; end
    end
end
for storage = installer.defaultStorageFolders(plat)
    stateFile = fullfile(storage, "state.yaml");
    if ~isfile(stateFile), continue; end
    info.storage = storage;
    tok = regexp(fileread(stateFile), "\n    ([a-z-]+):\s*\n\s+version:\s*(\S+)", "tokens");
    for k = 1:numel(tok)
        if ~isKey(info.versions, tok{k}{1}), info.versions(tok{k}{1}) = string(tok{k}{2}); end
    end
    return
end
end
