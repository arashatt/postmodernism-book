#!/usr/bin/env python3
"""persian-lint.py — a typography linter for Persian manuscripts.

Catches the classic manuscript sins before they reach the typesetter:

  E arabic-yeh        Arabic ي (U+064A) instead of Persian ی        [fixable]
  E arabic-kaf        Arabic ك (U+0643) instead of Persian ک        [fixable]
  E arabic-teh        Arabic ة (U+0629) instead of ه                [fixable]
  E arabic-digits     Arabic-Indic ٤٥٦ instead of Persian ۴۵۶       [fixable]
  E space-before-punct  space before ؛ ، ؟ ! . :                    [fixable]
  W missing-space     no space after ؛ ، ؟ (unless line end)        [fixable]
  W heh-yeh-ezafe     «خانه ی» — likely «خانهٔ»                     [fixable]
  W mi-space          «می رود» — likely «می‌رود» (ZWNJ)             [fixable]
  W straight-quotes   "…" in Persian text — use «…»
  W latin-digits      ASCII digits amid Persian text (fine inside \\lr)
  W double-space      two or more consecutive spaces                [fixable]
  W stray-zwnj        ZWNJ adjacent to a space                      [fixable]
  E guillemet-balance unbalanced « » on a line

Usage:
  persian-lint.py FILE [FILE...]        report problems (exit 1 on errors)
  persian-lint.py --fix FILE [FILE...]  apply the fixable corrections in place

TeX comments (%…) are ignored. Heuristics are conservative; review --fix
diffs before committing.
"""
import re
import sys

PERSIAN = r'\u0600-\u06FF'
VERB_START = 'بپتثجچحخدذرزژسشصضطظعغفقکگلمنوهیآا'

RULES = [
    # (id, severity, regex, message, replacement-or-None)
    ('arabic-yeh', 'E', re.compile('\u064a'), 'Arabic ي — use Persian ی', 'ی'),
    ('arabic-kaf', 'E', re.compile('\u0643'), 'Arabic ك — use Persian ک', 'ک'),
    ('arabic-teh', 'E', re.compile('\u0629'), 'Arabic ة — use ه', 'ه'),
    ('arabic-digits', 'E', re.compile('[\u0660-\u0669]'),
     'Arabic-Indic digit — use Persian ۰-۹',
     lambda m: chr(ord(m.group(0)) - 0x0660 + 0x06F0)),
    ('space-before-punct', 'E', re.compile(f'(?<=[{PERSIAN}]) +(?=[،؛؟!:.])'),
     'space before punctuation', ''),
    ('missing-space', 'W', re.compile(f'([،؛؟])(?=[{PERSIAN}])'),
     'missing space after punctuation', lambda m: m.group(1) + ' '),
    ('heh-yeh-ezafe', 'W', re.compile(f'(?<=[{PERSIAN}])ه ی(?= )'),
     '«…ه ی» — probably the ezafe «…هٔ»', 'هٔ'),
    ('mi-space', 'W', re.compile(f'\\b(ن?می) (?=[{VERB_START}][{PERSIAN}]{{2,}})'),
     '«می …» — probably needs ZWNJ: «می‌…»', lambda m: m.group(1) + '\u200c'),
    ('straight-quotes', 'W', re.compile(f'"[{PERSIAN}][^"\\n]*"'),
     'straight quotes around Persian text — use «…»', None),
    ('latin-digits', 'W', re.compile(f'(?<=[{PERSIAN}]) ?[0-9]+ ?(?=[{PERSIAN}])'),
     'ASCII digits amid Persian text (ok inside \\lr{…})', None),
    ('double-space', 'W', re.compile('(?<=\\S)  +(?=\\S)'), 'multiple spaces', ' '),
    ('stray-zwnj', 'W', re.compile('(?: \u200c|\u200c )'), 'ZWNJ adjacent to a space',
     lambda m: m.group(0).replace('\u200c', '')),
]


def strip_comment(line: str) -> str:
    """Blank out an unescaped TeX comment (keep offsets stable)."""
    out, i = [], 0
    while i < len(line):
        if line[i] == '%' and (i == 0 or line[i - 1] != '\\'):
            out.append(' ' * (len(line) - i))
            break
        out.append(line[i])
        i += 1
    return ''.join(out)


def lint_file(path: str, fix: bool):
    try:
        text = open(path, encoding='utf-8').read()
    except (OSError, UnicodeDecodeError) as e:
        print(f'{path}: cannot read ({e})', file=sys.stderr)
        return 1, 0

    errors = warnings = 0
    fixed = text
    lines = text.split('\n')
    for ln, raw in enumerate(lines, 1):
        line = strip_comment(raw) if path.endswith(('.tex', '.cls', '.sty')) else raw
        for rid, sev, rx, msg, _repl in RULES:
            for m in rx.finditer(line):
                snippet = raw[max(0, m.start() - 12):m.end() + 12].strip()
                print(f'{path}:{ln}:{m.start() + 1}: [{sev}] {rid}: {msg}   ‹{snippet}›')
                if sev == 'E':
                    errors += 1
                else:
                    warnings += 1
        # guillemet balance per line
        if line.count('«') != line.count('»'):
            print(f'{path}:{ln}:1: [E] guillemet-balance: unbalanced « » on this line')
            errors += 1

    if fix:
        for _ in range(4):                       # fixes can enable fixes
            before = fixed
            for rid, sev, rx, msg, repl in RULES:
                if repl is None:
                    continue
                fixed = rx.sub(repl, fixed)
            if fixed == before:
                break
        if fixed != text:
            open(path, 'w', encoding='utf-8').write(fixed)
            print(f'{path}: fixes applied')
    return errors, warnings


def main():
    args = sys.argv[1:]
    fix = '--fix' in args
    files = [a for a in args if a != '--fix']
    if not files:
        sys.exit(__doc__)
    total_e = total_w = 0
    for f in files:
        e, w = lint_file(f, fix)
        total_e += e
        total_w += w
    print(f'persian-lint: {total_e} error(s), {total_w} warning(s)')
    sys.exit(1 if total_e and not fix else 0)


if __name__ == '__main__':
    main()
