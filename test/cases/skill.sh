. test/common.sh
_TESTING_NAVE_NO_MAIN=1 . nave.sh

unset CLAUDECODE CLAUDE_CODE CURSOR_AGENT GEMINI_CLI COPILOT_AGENT \
  COPILOT_CLI ANTIGRAVITY_AGENT CODEX_THREAD_ID CODEX_SANDBOX AI_AGENT

echo "skill_md matches skills/nave/SKILL.md"
diff <(skill_md) skills/nave/SKILL.md && echo ok

proj=$testdir/proj
mkdir -p $proj/.git $proj/sub/dir

echo "no agent, no skill folders"
(cd $proj/sub/dir && nave_skill)

echo "existing skill folders, and claude is running"
mkdir -p $proj/.cursor/skills $proj/.foo/skills $proj/.notskills
(cd $proj/sub && CLAUDECODE=1 nave_skill)

echo "every agent env at once"
(cd $proj && CLAUDE_CODE=1 CURSOR_AGENT=1 GEMINI_CLI=1 COPILOT_CLI=1 \
  CODEX_SANDBOX=1 AI_AGENT=1 nave_skill)

echo "named agents"
for a in claude cursor gemini copilot codex antigravity agents; do
  (cd $proj/sub && nave_skill $a)
done

echo "folder"
(cd $proj && nave_skill some/folder)
ls $proj/some/folder/nave

echo "no .git above cwd"
nogit=$(mktemp -d)
(cd $nogit && nave_skill) | sed -e "s#$nogit#\$NOGIT#g"
rm -rf $nogit

echo "files"
(cd $testdir && find proj -name SKILL.md | sort)
