function [choices, saved] = chooseGroups(kits, choices, old, base, win)
% One scrolling list with a section per toolkit, one checkbox per skill group
% with its skills listed below.
% Ticked = Yes. Required groups, and in a project list the main-list groups (base),
% are shown ticked and locked. The top shows each release and what changed since
% the list was last written. win: title and intro text. Register these skills keeps
% the ticked groups (saved is true); Cancel or closing the window keeps choices as they were.
import agentSetup.internal.*
import agentSetup.internal.util.*
fig = uifigure("Name", win.title, ...
    "Tag", "agenticMATLAB_registerSkills.chooser", "Position", [100 100 860 720]);
movegui(fig, "center");
fig.CloseRequestFcn = @(f, ~) finish(f, "cancel");

main = uigridlayout(fig, [5 1], "RowHeight", {"fit", "fit", "fit", "1x", "fit"});

% Releases: one line per toolkit.
rel = strings(numel(kits), 1);
for k = 1:numel(kits)
    kt = kits(k);
    rel(k) = sprintf("%s  %s%s   (%s)", kt.short, kt.tag, skills.releasedText(kt), kt.status);
end
uilabel(main, "Text", rel, "FontWeight", "bold", "WordWrap", "on", "Tag", "releases");

uilabel(main, "WordWrap", "on", "Text", win.intro);

% Changes since the list was last written, with an info button for the details.
[summary, details] = skills.describeChanges(kits, old);
changeRow = uigridlayout(main, [1 2], "ColumnWidth", {"1x", 28}, "Padding", [0 0 0 0]);
uilabel(changeRow, "Text", summary, "WordWrap", "on", "FontAngle", "italic", "Tag", "changes");
hasDetails = ~isempty(details);
infoBtn = uibutton(changeRow, "Text", char(9432), "FontSize", 16, "Tag", "changeDetails", ...
    "Tooltip", ternary(hasDetails, strjoin(details, newline), ""), ...
    "Visible", ternary(hasDetails, "on", "off"), ...
    "ButtonPushedFcn", @(~, ~) uialert(fig, strjoin(details, newline), ...
    "Changes since the last update", "Icon", "info"));
infoBtn.Layout.Column = 2;

% One scrolling list: a large heading and a rule per toolkit, then its groups
% (required groups first), indented under the heading.
sections = cell(1, numel(kits));
heights = {};
for k = 1:numel(kits)
    kt = kits(k);
    groups = kt.groups(arrayfun(@(g) any(kt.skills(:, 1) == g.name), kt.groups));
    [~, order] = sort(~[groups.required]);           % required groups first (sort is stable)
    sections{k} = groups(order);
    if k > 1, heights{end+1} = 18; end %#ok<AGROW>  % space before the next toolkit
    heights = [heights, {"fit", 1}, repmat({"fit"}, 1, 2 * numel(sections{k}))]; %#ok<AGROW>
end
grid = uigridlayout(main, [numel(heights), 3], "RowHeight", heights, ...
    "ColumnWidth", {22, 18, "1x"}, "RowSpacing", 3, "Scrollable", "on", "Tag", "groupList");

boxes = struct("kit", {}, "group", {}, "cb", {});
shared = skills.sharedGroups(kits);              % ticked together, see skills.linkShared
row = 0;
for k = 1:numel(kits)
    kt = kits(k);
    groups = sections{k};
    if k > 1, row = row + 1; end
    heading = uilabel(grid, "Text", kt.name + " (" + kt.short + ")", "FontWeight", "bold", ...
        "FontSize", 20, "Tag", "heading." + kt.short);
    heading.Layout.Row = row + 1;
    heading.Layout.Column = [1 3];
    rule = uipanel(grid, "BorderType", "none", "BackgroundColor", [0.55 0.55 0.55]);
    rule.Layout.Row = row + 2;
    rule.Layout.Column = [1 3];
    row = row + 2;
    for i = 1:numel(groups)
        g = groups(i);
        members = kt.skills(kt.skills(:, 1) == g.name, 2);
        label = sprintf("%s   (%d skill%s)", g.name, numel(members), plural(numel(members)));
        fromMain = isKey(base, skills.choiceKey(kt.short, g.name));
        locked = g.required || fromMain;
        if g.required
            label = label + "   required: always included";
        elseif fromMain
            label = label + "   from your main list (all projects)";
        elseif any(g.name == shared)
            others = kits(arrayfun(@(o) o.short ~= kt.short && any([o.groups.name] == g.name), kits));
            label = label + "   also in " + strjoin([others.short], " and ") + ": ticked together";
        end
        cb = uicheckbox(grid, "Text", label, "FontWeight", "bold", ...
            "Value", locked || skills.getChoice(choices, kt.short, g.name) == "Yes", ...
            "Enable", ternary(locked, "off", "on"), "ValueChangedFcn", @(src, ~) tickShared(g.name, src.Value));
        cb.Layout.Row = row + 1;
        cb.Layout.Column = [2 3];             % indented under the toolkit heading
        skillsLabel = uilabel(grid, "Text", strjoin(members, ", "), "WordWrap", "on", ...
            "FontColor", [0.5 0.5 0.5]);
        skillsLabel.Layout.Row = row + 2;
        skillsLabel.Layout.Column = 3;        % indented under the checkbox
        row = row + 2;
        if ~locked
            boxes(end+1) = struct("kit", kt.short, "group", g.name, "cb", cb); %#ok<AGROW>
        end
    end
end

bar = uigridlayout(main, [1 5], "ColumnWidth", {"fit", "fit", "1x", "fit", "fit"}, "Padding", [0 0 0 0]);
uibutton(bar, "Text", "Tick all", "ButtonPushedFcn", @(~, ~) setAll(true));
uibutton(bar, "Text", "Clear all", "ButtonPushedFcn", @(~, ~) setAll(false));
uilabel(bar, "Text", "");
uibutton(bar, "Text", "Cancel", "ButtonPushedFcn", @(~, ~) finish(fig, "cancel"));
uibutton(bar, "Text", "Register these skills", "FontWeight", "bold", "Tag", "save", ...
    "ButtonPushedFcn", @(~, ~) finish(fig, "save"));

    function tickShared(name, value)
        for box = boxes([boxes.group] == name), box.cb.Value = value; end
    end

    function setAll(value)
        for box = boxes, box.cb.Value = value; end
    end

fig.UserData = "cancel";
uiwait(fig);
saved = isvalid(fig) && fig.UserData == "save";
if saved
    for b = boxes
        choices(skills.choiceKey(b.kit, b.group)) = ternary(b.cb.Value, "Yes", "No");
    end
end
if isvalid(fig), delete(fig); end
end

function finish(fig, how)
fig.UserData = how;
uiresume(fig);
end
