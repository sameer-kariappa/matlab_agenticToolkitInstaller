function s = quote(v)
% A TOML string for v: a literal string ('...', no escapes, so Windows paths stay
% as they are) unless v contains a quote, then a basic string with escapes.
v = string(v);
if ~contains(v, "'") && ~contains(v, newline)
    s = "'" + v + "'";
else
    s = """" + replace(replace(v, "\", "\\"), """", "\""") + """";
end
end
