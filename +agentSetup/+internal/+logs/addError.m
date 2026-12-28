function addError(err)
% Add the error that stops the run to its log. MATLAB shows it only after the log has
% ended. Nothing more is logged after this.
import agentSetup.internal.*
file = logs.activeFile();
if file == "", return; end
diary off
fid = fopen(file, "a", "n", "UTF-8");
if fid < 0, return; end
fprintf(fid, "\nStopped by an error (%s):\n%s\n", err.identifier, getReport(err, "extended", "hyperlinks", "off"));
fclose(fid);
end
