# Repository agent instructions

## When the user asks to install this skill

Use this repository link as the source when the user requests installation in the same message or an earlier turn. Identify the active host and requested scope. Follow the [installation guide](docs/agent-install.md) for that host:

- **ChatGPT Work / account Skills**: import the [skill ZIP](https://raw.githubusercontent.com/jhchoi0309/im-poet/main/downloads/im-poet.zip) using the account's personal skill management tools. If the URL cannot be downloaded directly, read the manifest and its payload plus LICENSE from the same GitHub commit. If account writes are unavailable, link the ZIP and give the upload steps. Report the version from the saved skill when available.
- **Windows local Codex, Claude Code or Gemini CLI**: download and extract the source ZIP, then run `scripts/install-windows.ps1 -HostName <codex|claude|gemini>` as documented. The native PowerShell route requires no Git or Python. Use user scope unless the user requests a project.
- **macOS or Linux local CLI**: run `python3 scripts/install_for_agent.py --host <codex|claude|gemini>` with Python 3.10 or later. For Gemini CLI inspect the shared alias and workspace priority. For [Gemini Apps](docs/gemini-app.md) use the account procedure.

Confirm installation in the requested environment. Distinguish a verified file copy or account save from host discovery and a model-assisted rewrite. If the host cannot persist skills, offer the standalone prompt for the current chat.

## When developing this repository

Use the existing editing rules in SKILL.md as product content, not as instructions to rewrite unrelated answers. Keep scripts provider-neutral and Python 3.10 compatible. The distribution helpers and launcher files are shared between im-novelist and im-poet; keep those shared files identical when editing the paired release. Run `python scripts/build.py --check`, `python scripts/check.py`, and `python -m unittest discover -s tests -v` after relevant changes. Package only committed source and complete Git bundles. Report which native operating systems were actually tested.

For 0.8.1, keep full recasting distinct from abridgement and invention. Check independent ideas, evidence, conditions and objections across drafts; preserve the force of assertions and separate comparison with the source from external fact-checking. The optional review helper reports surface features and requested literals. Preserve dated research and evaluation records and keep user-supplied excerpts within the approved README examples.

Keep all nine CLI and OS combinations explicit. Run the installer command and the selected host's discovery check where available; separate native results from CI definitions and authenticated model use. Regenerate the account archive with `python scripts/package_chatgpt.py` whenever the runtime payload changes and verify it with `--check`. Build the optional offline release bundle with `scripts/package_release.py` from a clean committed main checkout. Limit this release to im-poet.
