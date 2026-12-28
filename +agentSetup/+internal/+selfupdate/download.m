function m = download(release, folder)
% Download the release (from selfupdate.latestRelease), unzip it in folder, and check it: the ZIP
% file, and then every file in it. Returns its manifest. Changes nothing outside folder.
import agentSetup.internal.*
zipFile = folder + ".zip";
cleanup = onCleanup(@() removeFile(zipFile));
try
    selfupdate.getAsset(release.version, "agenticMATLAB.zip", zipFile);
catch err
    error("agenticMATLAB_selfUpdate:downloadFailed", "Could not download %s: %s", release.version, err.message);
end
if selfupdate.sha256(zipFile) ~= release.sha256
    error("agenticMATLAB_selfUpdate:badDownload", ...
        "The download of %s is damaged or incomplete (its checksum is wrong). Try again.", release.version);
end
unzip(zipFile, folder);
m = selfupdate.readManifest(folder);
bad = selfupdate.sha256(fullfile(folder, m.files.path)) ~= m.files.sha256;
if m.version ~= release.version || any(bad)
    error("agenticMATLAB_selfUpdate:badRelease", "The release %s is not complete. Please report this: %s", ...
        release.version, "https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/issues");
end
end

function removeFile(file)
if isfile(file), delete(file); end
end
