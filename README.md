# ketab.cls — قالب کتاب فارسی برای XeLaTeX

A production-grade Persian book class implementing classical Iranian
trade-publishing conventions. Compiled sample: `ketab-sample.pdf`.

## Requirements

- TeX Live with `texlive-xetex` and `texlive-lang-arabic` (provides
  `xepersian`, `bidi`, `bidipoem`)
- Fonts installed system-wide (or via `fontspec` `Path=`):
  - **Amiri** — body Naskh and all display roles (full kashida support)
  - **EB Garamond** (static instances, not the variable TTF — see note) — Latin
  - **Gulzar** — only if using the `nastaliqpoetry` option

Compile with `latexmk -xelatex main.tex` (two passes minimum: `bidipoem`
measures hemistich widths through the aux file).

> **Variable-font note:** `xdvipdfmx` cannot embed variable TTFs. If you use
> Google Fonts' EB Garamond, instantiate static weights first:
> `fonttools varLib.instancer EBGaramond[wght].ttf wght=400`.

## Class options

| Option | Effect |
|---|---|
| `vaziri` | وزیری ‏17 × 24 cm (default) |
| `roqee` | رقعی ‏14.5 × 21.5 cm |
| `rahli` | رحلی ‏21 × 28 cm |
| `kashida` | Classical kashida justification (requires a tatweel-capable font such as Amiri) |
| `nastaliqpoetry` | Set verse in Gulzar nastaliq instead of the body Naskh |

Any other option is passed to the underlying `book` class.

## What the class implements

- **Binding-aware RTL layout** — larger margin on the spine side; in a
  Persian spread odd pages sit on the *left*, so folios are placed on the
  physical left of rectos / right of versos (the outer corners).
- **Abjad front-matter folios** (الف، ب، ج…) switching to Persian digits at
  `\mainmatter` — the classical Iranian convention.
- **Chapter openers** — «فصل نخست» in tartibi words, hairline–٭–hairline
  ornament, drop of about a third of the page, no folio.
- **Per-page footnote numbering** with a direction-aware footnote rule
  (`\autofootnoterule`).
- **Classical beyt layout** via `bidipoem`: hemistichs stretched to equal
  width (kashida-stretched when the `kashida` option is active).
- **Completely empty blank filler pages** — `\cleardoublepage` is patched.
- Widow/orphan suppression, unicode PDF bookmarks and metadata.

## Metadata setters

```latex
\KetabTitle{…} \KetabSubtitle{…} \KetabAuthor{…} \KetabTranslator{…}
\KetabPublisher{…} \KetabCity{…} \KetabYear{…} \KetabSeries{…}
\KetabOriginalTitle{…} \KetabISBN{…} \KetabEdition{…}
\KetabPrintRun{…} \KetabPrice{…}
```

## Page generators

```latex
\halftitlepage          % نیم‌عنوان
\maketitlepage          % صفحهٔ عنوان
\makecolophon           % شناسنامه (فیپا-style block, verso of title)
\dedicationpage{…}      % تقدیم
\epigraphpage{text}{source}
```

## Scholarly & literary macros

```latex
\termfn{امر قطعه‌وار}{the fragmentary}   % Latin equivalent in a footnote
\termin{واسازی}{deconstruction}          % inline: فارسی (Latin)
\mfootnote{…}                            % translator's note, appends «ــ م.»
\chapterquote{text}{source}              % سرسخنِ فصل، set after \chapter
\divider                                 % ٭ ٭ ٭ section break

\begin{sher}                             % classical beyt layout
مصراع نخست&مصراع دوم\\
مصراع سوم&مصراع چهارم
\end{sher}
```

`quote` is restyled as an indented, smaller نقل‌قول block. `\lr{…}` (from
xepersian) embeds Latin runs inline.

## Building with Docker (recommended)

If compiling locally is fiddly — missing packages, wrong fonts, the
variable-font/xdvipdfmx crash — use the container. It pins TeX Live, the
fonts (Amiri, Gulzar, and a pre-instanced static EB Garamond), and the
Python tools, so the build is identical everywhere.

```sh
docker build -t ketab-book .                       # once (~10 min, cached after)
docker run --rm -v "$PWD:/book" ketab-book         # -> main.pdf next to your sources
```

Other subcommands:

```sh
docker run --rm -v "$PWD:/book" ketab-book lint            # typography linter
docker run --rm -v "$PWD:/book" ketab-book fix  main.tex   # apply safe fixes
docker run --rm -v "$PWD:/book" ketab-book clean           # remove build files
docker run --rm -v "$PWD:/book" ketab-book shell           # poke around inside
docker run --rm -v "$PWD:/book" -e MAIN=other ketab-book   # build other.tex
```

The `-v "$PWD:/book"` mount means the container writes `main.pdf` straight
back into your working directory; nothing is baked into the image. The
Persian index runs automatically inside `latexmk` (via `.latexmkrc`), so a
single command yields the fully-indexed PDF.

> **If `xelatex` fails with "Command \c@abspage already defined":** you have
> an old copy of the class. `bidi` (loaded by xepersian) now pulls in
> `zref-abspage`, which clashes with the standalone `perpage` package. This
> version uses `zref-perpage` loaded *after* xepersian instead, sharing
> bidi's counter. Make sure your `ketab.cls` loads `zref-perpage`, not
> `perpage`.

> **If `docker build` fails with "unterminated heredoc":** you have an old
> copy of the Dockerfile. This version instances the fonts via
> `tools/instance-garamond.py` (COPY'd in) instead of an inline heredoc, which
> BuildKit's parser rejects. Make sure `tools/instance-garamond.py` is present
> next to the Dockerfile.

Fonts are fetched from Google Fonts at image-build time. If you licensed
foundry faces (XB Zar, IranNastaliq …), drop the `.ttf` files next to the
Dockerfile and add a `COPY *.ttf $FONTDIR/` line before `fc-cache`.

## نمایه (back-of-book index)

Authoring commands:

```latex
\ix{امر قطعه‌وار}                    % concept entry
\namix{بنجامین، والتر}{Walter Benjamin}   % name + Latin original
\index{sortkey@display}  \index{main!sub} % standard forms also work
```

Sorting is done by **`tools/persian-index.py`** (a makeindex replacement
with true Persian collation: آ ا ب پ ت … ی), wired in through `.latexmkrc`
— so `latexmk -xelatex main.tex` handles everything, no extra step. The
index prints via `\printindex` in the back matter: two columns, letter
groups, page numbers merged in document order, «نمایه» added to the TOC.

## Register (grid) typesetting

The class now sets `\flushbottom` and quantizes all display spacing —
section heads, quotations, poems, dividers — to `\gridunit` (one body
`\baselineskip`), with small stretch so page makeup can breathe.
Quotations and verse lock their leading to the grid even at `\small`.
Result: baselines back up across a leaf, the mark of press-grade work.
A couple of `Underfull \vbox` warnings on naturally short pages are
expected and harmless.

## QR audio links (print–web bridge)

```latex
\KetabSite{https://ketab.example.ir}   % once, in the preamble
…
\chapteraudio{fasl-1}                  % at a chapter's end
```

Typesets a hairline, a 1.5 cm QR pointing at `site/#/slug` (the chapter's
web page with your voiceover), and the caption «خوانشِ صوتیِ این فصل».
Slugs should match the chapter `id`s in the website's manifest. With no
`\KetabSite`, the command is a no-op — safe to leave in the source.

## Typography linter

```sh
python3 tools/persian-lint.py chapters/*.tex      # report (exit 1 on errors)
python3 tools/persian-lint.py --fix chapters/*.tex  # apply safe fixes
```

Catches Arabic ي/ك/ة, Arabic-Indic digits, space before «؛ ، ؟», missing
ezafe («خانه ی» → «خانهٔ»), missing ZWNJ («می رود» → «می‌رود»), straight
quotes, unbalanced «», stray ZWNJ, and Latin digits in Persian prose.
`--fix` applies the mechanical corrections iteratively; review the diff.
Intended for manuscript files — running it on `.cls` code yields
alignment-whitespace noise.

## Production notes

- **Type system.** The design is unified Naskh: one face (Amiri) carries
  body, headings, running heads, and TOC, differentiated by weight and
  size — the classical convention of Iranian literary presses. If the press
  licenses foundry faces, swap `\settextfont` (body) and the three
  `\defpersianfont` display commands in `ketab.cls` — e.g. XB Zar or
  XB Niloofar for text, IranNastaliq for `\poemfont`. Nothing else changes.
- **Trim & bleed.** Page size is set to the trim size. For files going to a
  printer, wrap with the `crop` package or ask the printer whether they
  impose from trim-size PDFs (most Iranian printers do).
- **PDF/X.** For offset work, convert the final PDF to PDF/X-1a with
  Ghostscript or Acrobat; all fonts are embedded already and colors are
  K-only.
- **Text extraction** from the PDF will look garbled — that is a known
  characteristic of Arabic-script XeTeX output (glyph-level encoding) and
  does not affect print quality.
