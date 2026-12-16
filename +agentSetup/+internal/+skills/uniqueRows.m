function rows = uniqueRows(rows)
% A skill listed twice (required group, main list, project list) is set up once.
if isempty(rows), return; end
[~, firstIdx] = unique(rows(:, 3), "stable");
rows = rows(sort(firstIdx), :);
end
