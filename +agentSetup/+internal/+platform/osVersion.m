function v = osVersion()
% Operating system name and version, e.g. "macOS 15.4", "Microsoft Windows [Version 10.0.22631]".
v = "version unknown";
try
    if ismac
        [st, out] = system('sw_vers -productVersion');
        if st == 0, v = "macOS " + strtrim(string(out)); end
    elseif ispc
        [st, out] = system('ver');
        if st == 0, v = strtrim(string(out)); end
    elseif isfile("/etc/os-release")
        tok = regexp(fileread("/etc/os-release"), 'PRETTY_NAME="?([^"\n]+)', "tokens", "once");
        if ~isempty(tok), v = string(tok{1}); end
    end
catch
    % keep "version unknown"
end
end
