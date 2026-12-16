function c = getChoice(choices, kit, group)
import agentSetup.internal.*
key = skills.choiceKey(kit, group);
if isKey(choices, key), c = string(choices(key)); else, c = "No"; end
end
