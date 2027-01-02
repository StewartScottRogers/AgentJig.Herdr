# A Toolsmith's Handbook for herdr

**The book: AgentJiggy, about the tools in this repository.** Part of [Oh Really Media](https://www.ohreallymedia.com/).
Nothing is released yet.

## Build the book

Once: `npm install -g asciidoctor@4.4.0`. Then, from the repository's root:

```
asciidoctor --failure-level WARN -o Handbook/Book/out/index.html Handbook/Book/book.adoc
```

The book is `Handbook/Book/out/index.html`. GitHub runs the same command on every push and keeps the page with the run.
`Book/examples` holds the code the chapters print, as it was when each was written.

## Audit

```
python Handbook/Audit/audit.py
```

It needs git and Python. It looks at the whole repository and fails on a home folder path or an email address in any
file, a book page without its copyright line, and a broken relative link. GitHub runs it for every push.

## Licences

The book: [LICENSE.txt](LICENSE.txt). The code written for the reader: [LICENSE-CODE.txt](LICENSE-CODE.txt).
