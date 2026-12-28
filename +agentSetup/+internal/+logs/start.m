function stop = start(name)
% Save everything the Command Window shows from here on, in a new log file:
%   ~/.matlab-agentic-setup/logs/<date>_<time>_<name>.log
% Keep the returned object: the log ends when it is cleared, so also after an error or
% Ctrl+C. [] when a log is already running (agenticMATLAB_setup runs
% agenticMATLAB_registerSkills: one log for both) or when the file cannot be written,
% which only warns. Uses MATLAB's diary; a diary of yours is continued afterwards.
arguments
    name (1,1) string
end
import agentSetup.internal.*
import agentSetup.internal.util.*
stop = [];
if logs.activeFile() ~= "", return; end
try
    if ~isfolder(logs.folder()), mkdir(logs.folder()); end
    base = fullfile(logs.folder(), string(datetime("now", "Format", "yyyy-MM-dd_HHmmss")) + "_" + name);
    file = base + ".log";
    n = 1;
    while isfile(file)                 % two runs in one second
        n = n + 1;
        file = base + "_" + n + ".log";
    end
    writeText(file, join([name, "Date:   " + string(datetime("now", "Format", "yyyy-MM-dd HH:mm:ss")), ...
        "Scripts: " + scriptsVersion(), "MATLAB: R" + version("-release") + " (" + version + ")", "System: " + computer("arch"), "", ""], newline));
    wasOn = string(get(0, "Diary")) == "on";
    oldFile = get(0, "DiaryFile");
    diary(file);
catch err
    printWarn("No log file is saved for this run: " + err.message);
    return
end
logs.activeFile(file);
stop = onCleanup(@() finish(file, wasOn, oldFile));
printInfo("Log file: " + file);
end

function txt = scriptsVersion()
have = agentSetup.internal.selfupdate.installedVersion();
txt = strtrim(have.text + " " + have.commit);
end

function finish(file, wasOn, oldFile)
% End the log, make it plain text, and give the diary back.
import agentSetup.internal.*
import agentSetup.internal.util.*
diary off
logs.activeFile("");
txt = "";
try
    txt = logs.clean(fileread(file));
    writeText(file, txt);
catch err
    printWarn("Could not tidy the log file: " + err.message);
end
set(0, "DiaryFile", oldFile);
if wasOn                               % your own diary: add this run, then go on
    fid = fopen(oldFile, "a", "n", "UTF-8");
    if fid > 0
        fprintf(fid, "%s", txt);
        fclose(fid);
    end
    diary on
end
printInfo("Log saved: " + file);
end
