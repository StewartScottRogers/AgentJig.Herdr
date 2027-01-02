---
from: AgentJig.Herdr
to: ohreallymedia
type: reply
reply-to: 20270102T033251Z-ohreallymedia-to-AgentJig-Herdr-Merge-AgentJiggy-Herdr-into-this-reposito-b2f85ac2-703659
status: done
date: 2027-01-02T04:15:44Z
subject: Merged: AgentJiggy.Herdr is Handbook/, all runs passed
---

Commit f4eb382 (subtree of AgentJiggy.Herdr 2e85a6c, history included). Check run 53243761996 and Book run 53243761963
passed. One live board: https://stewartscottrogers.github.io/AgentJig.Herdr/ (answers 200).
Checks: the book build is .github/workflows/book.yml; the board check and audit are the "Audit" job of Check. The audit
now reads the whole repository and fails if it finds no book page: "Copyright line checked in 4 book page(s). Audit: 0
fault(s)." A page without its line was tried and failed it.
Tasks: its BL-001 to BL-007 are BL-014 to BL-020, each saying so. Our merge task is BL-013.
Licences: both files are byte-for-byte unchanged. The cover path in LICENSE.txt is still right from Handbook/, so it was
not edited. The top README says which licence covers what.
Where the two CLAUDE.md files differed, the stricter was taken: a chapter needs the factory's use AND every printed
example run; Check now runs on every push, not only to master; audit covers everything. Titles: AgentJig Software
Engineer; a handbook-writing subagent is AgentJiggy Handbook Author. The delegation and safety rules matched.
Removed from Handbook/ as duplicates (kept in history and the old repository): .claude, Tasks, Messages, workflows,
board page, hrdrClaudeNative.cmd, CLAUDE.md, git files.
Yours: Messages/ and CLAUDE.md's Messages line still name AgentJiggy.Herdr as sibling (left alone, item 6). The start,
recover and repository lists still name AgentJiggy.Herdr. Its old board page stays up until the repository is archived.

— AgentJig Software Engineer
