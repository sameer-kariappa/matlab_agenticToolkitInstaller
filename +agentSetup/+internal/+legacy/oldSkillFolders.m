function folders = oldSkillFolders(home)
% The agents' user-level skills folders that older setups put MATLAB skills in.
% (Cursor's folder is handled by registerMatlabSkills, with ReplaceSkillCopies.)
folders = string(fullfile(home, [".agents", ".claude", ".codex", ".copilot"], "skills"));
end
