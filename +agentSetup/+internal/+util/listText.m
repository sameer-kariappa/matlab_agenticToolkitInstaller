function txt = listText(items, word)
% Items as in a sentence: "a", "a and b", "a, b, and c". word: "and" or "or".
arguments
    items (1,:) string
    word (1,1) string = "and"
end
n = numel(items);
if n < 3
    txt = strjoin(items, " " + word + " ");
else
    txt = strjoin(items(1:n-1), ", ") + ", " + word + " " + items(n);
end
end
