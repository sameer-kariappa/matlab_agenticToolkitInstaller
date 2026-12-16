function s = releasedText(kit)
% " (released <date>)" when the release date is known (GitHub reads only).
import agentSetup.internal.util.*
s = ternary(kit.date == "", "", " (released " + kit.date + ")");
end
