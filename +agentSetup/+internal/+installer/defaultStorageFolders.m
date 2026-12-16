function folders = defaultStorageFolders(plat)
% Where the Agentic Toolkit Installer keeps its data by default on each OS.
import agentSetup.internal.*
folders = [ ...
    string(fullfile(plat.home, "Library", "Application Support", "MathWorks", "Agentic Toolkits", "v1")), ...
    string(fullfile(getenv("APPDATA"), "MathWorks", "Agentic Toolkits", "v1")), ...        % Windows (Roaming)
    string(fullfile(getenv("LOCALAPPDATA"), "MathWorks", "Agentic Toolkits", "v1")), ...   % fallback
    string(fullfile(plat.home, ".MathWorks", "AgenticToolkits", "v1")), ...                 % Linux
    string(fullfile(plat.home, ".local", "share", "MathWorks", "Agentic Toolkits", "v1"))];   % Linux, older installers
saved = savedPref("StorageFolder");
if saved ~= "", folders = [saved, folders]; end
end
