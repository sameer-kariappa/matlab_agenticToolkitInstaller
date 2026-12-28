function exe = download(plat, setupDir, installerPath)
% The Agentic Toolkit Installer to use: installerPath when given, otherwise the
% latest release for this OS, downloaded into setupDir. An older version there is kept in
% setupDir/archive (installer.swapIn). Made executable (and on
% macOS taken out of quarantine).
import agentSetup.internal.*
import agentSetup.internal.util.*
if ~isfolder(setupDir), mkdir(setupDir); end
exe = string(installerPath);
if exe == ""
    exe = string(fullfile(setupDir, plat.exeName));
    url = "https://github.com/matlab/agentic-toolkit-installer/releases/latest/download/" + plat.asset;
    printInfo("Downloading " + url);
    printInfo("        to  " + exe);
    newFile = fullfile(setupDir, "new-" + plat.exeName);   % a failed download leaves the old one alone
    try
        websave(newFile, url, weboptions("Timeout", 180));
    catch err
        if isfile(newFile), delete(newFile); end
        error("agenticMATLAB_setup:downloadFailed", ...
            "Could not download the Agentic Toolkit Installer from GitHub: %s\n" + ...
            "Check your internet connection (and proxy), then run setup again. Or download %s\n" + ...
            "from github.com/matlab/agentic-toolkit-installer/releases yourself and run\n" + ...
            "agenticMATLAB_setup(toolkits, InstallerPath=""<downloaded file>"").", err.message, plat.asset);
    end
    d = dir(newFile);
    printOK(sprintf("Downloaded (%.1f MB).", d.bytes / 1e6));
    makeRunnable(newFile, plat);
    archived = installer.swapIn(newFile, exe);
    if archived ~= "", printInfo("Older version kept: " + archived); end
elseif ~isfile(exe)
    error("agenticMATLAB_setup:noInstaller", "InstallerPath not found: %s", exe);
else
    printInfo("Using the installer you gave: " + exe);
end
makeRunnable(exe, plat);
end

function makeRunnable(exe, plat)
import agentSetup.internal.util.*
if ~plat.isWindows
    [~, ~] = system(sprintf('chmod +x %s', q(exe)));
    if plat.isMac   % files fetched outside a browser are normally not quarantined; clear it just in case
        [~, ~] = system(sprintf('xattr -d com.apple.quarantine %s 2>/dev/null', q(exe)));
    end
end
end
