function s = q(p)
% Double-quote a path for the shell.
s = """" + string(p) + """";
end
