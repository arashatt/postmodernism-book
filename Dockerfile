# syntax=docker/dockerfile:1
#
# Reproducible build environment for the ketab.cls Persian book.
# Produces main.pdf with the exact fonts and TeX packages the class needs,
# so "it doesn't compile on my machine" never happens again.
#
#   docker build -t ketab-book .
#   docker run --rm -v "$PWD:/book" ketab-book            # -> main.pdf
#   docker run --rm -v "$PWD:/book" ketab-book lint       # run the linter
#   docker run --rm -v "$PWD:/book" ketab-book clean
#
FROM debian:bookworm-slim

# --- system TeX Live (XeLaTeX + Persian/Arabic + the packages we use) ---
# texlive-xetex        : xelatex, xdvipdfmx
# texlive-lang-arabic  : xepersian, bidi, bidipoem
# texlive-latex-extra  : qrcode, and misc extras
# latexmk              : orchestrates passes + the custom index step
# fontconfig, curl     : font install + fetch
# python3, fonttools   : Persian index/lint tools + static-instancing EB Garamond
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      texlive-xetex \
      texlive-lang-arabic \
      texlive-latex-recommended \
      texlive-latex-extra \
      texlive-fonts-recommended \
      latexmk \
      fontconfig \
      curl ca-certificates \
      python3 python3-fonttools \
    && rm -rf /var/lib/apt/lists/*

# --- fonts: Amiri, Gulzar, and a STATIC EB Garamond ---------------------
# EB Garamond on Google Fonts is a variable TTF; xdvipdfmx cannot embed
# variable fonts, so we instantiate static weights at build time.
ENV FONTDIR=/usr/share/fonts/persian
COPY tools/instance-garamond.py /tmp/instance-garamond.py
RUN set -eux; \
    mkdir -p "$FONTDIR"; cd "$FONTDIR"; \
    base="https://raw.githubusercontent.com/google/fonts/main/ofl"; \
    for f in \
      "amiri/Amiri-Regular.ttf" \
      "amiri/Amiri-Bold.ttf" \
      "amiri/Amiri-Italic.ttf" \
      "amiri/Amiri-BoldItalic.ttf" \
      "gulzar/Gulzar-Regular.ttf" ; do \
        curl -fsSL -o "$(basename "$f")" "$base/$f"; \
    done; \
    curl -fsSL -o EBGaramond-var.ttf        "$base/ebgaramond/EBGaramond%5Bwght%5D.ttf"; \
    curl -fsSL -o EBGaramond-Italic-var.ttf "$base/ebgaramond/EBGaramond-Italic%5Bwght%5D.ttf"; \
    python3 /tmp/instance-garamond.py; \
    rm -f EBGaramond-var.ttf EBGaramond-Italic-var.ttf /tmp/instance-garamond.py; \
    fc-cache -f "$FONTDIR"; \
    fc-list | grep -Ei 'amiri|gulzar|garamond' | sort

WORKDIR /book
COPY docker-build.sh /usr/local/bin/build
RUN chmod +x /usr/local/bin/build

# Default: build the PDF. Override with `lint` / `clean` (see the script).
ENTRYPOINT ["/usr/local/bin/build"]
CMD ["pdf"]
