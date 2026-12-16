function tf = isOldInstallPath(txt)
% True where the text names a path from the old setups.
txt = lower(replace(string(txt), "\", "/"));
tf = contains(txt, ["/.matlab/agentic-toolkits", "/.simulink-agentic-toolkit", "matlab-mcp-core-server"]);
end
