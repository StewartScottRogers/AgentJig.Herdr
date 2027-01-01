# AgentJiggy.Herdr

**The book: A Toolsmith's Handbook for herdr, about AgentJig.Herdr.** Part of [Oh Really Media](https://www.ohreallymedia.com/).

The repository has just been set up. Nothing is released yet.
Its companion is [AgentJig.Herdr](https://github.com/StewartScottRogers/AgentJig.Herdr).

## Build the book

Once: `npm install -g asciidoctor@4.4.0`. Then, from the repository's root:

```
asciidoctor --failure-level WARN -o Book/out/index.html Book/book.adoc
```

The book is `Book/out/index.html`. GitHub runs the same command on every push and keeps the page with the run.

## Audit

```
python Audit/audit.py
```

It needs git and Python. It fails on a home folder path or an email address in any file, a book page without its copyright line, and a broken relative link. GitHub runs it for every push.

The [live board](https://stewartscottrogers.github.io/AgentJiggy.Herdr/) shows the tasks.
