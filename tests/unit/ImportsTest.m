classdef ImportsTest < matlab.unittest.TestCase
    % Static check of every script and namespace file: each function imports the
    % namespace functions it calls, and no variable hides a namespace it calls into.
    % Functions in a namespace, and local functions in the scripts, each need their
    % own import line (an import does not carry over to the next local function),
    % and a missing one only fails when that line runs.

    properties (TestParameter)
        File = ImportsTest.codeFiles()
    end

    methods (Static)
        function files = codeFiles()
            root = ImportsTest.repoRoot();
            d = dir(fullfile(root, "+agentSetup", "**", "*.m"));
            d = d(~strcmp({d.name}, 'Contents.m'));
            files = [fullfile(root, ["agenticMATLAB_setup.m", "agenticMATLAB_registerSkills.m", ...
                "setupMatlabAgents.m", "registerMatlabSkills.m"]), ...
                string(fullfile({d.folder}, {d.name}))];
            names = erase(extractAfter(files, strlength(root) + 1), ["+agentSetup", "+internal", "+", ".m"]);
            names = matlab.lang.makeValidName(strip(replace(names, ["/", "\"], "_"), "_"));
            files = cell2struct(cellstr(files), cellstr(names), 2);
        end

        function root = repoRoot()
            root = string(fileparts(fileparts(fileparts(mfilename("fullpath")))));
        end

        function out = codeOnly(line)
            % line without its comment, and with the text inside strings blanked, so
            % that a "%" in a string such as 'rm %s' does not hide the rest of the line.
            c = char(line);
            keep = true(size(c));
            inString = '';
            prev = ' ';
            k = 1;
            while k <= numel(c)
                ch = c(k);
                if ~isempty(inString)
                    if ch == inString
                        if k < numel(c) && c(k + 1) == inString    % doubled quote inside the string
                            keep(k:k+1) = false;
                            k = k + 2;
                            continue
                        end
                        inString = '';
                    else
                        keep(k) = false;
                    end
                elseif ch == '%'
                    keep(k:end) = false;
                    break
                elseif ch == '"' || (ch == '''' && ~(isstrprop(prev, "alphanum") || any(prev == '_)]}.''')))
                    inString = ch;                                  % a quote after a name is a transpose
                end
                prev = ch;
                k = k + 1;
            end
            c(~keep) = ' ';
            out = string(c);
        end

        function [subs, top] = namespace()
            % subs: sub-namespace name -> its function names. top: functions directly
            % in +agentSetup/+internal.
            base = fullfile(ImportsTest.repoRoot(), "+agentSetup", "+internal");
            subs = struct();
            for d = dir(fullfile(base, "+*")).'
                f = dir(fullfile(base, d.name, "*.m"));
                f = f(~strcmp({f.name}, 'Contents.m'));
                [~, names] = fileparts(string({f.name}));
                subs.(erase(d.name, "+")) = names;
            end
            f = dir(fullfile(base, "*.m"));
            [~, top] = fileparts(string({f.name}));
        end
    end

    methods (Test)
        function namespaceCallsAreImported(testCase, File)
            [subs, top] = ImportsTest.namespace();
            subNames = string(fieldnames(subs)).';
            lines = splitlines(string(fileread(File)));
            % Each function, and in a classdef file each method. (A nested function
            % shares the imports of the function it is in, so it is part of that one.)
            if startsWith(strtrim(lines(1)), "classdef")
                starts = find(startsWith(strtrim(lines), "function "));
            else
                starts = find(startsWith(lines, "function "));
            end
            names = arrayfun(@(i) string(regexp(lines(i), ...
                '^\s*function\s+(?:\[[^\]]*\]\s*=\s*|\w+\s*=\s*)?(\w+)', "tokens", "once")), starts);
            for k = 1:numel(starts)
                last = numel(lines);
                if k < numel(starts), last = starts(k + 1) - 1; end
                seg = lines(starts(k):last);
                header = seg(1);
                code = arrayfun(@ImportsTest.codeOnly, seg);   % no comments or string contents
                code(1) = regexprep(code(1), '^\s*function[^)]*\)?', "");
                code = strjoin(code, newline);
                imports = strtrim(seg(startsWith(strtrim(seg), "import ")));
                where = sprintf("%s: function %s", File, names(k));
                callsInternal = false;
                for s = subNames
                    if ~isempty(regexp(code, "(?<![.\w])" + s + "\.\w+\s*\(", "once"))
                        callsInternal = true;
                        % A variable or argument of the same name would be indexed instead.
                        testCase.verifyEmpty(regexp(code + newline + header, ...
                            "(?<![.\w])" + s + "\s*=[^=]|for\s+" + s + "\s*=|[(,\[]\s*" + s + "\s*[,)\]]", "once"), ...
                            where + " uses a variable named " + s + " and calls " + s + ".*");
                    end
                    for u = setdiff(subs.(s), names)             % a local function of the same name wins
                        if ~isempty(regexp(code, "(?<![.\w])" + u + "\s*\(", "once"))
                            testCase.verifyTrue(any(imports == "import agentSetup.internal." + s + ".*") || ...
                                any(imports == "import agentSetup.internal." + s + "." + u), ...
                                where + " calls " + s + "." + u + " without importing it.");
                        end
                    end
                end
                for t = setdiff(top, names)
                    if ~isempty(regexp(code, "(?<![.\w])" + t + "\s*\(", "once")), callsInternal = true; end
                end
                if callsInternal
                    testCase.verifyTrue(any(imports == "import agentSetup.internal.*"), ...
                        where + " calls agentSetup.internal without importing it.");
                end
            end
        end
    end
end
