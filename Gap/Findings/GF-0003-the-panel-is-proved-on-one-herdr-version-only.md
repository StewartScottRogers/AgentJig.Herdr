---
title: The panel is proved on one herdr version, with no daily run
status: closed
area: tests
severity: Low
tasks: BL-011
---

Point 4 of the compatibility standard asks for the current herdr release and the two before it; point 6 for tests on all
of them, and daily on the newest.

- **Happened:** `.github/workflows/check.yml` runs on push and pull request, against a pretend herdr. The real trial was
  herdr 0.9.5 only.
- **Who misses it:** anyone on an older or newer herdr. The shared test kit belongs in AgentJig.Claude; use it from there.

**Checked again on 2027-01-01, after the fix:** closed. herdr 0.9.3, 0.9.4 and 0.9.5 pass on GitHub, and the daily run on the newest passed.
