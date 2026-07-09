#!/usr/bin/env python3
"""persian-index.py — makeindex replacement with Persian collation.

Reads a .idx file written by \\makeindex/\\index, sorts entries by the
Persian alphabet (آ ا ب پ ت ث ج چ ح خ د ذ ر ز ژ س ش ص ض ط ظ ع غ ف ق ک گ
ل م ن و ه ی), groups them under letter headings, and writes a .ind file
for \\printindex.

Supported \\index syntax:
    \\index{term}                plain entry
    \\index{sortkey@display}     custom sort key (display may contain macros)
    \\index{main!sub}            one level of subentries
Page numbers are kept in document order (as makeidx emits them) and
deduplicated — this also handles abjad front-matter folios gracefully.

Usage: persian-index.py input.idx [-o output.ind]
"""
import re
import sys
import unicodedata

ALPHABET = 'آابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی'
RANK = {ch: i for i, ch in enumerate(ALPHABET)}
FOLD = {
    'أ': 'ا', 'إ': 'ا', 'ٱ': 'ا', 'ء': 'ا',
    'ي': 'ی', 'ى': 'ی', 'ئ': 'ی',
    'ك': 'ک', 'ة': 'ه', 'ؤ': 'و',
}
STRIP = re.compile(r'[\u200c\u200f\u200e\u0640\u064B-\u065F\u0670«»"\'.,،؛:()\[\]]')


def fold(s: str) -> str:
    s = unicodedata.normalize('NFC', s)
    s = STRIP.sub('', s)
    return ''.join(FOLD.get(ch, ch) for ch in s)


def sort_key(s: str):
    key = []
    for ch in fold(s):
        if ch == ' ':
            key.append((1, 0))            # space sorts early between words
        elif ch in RANK:
            key.append((2, RANK[ch]))
        elif ch.isdigit():
            key.append((3, ord(ch)))
        else:
            key.append((4, ord(ch.lower())))
    return key


def letter_of(s: str) -> str:
    for ch in fold(s):
        if ch in RANK:
            return ch
    return '٭'


def split_balanced(arg: str, sep: str):
    """Split on `sep` at brace depth zero."""
    parts, depth, cur = [], 0, []
    for ch in arg:
        if ch == '{':
            depth += 1
        elif ch == '}':
            depth -= 1
        if ch == sep and depth == 0:
            parts.append(''.join(cur))
            cur = []
        else:
            cur.append(ch)
    parts.append(''.join(cur))
    return parts


def parse_entry_arg(arg: str):
    """-> (sortkey, display).  Handles sort@display at depth 0."""
    parts = split_balanced(arg, '@')
    if len(parts) >= 2:
        return parts[0].strip(), '@'.join(parts[1:]).strip()
    return arg.strip(), arg.strip()


def parse_idx(text: str):
    """Yield (main_arg, sub_arg_or_None, page)."""
    i = 0
    out = []
    while True:
        i = text.find(r'\indexentry', i)
        if i < 0:
            break
        j = text.find('{', i)
        # first balanced group: the entry
        depth, k = 0, j
        while k < len(text):
            if text[k] == '{':
                depth += 1
            elif text[k] == '}':
                depth -= 1
                if depth == 0:
                    break
            k += 1
        entry = text[j + 1:k]
        # second balanced group: the page
        j2 = text.find('{', k)
        depth, k2 = 0, j2
        while k2 < len(text):
            if text[k2] == '{':
                depth += 1
            elif text[k2] == '}':
                depth -= 1
                if depth == 0:
                    break
            k2 += 1
        page = text[j2 + 1:k2].strip()
        # drop |encap suffixes (|textbf etc.)
        entry = split_balanced(entry, '|')[0]
        levels = split_balanced(entry, '!')
        main = levels[0]
        sub = levels[1] if len(levels) > 1 else None
        out.append((main, sub, page))
        i = k2
    return out


def main():
    argv = sys.argv[1:]
    if not argv:
        sys.exit('usage: persian-index.py input.idx [-o output.ind]')
    src = argv[0]
    dst = None
    if '-o' in argv:
        dst = argv[argv.index('-o') + 1]
    if dst is None:
        dst = re.sub(r'\.idx$', '', src) + '.ind'

    try:
        text = open(src, encoding='utf-8').read()
    except FileNotFoundError:
        open(dst, 'w').close()
        return

    # entries[(sort,disp)] -> {'pages': [...], 'subs': {(sort,disp): [pages]}}
    entries = {}
    for main_arg, sub_arg, page in parse_idx(text):
        mk = parse_entry_arg(main_arg)
        e = entries.setdefault(mk, {'pages': [], 'subs': {}})
        if sub_arg is None:
            if not e['pages'] or e['pages'][-1] != page:
                e['pages'].append(page)
        else:
            sk = parse_entry_arg(sub_arg)
            pages = e['subs'].setdefault(sk, [])
            if not pages or pages[-1] != page:
                pages.append(page)

    ordered = sorted(entries.items(), key=lambda kv: sort_key(kv[0][0]))

    lines = ['\\begin{theindex}']
    current = None
    for (sort, disp), e in ordered:
        letter = letter_of(sort)
        if letter != current:
            if current is not None:
                lines.append('\\indexspace')
            lines.append(f'\\item\\ketabindexletter{{{letter}}}')
            current = letter
        pages = '، '.join(e['pages'])
        lines.append(f'\\item {disp}' + (f'، {pages}' if pages else ''))
        for (ssort, sdisp), spages in sorted(e['subs'].items(),
                                             key=lambda kv: sort_key(kv[0][0])):
            lines.append(f'\\subitem {sdisp}، ' + '، '.join(spages))
    lines.append('\\end{theindex}')

    open(dst, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
    print(f'persian-index: {len(ordered)} entries -> {dst}')


if __name__ == '__main__':
    main()
