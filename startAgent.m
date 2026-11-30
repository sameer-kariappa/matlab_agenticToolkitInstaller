function startAgent(agent)
%STARTAGENT  Start a coding agent on the current MATLAB folder.
%
%   startAgent("claude")    Claude Code
%   startAgent("cursor")    Cursor
%
%   The agent name is required.
%
%   Run it from the project folder. It:
%     1  Registers the skills for this project:
%        registerMatlabSkills(Scope="project"). The skills window shows your
%        main-list groups ticked and locked; tick any extra groups this project needs.
%     2  Shares this MATLAB session with the agent (shareMATLABSession), so its
%        MATLAB tools use this session and its current folder.
%     3  Opens the agent on this folder: the Claude desktop app's Code tab, or Cursor.
%
%   See also REGISTERMATLABSKILLS, SETUPMATLABAGENTS, SHAREMATLABSESSION.

arguments
    agent (1,1) string = ""
end
agent = lower(agent);
if ~any(agent == ["claude", "cursor"])
    error("startAgent:noAgent", ...
        "Say which agent to start: startAgent(""claude"") or startAgent(""cursor"").");
end

project = string(pwd);
name = ternary(agent == "claude", "Claude", "Cursor");
fprintf("\n== Start %s in %s\n", name, project);

% 1. Skills for this project
fprintf("\n-- 1. Register skills for this project\n");
registerMatlabSkills(Scope="project", ProjectFolder=project, ShowBanner=false);

% 2. Share this MATLAB session
fprintf("\n-- 2. Share this MATLAB session\n");
if exist("shareMATLABSession", "file") == 0 && exist("shareMATLABSession", "builtin") == 0
    fprintf(2, "  [WARN] shareMATLABSession not found. Run setupMatlabAgents, then restart MATLAB.\n");
else
    try
        shareMATLABSession();
        fprintf("  [ OK ] Shared.\n");
    catch err
        fprintf(2, "  [WARN] shareMATLABSession failed: %s\n", err.message);
    end
end

% 3. Open the agent on this folder
fprintf("\n-- 3. Open %s\n", name);
if agent == "claude"
    url = "claude://code/new?folder=" + urlEncode(project);
    cmd = ternary(ispc, sprintf('start "" "%s"', url), sprintf('open "%s"', url));
elseif ismac
    cmd = sprintf('open -a Cursor "%s"', project);
else
    cmd = sprintf('cursor "%s"', project);    % Cursor's command, on the PATH after a normal install
end
[status, out] = system(cmd);
if status == 0
    fprintf("  [ OK ] Opened %s on this folder.\n\n", name);
else
    fprintf(2, "  [WARN] Could not open %s: %s\n", name, strtrim(out));
    fprintf("         Open this folder yourself: %s\n\n", project);
end
end

function out = urlEncode(str)
% Percent-encode everything except unreserved URL characters.
out = "";
for c = unicode2native(char(str), "UTF-8")
    if (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || (c >= 48 && c <= 57) || any(c == double('-_.~'))
        out = out + char(c);
    else
        out = out + sprintf("%%%02X", c);
    end
end
end

function out = ternary(c, a, b)
if c, out = a; else, out = b; end
end
