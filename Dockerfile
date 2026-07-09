# Reproducible build environment for the ketab.cls Persian book.
# Design rules, learned the hard way:
#   - NO heredocs (BuildKit rejects them: "unterminated heredoc").
#   - NO network beyond apt: fonts are vendored in ./fonts and COPY'd,
#     so there is no download/instancing step that can fail.
#   - texlive-pictures is REQUIRED: it provides qrcode.sty, which the
#     class loads for the audio QR blocks. It is NOT pulled in by
#     texlive-latex-extra under --no-install-recommends — its absence
#     is why earlier images failed.
#
#   docker build -t ketab-book .
#   docker run --rm -v "$PWD:/book" ketab-book            # -> main.pdf
#   docker run --rm -v "$PWD:/book" ketab-book doctor     # diagnostics
#
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

# texlive-xetex             xelatex + xdvipdfmx
# texlive-lang-arabic       xepersian, bidi, bidipoem
# texlive-latex-recommended base LaTeX
# texlive-latex-extra       misc packages the class touches
# texlive-pictures          qrcode.sty  <-- do not remove
# texlive-fonts-recommended TeX side fonts (lmodern etc.)
# latexmk                   build driver (runs the Persian index via .latexmkrc)
# fontconfig                lets XeTeX find the COPY'd fonts
# python3                   tools/persian-index.py + tools/persian-lint.py
RUN apt-get update && apt-get install -y --no-install-recommends \
      texlive-xetex \
      texlive-lang-arabic \
      texlive-latex-recommended \
      texlive-latex-extra \
      texlive-pictures \
      texlive-fonts-recommended \
      latexmk \
      fontconfig \
      python3 \
    && rm -rf /var/lib/apt/lists/*

# Vendored fonts: Amiri, Gulzar, static EB Garamond (+ OFL licenses).
COPY fonts/ /usr/share/fonts/ketab/
RUN fc-cache -f && fc-list | grep -Eic 'amiri|gulzar|garamond'

COPY docker-build.sh /usr/local/bin/build
RUN chmod +x /usr/local/bin/build

WORKDIR /book
ENTRYPOINT ["/usr/local/bin/build"]
CMD ["pdf"]
