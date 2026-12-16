function home = homeFolder()
% The user's home folder: %USERPROFILE% on Windows, $HOME elsewhere. Every file
% these scripts read or write in the home folder is found from here, so tests can
% point it at a temporary folder by setting the environment variable.
import agentSetup.internal.util.ternary
home = string(getenv(ternary(ispc, "USERPROFILE", "HOME")));
end
