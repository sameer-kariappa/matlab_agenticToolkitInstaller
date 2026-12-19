function file = serverFile()
% The Polyspace MCP server program, in the installer's storage folder.
import agentSetup.internal.*
import agentSetup.internal.util.*
file = string(fullfile(fileparts(catalog.toolkitsRoot()), "bin", "polyspace-mcp-server" + ternary(ispc, ".exe", "")));
end
