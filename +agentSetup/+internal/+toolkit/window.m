function fig = window(ticked, visible)
% The window of toolkit.ask: a checkbox per toolkit, and what this computer has for it.
% Continue needs at least one tick. The choice is left in fig.UserData (empty: cancelled),
% and uiresume is called.
arguments
    ticked (1,:) string
    visible (1,1) string = "on"
end
import agentSetup.internal.*
import agentSetup.internal.util.*
kits = toolkit.list(["matk", "satk", "patk"]);
polyspaceInfo = polyspace.findInstall();
notes = [ ...
    "Tools and skills for MATLAB. Found: R" + version("-release") + ".", ...
    "Tools and skills for Simulink. " + ternary(isempty(ver("simulink")), ...
        "Simulink was not found in this MATLAB.", "Found in this MATLAB."), ...
    "Tools and skills for Polyspace (R2025a or later). " + ternary(polyspaceInfo.root == "", ...
        "Polyspace was not found on this computer.", "Found: " + strjoin(polyspaceInfo.names, ", ") + ".")];

fig = uifigure("Name", "Set up agentic MATLAB", "Tag", "agenticMATLAB_setup.toolkits", ...
    "Position", [100 100 560 265], "Visible", visible, "UserData", strings(1, 0));
movegui(fig, "center");
fig.CloseRequestFcn = @(~, ~) finish(strings(1, 0));
main = uigridlayout(fig, [3 1], "RowHeight", {"fit", "1x", "fit"}, "RowSpacing", 14);
uilabel(main, "Text", "Which toolkits do you want in your coding agents?", ...
    "FontWeight", "bold", "FontSize", 15);
g = uigridlayout(main, [6 2], "RowHeight", repmat({"fit"}, 1, 6), "ColumnWidth", {18, "1x"}, ...
    "RowSpacing", 4, "Padding", [0 0 0 0]);
boxes = gobjects(1, 3);
for k = 1:3
    boxes(k) = uicheckbox(g, "Text", kits(k).name, "FontWeight", "bold", "FontSize", 13, ...
        "Value", any(ticked == kits(k).key), "Tag", kits(k).key, "ValueChangedFcn", @(~, ~) update());
    boxes(k).Layout.Row = 2 * k - 1;
    boxes(k).Layout.Column = [1 2];
    note = uilabel(g, "Text", notes(k), "WordWrap", "on", "FontColor", [0.5 0.5 0.5]);
    note.Layout.Row = 2 * k;
    note.Layout.Column = 2;
end
bar = uigridlayout(main, [1 3], "ColumnWidth", {"1x", "fit", "fit"}, "Padding", [0 0 0 0]);
uilabel(bar, "Text", "");
uibutton(bar, "Text", "Cancel", "Tag", "cancel", "ButtonPushedFcn", @(~, ~) finish(strings(1, 0)));
go = uibutton(bar, "Text", "Continue", "FontWeight", "bold", "Tag", "continue", ...
    "ButtonPushedFcn", @(~, ~) finish([kits([boxes.Value] == 1).key]));
update();

    function update()
        go.Enable = ternary(any([boxes.Value]), "on", "off");
    end

    function finish(keys)
        fig.UserData = keys;
        uiresume(fig);
    end
end
