function mode = savedMode()
% "all" (the default): the installer's agents, Cursor and Grok Build. "Cursor":
% Cursor and Grok Build only, after agenticMATLAB_setup with Agents="Cursor" or "GrokBuild".
mode = "all";
if ispref("MatlabAgenticToolkits", "Agents")
    a = string(getpref("MatlabAgenticToolkits", "Agents"));
    if ~isempty(a) && all(a == "Cursor"), mode = "Cursor"; end
end
end
