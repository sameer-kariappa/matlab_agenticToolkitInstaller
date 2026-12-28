function result = agenticMATLAB_selfUpdate(opts)
%AGENTICMATLAB_SELFUPDATE  Update these setup scripts to their latest release.
%
%   agenticMATLAB_selfUpdate                    % update, when there is a newer version
%   agenticMATLAB_selfUpdate(CheckOnly=true)    % only show whether there is one
%   result = agenticMATLAB_selfUpdate(...)      % also returns the versions and what was done
%
%   Updates the scripts themselves, in the folder they are in, wherever that is, so the
%   MATLAB path does not change. It does not update the toolkits: for those, run
%   AGENTICMATLAB_SETUP, which also offers this update when it starts.
%
%   The new version is downloaded to a temporary folder and checked first. Then your
%   present version is copied to ~/.matlab-agentic-setup/archive/scripts-<version>, the
%   files of the new version replace the old ones, and files that the new version no
%   longer has are deleted. Other files in the folder are left alone. If you changed any
%   of these scripts, you are asked first. If a file cannot be replaced, the present
%   version is put back.
%
%   A clone of the Git repository is not changed: use "git pull".
%
%   result has the fields installed and latest (versions), folder, archive (where the
%   replaced version was kept) and status: "updated", "available" (CheckOnly), "up to
%   date", "clone" or "cancelled".
%
%   See also AGENTICMATLAB_SETUP.

arguments
    opts.CheckOnly (1,1) logical = false
end
info = update(string(fileparts(mfilename("fullpath"))), opts.CheckOnly);
if nargout > 0, result = info; end
end

function info = update(root, checkOnly)
import agentSetup.internal.*
import agentSetup.internal.util.*
have = selfupdate.installedVersion(root);
info = struct("installed", have.version, "latest", "", "folder", root, "archive", "", "status", "");
printKV("Setup scripts", have.text);
printKV("Folder", root);
if have.kind == "clone"
    printInfo("This is a Git repository, so it is not updated here. Use: git pull");
    info.status = "clone";
    return
end

new = selfupdate.latestRelease();
info.latest = new.version;
printKV("Latest release", new.version);
if ~selfupdate.isNewer(new.version, have.version)
    printOK("The setup scripts are up to date.");
    info.status = "up to date";
    return
elseif checkOnly
    printInfo("A newer version is available. To update, run agenticMATLAB_selfUpdate.");
    info.status = "available";
    return
end

% Everything that can go wrong is checked before the first change.
if "R" + version("-release") < new.minimumMatlab
    error("agenticMATLAB_selfUpdate:oldRelease", "%s of these scripts needs MATLAB %s or later. This is R%s.", ...
        new.version, new.minimumMatlab, version("-release"));
end
checkWritable(root);
stage = string(tempname);
removeStage = onCleanup(@() removeFolder(stage));
printInfo("Downloading " + new.version + " ...");
manifest = selfupdate.download(new, stage);

% Your own changes: files that are not as they were released.
if have.kind == "release"
    old = have.files;
    paths = [old.path; setdiff(manifest.files.path, old.path)];
    [~, inNew] = ismember(paths, manifest.files.path);
    sums = selfupdate.sha256(fullfile(root, paths));
    expected = [old.sha256; strings(numel(paths) - height(old), 1)];   % "": was not in the old version
    same = false(size(paths));
    same(inNew > 0) = sums(inNew > 0) == manifest.files.sha256(inNew(inNew > 0));
    changed = paths(sums ~= "" & sums ~= expected & ~same);
    if ~isempty(changed)
        printWarn("You changed files that the update replaces or deletes:");
        fprintf("           %s\n", changed);
        if ~selfupdate.canAsk()
            error("agenticMATLAB_selfUpdate:changedFiles", ...
                "Not updated: you changed these files. Run agenticMATLAB_selfUpdate in the MATLAB desktop to confirm.");
        end
        question = "You changed " + numel(changed) + " of these scripts' files (listed in the Command Window)." + ...
            newline + "Replace them? A copy is kept in the archive folder.";
        if askChoice("Update these scripts", question, ["Replace", "Cancel"], "Cancel") ~= "Replace"
            printInfo("Cancelled: nothing was changed.");
            info.status = "cancelled";
            return
        end
    end
end

info.archive = archiveFolder(have.version);
manifestFile = "+agentSetup/release.json";       % last, so it is there only when all others are
files = [manifest.files.path; manifestFile];
dropped = setdiff(have.files.path, files);
notes = "https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/tag/" + new.version;

% From here on the files on disk are partly new: call no function of these scripts, only
% the ones in this file and MATLAB's own.
replaceFiles(root, stage, files, dropped, info.archive);
forgetOldCode(root);
info.status = "updated";
fprintf("  [ OK ] Setup scripts updated to %s.\n", new.version);
fprintf("  [ .. ] What changed: %s\n", notes);
fprintf("  [ .. ] The version before is kept in %s\n", info.archive);
fprintf("\n  Now run agenticMATLAB_setup again.\n\n");
end

function checkWritable(root)
% An error when files cannot be made in root.
probe = string(tempname(root));
fid = fopen(probe, "w");
if fid < 0
    error("agenticMATLAB_selfUpdate:notWritable", "Cannot write in %s. Update the scripts with an account that can, " + ...
        "or download the new version into a folder of your own.", root);
end
fclose(fid);
delete(probe);
end

function folder = archiveFolder(version)
% A new folder name in the archive, next to the older installers.
if version == "", version = string(datetime("now", Format="yyyy-MM-dd_HHmmss")); end
base = fullfile(agentSetup.internal.util.setupFolder(), "archive", "scripts-" + version);
folder = base;
n = 1;
while isfolder(folder)
    n = n + 1;
    folder = base + "_" + n;
end
end

%% Used while the files are being replaced: only MATLAB functions from here on.

function replaceFiles(root, stage, files, dropped, archive)
% Keep the present files in archive, copy files from stage to root, and delete the
% dropped ones. After any error, put everything back.
touched = [files; dropped];
existed = isfile(fullfile(root, touched));
try
    for f = touched(existed).'
        copyBytes(fullfile(root, f), fullfile(archive, f));
    end
catch err
    error("agenticMATLAB_selfUpdate:archiveFailed", ...
        "Not updated: could not keep a copy of the present version in %s: %s", archive, err.message);
end
try
    for f = files.'
        copyBytes(fullfile(stage, f), fullfile(root, f));
    end
    for f = dropped.'
        deleteFile(fullfile(root, f));
    end
catch err
    try
        for f = touched(existed).'
            copyBytes(fullfile(archive, f), fullfile(root, f));
        end
        for f = touched(~existed).'
            deleteFile(fullfile(root, f));
        end
    catch err2
        error("agenticMATLAB_selfUpdate:restoreFailed", "The update stopped (%s), and the version before could " + ...
            "not be put back (%s).\nCopy the files in %s\nto %s yourself.", err.message, err2.message, archive, root);
    end
    error("agenticMATLAB_selfUpdate:replaceFailed", "%s The version before was put back.", err.message);
end
removeEmptyFolders(root, dropped);
end

function copyBytes(from, to)
% Copy one file, only when it differs. Written anew, not with copyfile: that keeps the
% old date, and MATLAB sees that a function changed by its date.
bytes = readBytes(from);
if isfile(to) && isequal(bytes, readBytes(to)), return; end
if ~isfolder(fileparts(to)), mkdir(fileparts(to)); end
[fid, why] = fopen(to, "w");
if fid < 0, error("agenticMATLAB_selfUpdate:write", "Cannot write %s: %s.", to, why); end
closeFile = onCleanup(@() fclose(fid));
if fwrite(fid, bytes) ~= numel(bytes)
    error("agenticMATLAB_selfUpdate:write", "Cannot write all of %s (is the disk full?).", to);
end
end

function bytes = readBytes(file)
[fid, why] = fopen(file, "r");
if fid < 0, error("agenticMATLAB_selfUpdate:read", "Cannot read %s: %s.", file, why); end
closeFile = onCleanup(@() fclose(fid));
bytes = fread(fid, Inf, "*uint8");
end

function deleteFile(file)
% Delete one file for good. delete only warns when it cannot, so look afterwards.
if ~isfile(file), return; end
recycling = recycle("off");
putBack = onCleanup(@() recycle(recycling));
delete(file);
if isfile(file), error("agenticMATLAB_selfUpdate:delete", "Cannot delete %s.", file); end
end

function removeEmptyFolders(root, dropped)
% Folders that only had dropped files. rmdir leaves a folder that is not empty.
folders = unique(string(fileparts(dropped)));
for f = reshape(sort(folders, "descend"), 1, [])
    while f ~= ""
        [ok, ~] = rmdir(fullfile(root, f));
        if ~ok, break; end
        f = string(fileparts(f)); %#ok<FXSET> go on with the parent folder
    end
end
end

function forgetOldCode(root)
% Make MATLAB read the new files: clear these scripts from memory, by name, so that your
% own functions keep their state. agenticMATLAB_setup, when it is what called this,
% stays as it is until it ends; the next call from the Command Window is the new one.
rehash
d = dir(fullfile(root, "**", "*.m"));
names = string(fullfile({d.folder}, {d.name}));
names = extractAfter(names, strlength(root) + 1);
names = replace(erase(regexprep(names, "\.m$", ""), "+"), filesep, ".");
names = names(startsWith(names, ["agentSetup.", "agenticMATLAB_"]) & ~endsWith(names, "Contents"));
for name = reshape(names, 1, [])
    clear(name)
end
end

function removeFolder(folder)
if isfolder(folder), rmdir(folder, "s"); end
end
