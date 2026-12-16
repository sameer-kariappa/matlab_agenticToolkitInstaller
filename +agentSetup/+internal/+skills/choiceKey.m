function key = choiceKey(kit, group)
% The key of a skill group in the choices map: "matk/<group>" or "satk/<group>".
key = char(lower(kit + "/" + group));
end
