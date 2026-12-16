function files = agentMcpFiles(plat)
% The agents' user-level MCP configuration files.
home = plat.home;
files = string(fullfile(home, [".claude.json", ".cursor/mcp.json", ".copilot/mcp-config.json", ...
    ".codex/config.toml", ".gemini/settings.json"]));
if plat.isMac
    files(end+1) = fullfile(home, "Library", "Application Support", "Code", "User", "mcp.json");
elseif plat.isWindows
    files(end+1) = fullfile(getenv("APPDATA"), "Code", "User", "mcp.json");
else
    files(end+1) = fullfile(home, ".config", "Code", "User", "mcp.json");
end
end
