function updated = offer()
% The first thing agenticMATLAB_setup does: look for a newer version of these scripts and,
% when there is one, ask whether to update. true: the files were replaced, so the caller
% must stop without calling any other function of these scripts. Never stops setup
% otherwise: without internet, or when the update fails, setup goes on with this version.
import agentSetup.internal.*
import agentSetup.internal.util.*
updated = false;
have = selfupdate.installedVersion();
if have.kind == "clone"
    printInfo("Setup scripts: " + have.text + ", not updated automatically.");
    return
end
try
    new = selfupdate.latestRelease(10);
catch err
    printInfo(err.message + " Continuing with " + have.text + ".");
    return
end
if ~selfupdate.isNewer(new.version, have.version)
    printInfo("Setup scripts: " + have.text + ", up to date.");
    return
end
if ~selfupdate.canAsk()
    printInfo("A newer version of these setup scripts is available: " + have.text + " -> " + new.version + ...
        ". To update, run agenticMATLAB_selfUpdate.");
    return
end
answer = askChoice("Update these scripts", "A newer version of these setup scripts is available: " + ...
    have.text + " -> " + new.version + "." + newline + "Update them now? Then run setup again.", ["Update", "Not now"], "Update");
if answer ~= "Update", return; end
try
    result = agenticMATLAB_selfUpdate();
    updated = result.status == "updated";
catch err
    if err.identifier == "agenticMATLAB_selfUpdate:restoreFailed", rethrow(err); end
    printWarn(["The scripts were not updated: " + err.message, "Setup continues with " + have.text + "."]);
end
end
