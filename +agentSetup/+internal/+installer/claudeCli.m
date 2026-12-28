function exe = claudeCli()
% Locate the Claude Code CLI ("" if none).
exe = agentSetup.internal.util.findCommand("claude");
end
