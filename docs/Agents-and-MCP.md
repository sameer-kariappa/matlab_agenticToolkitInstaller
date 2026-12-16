# Agents and the MATLAB MCP Server

[Back to the README](../README.md)

- [Connect to a MATLAB Session](#connect-to-a-matlab-session)
- [Codex and GitHub Copilot](#codex-and-github-copilot)
- [Tool Timeout](#tool-timeout)

## Connect to a MATLAB Session

By default, your agent creates a new MATLAB session when you call it. To connect your agent to an existing
MATLAB session, run this command in that session:

```matlab
shareMATLABSession()
```

If you are running multiple MATLAB sessions, the agent connects to the MATLAB session where you most
recently ran this command. You can also add this command to your
[`startup.m`](https://www.mathworks.com/help/matlab/ref/startup.html) file. For details, see
[MATLAB MCP Server](https://github.com/matlab/matlab-mcp-server/tree/main#arguments).

> [!TIP]
> Keep your agent's working folder and the MATLAB current folder the same.

## Codex and GitHub Copilot

`setupMatlabAgents()` sets up Codex and GitHub Copilot through the Agentic Toolkit Installer, the same way as
Claude Code. You can also run the installer yourself in a terminal (`agentic-toolkit-installer install`); see
the [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer) documentation.

For Codex, you can tune two settings in the `[mcp_servers.matlab]` section of `~/.codex/config.toml`:

- On Windows, add `env_vars = ["WINDIR"]`. Codex removes environment variables from MCP server processes, and
  Simulink needs `WINDIR`.
- For long MATLAB operations, such as test suites and simulations, add `tool_timeout_sec = 600` or higher. See
  [Tool Timeout](#tool-timeout).

For details, see
[Configuration and Troubleshooting](https://github.com/matlab/matlab-agentic-toolkit/blob/main/Configuration_and_Troubleshooting.md)
in the MATLAB Agentic Toolkit.

## Tool Timeout

Many MATLAB operations, such as simulations and test suites, take longer than the default tool timeout of some
agents. If your agent has a tool timeout setting for MCP servers, increase it, for example to 600 seconds.
