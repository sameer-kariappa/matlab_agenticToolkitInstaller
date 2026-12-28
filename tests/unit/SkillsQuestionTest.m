classdef SkillsQuestionTest < matlab.unittest.TestCase
    % The question at the end of setup about registering skills: what the user has
    % already, the text for each case, and the window.

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodTeardown)
        function emptyQueue(~)
            agentSetup.internal.util.autoAnswers("set", strings(1, 0));
        end
    end

    methods (Static)
        function rows = basicRows()
            rows = ["SATK", "model-based-design-core", "a"; "SATK", "model-based-design-core", "b"];
        end

        function q = ask(kits, rows, varargin)
            agentSetup.internal.toolkit.chosen(kits);
            q = agentSetup.internal.skills.questionText(agentSetup.internal.skills.registered(rows), varargin{:});
        end
    end

    methods
        function fig = open(testCase, q)
            try
                fig = agentSetup.internal.skills.questionWindow(q, "off");
            catch err
                testCase.assumeFail("No windows on this computer: " + err.message);
            end
            testCase.addTeardown(@() delete(fig));
        end
    end

    methods (Test)
        function whatIsRegistered(testCase)
            has = @agentSetup.internal.skills.registered;
            agentSetup.internal.toolkit.chosen(["matk", "satk"]);
            testCase.verifyEqual(has(strings(0, 3)).kind, "none");
            basic = has(SkillsQuestionTest.basicRows());
            testCase.verifyEqual(basic.kind, "basic");
            testCase.verifyEqual(basic.basicFor, "Simulink");
            chosen = has([SkillsQuestionTest.basicRows(); "MATK", "matlab-core", "c"]);
            testCase.verifyEqual(chosen.kind, "chosen");
            testCase.verifyEqual([chosen.nGroups, chosen.nSkills], [2 3]);
            agentSetup.internal.toolkit.chosen(["satk", "patk"]);
            both = has([SkillsQuestionTest.basicRows(); "PATK", "polyspace-core", "c"]);
            testCase.verifyEqual(both.kind, "basic");
            testCase.verifyEqual(both.basicFor, ["Simulink", "Polyspace"]);
        end

        function firstRunExplainsSkills(testCase)
            q = SkillsQuestionTest.ask("matk", strings(0, 3), ["Claude Code", "Cursor"]);
            testCase.verifySubstring(q.about, "Skills are instructions from MathWorks");
            testCase.verifySubstring(q.about, "such as writing tests or analyzing data.");
            testCase.verifyFalse(contains(q.about, "Simulink"));
            testCase.verifySubstring(q.ask, "all your projects");
            testCase.verifyEqual(q.note, "");
            testCase.verifyEqual([q.yes, q.no], ["Choose skills", "Later"]);
            testCase.verifyEqual(q.facts, ["Toolkits", "MATLAB"; "Connected", "Claude Code, Cursor"]);
        end

        function textFollowsTheToolkits(testCase)
            q = SkillsQuestionTest.ask("all", SkillsQuestionTest.basicRows(), "Cursor");
            testCase.verifySubstring(q.about, "analyzing data, building Simulink models, or reviewing Polyspace findings");
            testCase.verifySubstring(q.about, "to use MATLAB, Simulink, and Polyspace.");
            testCase.verifyEqual(q.note, "The basic Simulink skills are already registered.");
        end

        function agentsWithProblemsAreNotConnected(testCase)
            q = SkillsQuestionTest.ask("matk", strings(0, 3), "Claude Code", "Cursor");
            testCase.verifyEqual(q.facts(2, 2), "Claude Code");
            testCase.verifySubstring(q.facts(3, 2), "Cursor (see the Command Window)");
        end

        function earlierChoiceIsReviewed(testCase)
            q = SkillsQuestionTest.ask("matk", ["MATK", "matlab-core", "a"], "Cursor");
            testCase.verifyEqual([q.yes, q.no], ["Review skills", "Keep my skills"]);
            testCase.verifySubstring(q.ask, "You already have 1 skill group registered");
            testCase.verifyEqual(q.about, "");
        end

        function windowReturnsTheAnswer(testCase)
            for rows = {strings(0, 3), ["MATK", "matlab-core", "a"]}
                q = SkillsQuestionTest.ask("matk", rows{1}, "Cursor");
                fig = testCase.open(q);
                testCase.verifyEqual(fig.UserData, q.no, "Until answered.");
                for tag = ["yes", "no"]
                    button = findobj(fig, "Tag", tag);
                    button.ButtonPushedFcn(button, []);
                    testCase.verifyEqual(fig.UserData, q.(tag));
                end
                yes = findobj(fig, "Tag", "yes");
                yes.ButtonPushedFcn(yes, []);
                fig.CloseRequestFcn(fig, []);
                testCase.verifyEqual(fig.UserData, q.no, "Closing the window is no.");
                testCase.verifyEqual(isempty(findobj(fig, "Tag", "about")), q.about == "");
            end
        end

        function queuedAnswerIsTaken(testCase)
            q = SkillsQuestionTest.ask("matk", strings(0, 3), "Cursor"); %#ok<NASGU> used in evalc
            for answer = ["Choose skills", "Later"]
                agentSetup.internal.util.autoAnswers("set", answer);
                [out, yes] = evalc("agentSetup.internal.skills.askNow(q)");
                testCase.verifyEqual(yes, answer == "Choose skills");
                testCase.verifySubstring(string(out), "-> " + answer);
            end
        end

        function noDesktopIsNotAsked(testCase)
            testCase.assumeFalse(usejava("desktop"), "This MATLAB has its desktop.");
            q = SkillsQuestionTest.ask("matk", strings(0, 3), "Cursor"); %#ok<NASGU> used in evalc
            [out, yes] = evalc("agentSetup.internal.skills.askNow(q)");
            testCase.verifyFalse(yes);
            testCase.verifyEmpty(out);
        end

        function listsInSentences(testCase)
            txt = @agentSetup.internal.util.listText;
            testCase.verifyEqual([txt("a"), txt(["a", "b"]), txt(["a", "b", "c"]), txt(["a", "b"], "or")], ...
                ["a", "a and b", "a, b, and c", "a or b"]);
        end
    end
end
