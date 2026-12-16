function tf = telemetryOff(storage)
% True when the installer's state.yaml says telemetry was turned off
% ("disable-telemetry: true"), so the Cursor entry matches the installer's entries.
stateFile = fullfile(storage, "state.yaml");
tf = storage ~= "" && isfile(stateFile) && ...
    ~isempty(regexp(fileread(stateFile), "^disable-telemetry:\s*true\s*$", "once", "lineanchors"));
end
