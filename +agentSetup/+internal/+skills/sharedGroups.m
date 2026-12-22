function names = sharedGroups(kits)
% The skill group names that more than one of these toolkits has.
names = strings(1, 0);
each = arrayfun(@(k) {unique([k.groups.name])}, kits);
each = [strings(1, 0), each{:}];
for g = unique(each)
    if nnz(each == g) > 1, names(end+1) = g; end %#ok<AGROW>
end
end
