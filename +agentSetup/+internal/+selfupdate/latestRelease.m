function r = latestRelease(timeout)
% The latest release: version, commit, minimumMatlab, and sha256 of its ZIP file.
% An error when GitHub cannot be reached.
arguments
    timeout (1,1) double = 30
end
import agentSetup.internal.*
file = string(tempname) + ".json";
cleanup = onCleanup(@() removeFile(file));
try
    selfupdate.getAsset("latest", "release.json", file, timeout);
    data = jsondecode(fileread(file));
    r = struct("version", string(data.version), "commit", string(data.commit), ...
        "minimumMatlab", string(data.minimumMatlab), "sha256", lower(string(data.sha256)));
catch err
    if contains(err.identifier, "404")
        why = "the latest release has no release.json file.";
    else
        why = string(err.message);
    end
    error("agenticMATLAB_selfUpdate:noLatest", "Could not check for a newer version of these scripts: %s", why);
end
end

function removeFile(file)
if isfile(file), delete(file); end
end
