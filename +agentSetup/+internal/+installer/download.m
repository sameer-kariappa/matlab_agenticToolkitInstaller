function exe = download(plat, setupDir, installerPath)
% The Agentic Toolkit Installer to use: installerPath when given, otherwise the
% latest release for this OS, downloaded into setupDir. Made executable (and on
% macOS taken out of quarantine).
import agentSetup.internal.util.*
if ~isfolder(setupDir), mkdir(setupDir); end
exe = string(installerPath);
if exe == ""
    exe = string(fullfile(setupDir, plat.exeName));
    url = "https://github.com/matlab/agentic-toolkit-installer/releases/latest/download/" + plat.asset;
    printInfo("Downloading " + url);
    printInfo("        to  " + exe);
    try
        websave(exe, url, weboptions("Timeout", 180));
    catch err
        error("setupMatlabAgents:downloadFailed", ...
            "Could not download the Agentic Toolkit Installer from GitHub: %s\n" + ...
            "Check your internet connection (and proxy), then run setup again. Or download %s\n" + ...
            "from github.com/matlab/agentic-toolkit-installer/releases yourself and run\n" + ...
            "setupMatlabAgents(InstallerPath=""<downloaded file>"").", err.message, plat.asset);
    end
    d = dir(exe);
    printOK(sprintf("Downloaded (%.1f MB).", d.bytes / 1e6));
elseif ~isfile(exe)
    error("setupMatlabAgents:noInstaller", "InstallerPath not found: %s", exe);
else
    printInfo("Using the installer you gave: " + exe);
end
if ~plat.isWindows
    [~, ~] = system(sprintf('chmod +x %s', q(exe)));
    if plat.isMac   % files fetched outside a browser are normally not quarantined; clear it just in case
        [~, ~] = system(sprintf('xattr -d com.apple.quarantine %s 2>/dev/null', q(exe)));
    end
end
end
