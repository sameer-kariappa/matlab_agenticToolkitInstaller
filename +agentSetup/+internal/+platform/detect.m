function plat = detect()
% Work out OS/arch, the installer asset name for it and the user's home folder.
import agentSetup.internal.util.*
arch = computer("arch");
plat.isWindows = ispc;
plat.isMac = ismac;
plat.home = homeFolder();
switch arch
    case "maca64"
        plat.label = "macOS (Apple Silicon)";  plat.asset = "agentic-toolkit-installer-macos-arm64";
    case "maci64"
        plat.label = "macOS (Intel)";          plat.asset = "agentic-toolkit-installer-macos-x64";
    case "glnxa64"
        plat.label = "Linux (x64)";            plat.asset = "agentic-toolkit-installer-linux-x64";
    case "win64"
        plat.label = "Windows (x64)";          plat.asset = "agentic-toolkit-installer-windows-x64.exe";
    otherwise
        error("agenticMATLAB_setup:unsupportedOS", "Unsupported platform: %s", arch);
end
if plat.isWindows
    plat.exeName = "agentic-toolkit-installer.exe";
    plat.serverName = "matlab-mcp-server.exe";
else
    plat.exeName = "agentic-toolkit-installer";
    plat.serverName = "matlab-mcp-server";
end
end
