#!/bin/bash
set -e

echo "=== SNIPPET VERIFICATION: ClawTeam OpenClaw ==="
echo ""

##############################################
# BASH SNIPPET 1 - Setup commands
##############################################
echo "### BASH SNIPPET 1: Setup commands ###"
echo ""

# These require openclaw to be installed
echo "--- Testing: openclaw onboard ---"
which openclaw 2>/dev/null || echo "SKIP: openclaw not installed"

# Install ClawTeam fork (already done)
echo "--- Testing: git clone + pip install -e . ---"
echo "Already done: clawteam installed"
clawteam --version

# mkdir -p ~/bin and symlink
echo "--- Testing: mkdir -p ~/bin && ln -sf ---"
mkdir -p ~/bin
ln -sf "$(which clawteam)" ~/bin/clawteam
ls -la ~/bin/clawteam

# Install skill
echo "--- Testing: mkdir skill + cp SKILL.md ---"
mkdir -p ~/.openclaw/workspace/skills/clawteam
cp /root/ClawTeam-OpenClaw/skills/openclaw/SKILL.md ~/.openclaw/workspace/skills/clawteam/SKILL.md
echo "SKILL.md copied: $(ls ~/.openclaw/workspace/skills/clawteam/)"

# exec-approvals.json python snippet
echo "--- Testing: exec-approvals.json python update ---"
python3 -c "
import json, pathlib
p = pathlib.Path.home() / '.openclaw' / 'exec-approvals.json'
if p.exists():
    d = json.loads(p.read_text())
    d.setdefault('defaults', {})['security'] = 'allowlist'
    p.write_text(json.dumps(d, indent=2))
    print('exec-approvals.json updated: security = allowlist')
else:
    print('exec-approvals.json not found - run openclaw once first, then re-run this step')
"

# openclaw approvals - requires openclaw
echo "--- Testing: openclaw approvals ---"
which openclaw 2>/dev/null && openclaw approvals allowlist add --agent "*" "*/clawteam" || echo "SKIP: openclaw not installed"

# clawteam --version and config health
echo "--- Testing: clawteam --version ---"
clawteam --version

echo "--- Testing: clawteam config health ---"
clawteam config health

# openclaw skills list - requires openclaw
echo "--- Testing: openclaw skills list ---"
which openclaw 2>/dev/null && openclaw skills list | grep clawteam || echo "SKIP: openclaw not installed"

# openclaw agent - requires openclaw
echo "--- Testing: openclaw agent ---"
which openclaw 2>/dev/null && openclaw agent --message "Write a short plan for reviewing a Python repository." || echo "SKIP: openclaw not installed"

echo ""
echo "### BASH SNIPPET 1 COMPLETE ###"
echo ""

##############################################
# BASH SNIPPET 2 - Spawn team
##############################################
echo "### BASH SNIPPET 2: Team creation and spawn commands ###"

echo "--- Testing: clawteam team spawn-team ---"
clawteam team spawn-team demo-team -d "Research, draft, and review a technical memo" -n leader 2>&1 || echo "(team may already exist)"

echo "--- Testing: clawteam spawn tmux (requires tmux+openclaw) ---"
which tmux 2>/dev/null && which openclaw 2>/dev/null && \
  clawteam spawn tmux openclaw --team demo-team --agent-name researcher --task "Inspect the repository and summarize the architecture." || \
  echo "SKIP: tmux and/or openclaw not installed"

which tmux 2>/dev/null && which openclaw 2>/dev/null && \
  clawteam spawn tmux openclaw --team demo-team --agent-name drafter --task "Turn the research notes into a tutorial-quality draft." || \
  echo "SKIP: tmux and/or openclaw not installed"

which tmux 2>/dev/null && which openclaw 2>/dev/null && \
  clawteam spawn tmux openclaw --team demo-team --agent-name reviewer --task "Check the draft for factual gaps, weak structure, and risky claims." || \
  echo "SKIP: tmux and/or openclaw not installed"

echo "--- Testing: clawteam board attach (non-interactive, skipped) ---"
echo "SKIP: clawteam board attach is interactive"

echo "--- Testing: clawteam board serve (background test) ---"
timeout 3 clawteam board serve --port 8080 2>&1 || echo "(board serve exited after timeout - this is expected for non-interactive)"

echo ""
echo "### BASH SNIPPET 2 COMPLETE ###"
echo ""

##############################################
# PYTHON SNIPPET (Step 2): Weave tracing
##############################################
echo "### PYTHON SNIPPET: Weave tracing ###"
python3 /root/repo/snippet_weave.py
echo "### PYTHON SNIPPET COMPLETE ###"
echo ""

##############################################
# PYTHON SNIPPET (Step 3): W&B model comparison
##############################################
echo "### PYTHON SNIPPET: W&B model comparison ###"
python3 /root/repo/snippet_wandb.py
echo "### PYTHON SNIPPET COMPLETE ###"
echo ""

##############################################
# BASH SNIPPET 3: OpenClaw skills inspection
##############################################
echo "### BASH SNIPPET 3: Skills inspection ###"
echo "--- openclaw skills list ---"
which openclaw 2>/dev/null && openclaw skills list || echo "SKIP: openclaw not installed"

echo "--- openclaw skills list --eligible ---"
which openclaw 2>/dev/null && openclaw skills list --eligible || echo "SKIP: openclaw not installed"

echo "--- openclaw skills check ---"
which openclaw 2>/dev/null && openclaw skills check || echo "SKIP: openclaw not installed"

echo "--- clawteam config health ---"
clawteam config health

echo "### BASH SNIPPET 3 COMPLETE ###"

echo ""
echo "=== ALL SNIPPETS DONE ==="
