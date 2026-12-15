Source documents of the starter knowledge base (P4, T3-05).

Put one markdown file per document here (*.md). Git ignores them, and the built
assets/kb/kb.sqlite, because the repository is public and the licences are not
confirmed. Each file starts with its front matter:

---
id: kb-001
title: ...
publisher: ...
year: ...
language: id
url: ...
licence: ...
licence_cleared: yes   (only once the licence is confirmed; others are not built in)
note: ...
---

Then build, from the repo root:

  dart run tool/kb_builder.dart

With SOBATBEBEK_DEV_GEMINI_KEY set, the chunks are embedded; without it the
search is by keyword only. A build without the key refuses to replace a
kb.sqlite that has embeddings unless given --keywords-only.
