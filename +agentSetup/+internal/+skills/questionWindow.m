function fig = questionWindow(q, visible)
% The window for skills.questionText. The answer (q.yes or q.no) is left in fig.UserData and
% uiresume is called; closing the window is q.no.
arguments
    q (1,1) struct
    visible (1,1) string = "on"
end
import agentSetup.internal.util.*
hasAbout = q.about ~= "";
nFacts = size(q.facts, 1);
fig = uifigure("Name", "Set up agentic MATLAB", "Tag", "agenticMATLAB_setup.skills", ...
    "Position", [100 100 600, 170 + 22 * nFacts + 105 * hasAbout + 26 * (q.note ~= "")], ...
    "Visible", visible, "UserData", q.no);
movegui(fig, "center");
fig.CloseRequestFcn = @(~, ~) finish(q.no);
main = uigridlayout(fig, [8 1], "RowHeight", [repmat({"fit"}, 1, 6), {"1x", "fit"}], "RowSpacing", 10);
addText(q.title, 1, "FontWeight", "bold", "FontSize", 15);
addText(q.done, 2);
facts = uigridlayout(main, [nFacts 2], "RowHeight", repmat({"fit"}, 1, nFacts), ...
    "ColumnWidth", {90, "1x"}, "RowSpacing", 4, "Padding", [0 0 0 0]);
facts.Layout.Row = 3;
for k = 1:nFacts
    uilabel(facts, "Text", q.facts(k, 1), "FontColor", [0.5 0.5 0.5], "VerticalAlignment", "top");
    uilabel(facts, "Text", q.facts(k, 2), "WordWrap", "on", "VerticalAlignment", "top");
end
if hasAbout
    about = uigridlayout(main, [2 1], "RowHeight", {"fit", "fit"}, "RowSpacing", 2, "Padding", [0 4 0 4]);
    about.Layout.Row = 4;
    uilabel(about, "Text", "What are skills?", "FontWeight", "bold");
    uilabel(about, "Text", q.about, "WordWrap", "on", "Tag", "about");
end
addText(q.ask, 5, "Tag", "ask");
if q.note ~= "", addText(q.note, 6, "Tag", "note"); end
bar = uigridlayout(main, [1 3], "ColumnWidth", {"1x", "fit", "fit"}, "Padding", [0 0 0 0]);
bar.Layout.Row = 8;
uilabel(bar, "Text", "");
uibutton(bar, "Text", q.no, "Tag", "no", "ButtonPushedFcn", @(~, ~) finish(q.no));
yesButton = uibutton(bar, "Text", q.yes, "FontWeight", "bold", "Tag", "yes", "ButtonPushedFcn", @(~, ~) finish(q.yes));
if visible == "on", focus(yesButton); end      % for the Enter key

    function addText(txt, row, varargin)
        h = uilabel(main, "Text", txt, "WordWrap", "on", varargin{:});
        h.Layout.Row = row;
    end

    function finish(answer)
        fig.UserData = answer;
        uiresume(fig);
    end
end
