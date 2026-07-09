%% ketab.cls — A classical Persian book class for XeLaTeX
%% ------------------------------------------------------
%% Implements Iranian trade-publishing conventions:
%%   * وزیری (17×24 cm) trade format (options: vaziri | roqee | rahli)
%%   * Unified Naskh typography (Amiri) — weight/size hierarchy, no sans
%%   * Kashida justification (option: kashida)
%%   * Abjad folios in the front matter (الف، ب، ج …)
%%   * Chapter openers with tartibi numbering («فصل نخست»)
%%   * Classical beyt/hemistich poetry via bidipoem
%%   * Per-page footnote numbering, translator's-note conventions
%%
%% Compile with:  latexmk -xelatex main.tex
%% ------------------------------------------------------
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{ketab}[2026/07/03 v1.0 Classical Persian book class]

%% ---------- Class options ------------------------------------------------
\newif\ifketab@kashida  \ketab@kashidafalse
\newif\ifketab@nastaliqpoetry \ketab@nastaliqpoetryfalse

% Paper formats (Iranian trade sizes)
\def\ketab@paperw{17cm}\def\ketab@paperh{24cm}          % وزیری (default)
\DeclareOption{vaziri}{\def\ketab@paperw{17cm}\def\ketab@paperh{24cm}}
\DeclareOption{roqee}{\def\ketab@paperw{14.5cm}\def\ketab@paperh{21.5cm}}
\DeclareOption{rahli}{\def\ketab@paperw{21cm}\def\ketab@paperh{28cm}}
\DeclareOption{kashida}{\ketab@kashidatrue}
\DeclareOption{nastaliqpoetry}{\ketab@nastaliqpoetrytrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
\ProcessOptions\relax

\LoadClass[12pt,twoside,openright]{book}

%% ---------- Layout -------------------------------------------------------
\RequirePackage{etoolbox}
\RequirePackage[
  paperwidth=\ketab@paperw, paperheight=\ketab@paperh,
  twoside,
  inner=2.7cm, outer=2.1cm,        % binding side gets more air
  top=2.8cm, bottom=3.2cm,
  headsep=1.05cm, headheight=16pt,
  footskip=1.4cm,
  marginparwidth=1.4cm, marginparsep=2mm,
]{geometry}

\RequirePackage{graphicx}
\RequirePackage{xcolor}
\definecolor{inkblack}{cmyk}{0,0,0,1}          % rich text black (K only, print-safe)
\definecolor{rulegray}{gray}{0.25}

%% Leading: Naskh wants generous interlinear space
\linespread{1.22}

%% ---------- Register (grid) typesetting -----------------------------------
%% Facing pages share a baseline grid: \flushbottom + all display spacing
%% quantized to \gridunit (= one \baselineskip of body text), with small
%% flex so page makeup can still breathe. Chapter-final pages stay ragged
%% naturally via \clearpage's fill glue.
\flushbottom
\newlength\gridunit
\AtBeginDocument{\setlength\gridunit{\baselineskip}}

%% Widow/orphan control — non-negotiable in trade books
\clubpenalty=10000
\widowpenalty=10000
\displaywidowpenalty=10000
\brokenpenalty=10000

%% Blank filler pages (from \cleardoublepage) must be completely empty
\renewcommand\cleardoublepage{%
  \clearpage
  \if@twoside
    \ifodd\c@page\else
      \thispagestyle{empty}\hbox{}\newpage
      \if@twocolumn\hbox{}\newpage\fi
    \fi
  \fi}

%% ---------- Header/footer machinery --------------------------------------
\RequirePackage{fancyhdr}

%% ---------- Footnotes ----------------------------------------------------
%% Per-page footnote numbering via zref-perpage (loaded AFTER xepersian, so
%% it shares bidi's zref-abspage counter — the standalone `perpage` package
%% clashes with bidi over the `abspage` counter on current TeX Live).
\addtolength{\skip\footins}{5pt plus 2pt}
\setlength{\footnotesep}{9pt}

%% ---------- Poetry --------------------------------------------------------
\RequirePackage{bidipoem}

%% ---------- Back-of-book index (نمایه) -----------------------------------
%% .idx files are processed by tools/persian-index.py (Persian collation);
%% see .latexmkrc. \ix and \namix are the authoring commands.
\RequirePackage{makeidx}
\makeindex

%% ---------- QR audio links -------------------------------------------------
\RequirePackage{qrcode}

%% ---------- Hyperref (must precede xepersian) ----------------------------
\RequirePackage[hidelinks,bookmarksnumbered,unicode]{hyperref}

%% ---------- xepersian: always the last package ---------------------------
\ifketab@kashida
  \RequirePackage[Kashida=on]{xepersian}
\else
  \RequirePackage{xepersian}
\fi

%% ---------- Fonts ---------------------------------------------------------
%% Body: Amiri — a book Naskh with full kashida support.
%% Swap for XB Zar / XB Niloofar / IranNastaliq at production time if licensed.
\settextfont[Scale=1.06]{Amiri}
\setlatintextfont[Scale=1.08]{EB Garamond Static}
\setdigitfont[Scale=1.06]{Amiri}

%% Display roles use the body Naskh — the unified classical convention of
%% Iranian literary presses. If the press licenses a dedicated display face
%% (e.g. XB Zar, IranNastaliq for titles), swap it in here — one line each.
\defpersianfont\headingfont[Scale=1.06]{Amiri}
\defpersianfont\headingmedium[Scale=1.06]{Amiri}
\defpersianfont\headinglight[Scale=1.0]{Amiri}
\defpersianfont\naskhdisplay[Scale=1.06]{Amiri}
\ifketab@nastaliqpoetry
  \defpersianfont\poemfont[Scale=1.15]{Gulzar}
\else
  \defpersianfont\poemfont[Scale=1.0]{Amiri}
\fi

%% ---------- Per-page footnotes (after xepersian/bidi) ----------------------
\RequirePackage{zref-perpage}
\zmakeperpage{footnote}

%% ---------- Book metadata -------------------------------------------------
\def\ketab@title{}         \newcommand\KetabTitle[1]{\def\ketab@title{#1}}
\def\ketab@subtitle{}      \newcommand\KetabSubtitle[1]{\def\ketab@subtitle{#1}}
\def\ketab@author{}        \newcommand\KetabAuthor[1]{\def\ketab@author{#1}}
\def\ketab@translator{}    \newcommand\KetabTranslator[1]{\def\ketab@translator{#1}}
\def\ketab@publisher{}     \newcommand\KetabPublisher[1]{\def\ketab@publisher{#1}}
\def\ketab@city{}          \newcommand\KetabCity[1]{\def\ketab@city{#1}}
\def\ketab@year{}          \newcommand\KetabYear[1]{\def\ketab@year{#1}}
\def\ketab@series{}        \newcommand\KetabSeries[1]{\def\ketab@series{#1}}
\def\ketab@originaltitle{} \newcommand\KetabOriginalTitle[1]{\def\ketab@originaltitle{#1}}
\def\ketab@originalauthor{}\newcommand\KetabOriginalAuthor[1]{\def\ketab@originalauthor{#1}}
\def\ketab@isbn{}          \newcommand\KetabISBN[1]{\def\ketab@isbn{#1}}
\def\ketab@edition{}       \newcommand\KetabEdition[1]{\def\ketab@edition{#1}}
\def\ketab@printrun{}      \newcommand\KetabPrintRun[1]{\def\ketab@printrun{#1}}
\def\ketab@price{}         \newcommand\KetabPrice[1]{\def\ketab@price{#1}}

%% ---------- Ornaments ------------------------------------------------------
%% ٭ (U+066D) is present in every serious Arabic-script font.
\newcommand\ketab@fleuron{\leavevmode\raise.18ex\hbox{٭}}
%% Section break: blank vertical space, no ornament.
\newcommand\divider{%
  \par\nopagebreak
  \vspace{2.5\gridunit}%
  \noindent\ignorespaces}
\newcommand\ketab@hairline[1]{\rule[0.55ex]{#1}{0.4pt}}

%% ---------- Running heads --------------------------------------------------
%% Persian spread: recto (odd) sits on the LEFT of the spread; outer edge of an
%% odd page is therefore its physical left edge. bidi remaps fancyhdr's E/O
%% selectors for RTL, so we express intent (outer folio) and verify visually.
\newcommand\headtextfont{\headinglight\fontsize{9.5}{12}\selectfont}
\newcommand\foliofont{\headingfont\fontsize{10}{12}\selectfont}

\fancypagestyle{ketab}{%
  \fancyhf{}%
  \renewcommand\headrulewidth{0pt}%
  \renewcommand\footrulewidth{0pt}%
  \fancyhead[CE]{\headtextfont\ketab@title}%
  \fancyhead[CO]{\headtextfont\leftmark}%
  \fancyhead[RE,LO]{\foliofont\thepage}%
}
\fancypagestyle{plain}{%
  \fancyhf{}%
  \renewcommand\headrulewidth{0pt}%
  \fancyfoot[C]{\foliofont\thepage}%
}
\pagestyle{ketab}

%% Chapter mark: title only, no «CHAPTER 1.» prefix in the running head
\renewcommand{\chaptermark}[1]{\markboth{#1}{#1}}
\renewcommand{\sectionmark}[1]{}

%% ---------- Chapter openers ------------------------------------------------
\setcounter{secnumdepth}{1}
\setcounter{tocdepth}{1}

\def\ketab@chapterlabel{فصل \tartibi{chapter}}

\renewcommand\chapter{%
  \if@openright\cleardoublepage\else\clearpage\fi
  \thispagestyle{empty}%
  \global\@topnum\z@
  \@afterindentfalse
  \secdef\@chapter\@schapter}

\def\@makechapterhead#1{%
  {\parindent\z@ \centering
   \vspace*{7\baselineskip}%
   {\headingfont\fontsize{12.5}{16}\selectfont \ketab@chapterlabel\par}%
   \vspace{1.1\baselineskip}%
   {\naskhdisplay\ketab@hairline{1.55cm}\hskip .7em \ketab@fleuron\hskip .7em \ketab@hairline{1.55cm}\par}%
   \vspace{1.4\baselineskip}%
   {\naskhdisplay\bfseries\fontsize{21}{30}\selectfont #1\par}%
   \vspace{4\baselineskip}%
  }}

\def\@makeschapterhead#1{%
  {\parindent\z@ \centering
   \vspace*{7\baselineskip}%
   {\naskhdisplay\ketab@hairline{1.55cm}\hskip .7em \ketab@fleuron\hskip .7em \ketab@hairline{1.55cm}\par}%
   \vspace{1.4\baselineskip}%
   {\naskhdisplay\bfseries\fontsize{20}{28}\selectfont #1\par}%
   \vspace{4\baselineskip}%
  }}

%% Chapter epigraph (سرسخن): set immediately after \chapter
\newcommand\chapterquote[2]{%
  \begin{flushleft}
    \begin{minipage}{.68\textwidth}
      \small\setlength\parindent{0pt}%
      #1\par
      \vspace{2pt}%
      {\headinglight\footnotesize ــ #2\par}%
    \end{minipage}
  \end{flushleft}
  \vspace{1.6\baselineskip}}

%% ---------- Sections --------------------------------------------------------
\renewcommand\section{\@startsection{section}{1}{\z@}%
  {-1.75\gridunit \@plus -.35\gridunit \@minus -.15\gridunit}%
  {1\gridunit \@plus .1\gridunit}%
  {\headingfont\bfseries\fontsize{14.5}{22}\selectfont}}
\renewcommand\subsection{\@startsection{subsection}{2}{\z@}%
  {-1.4\gridunit \@plus -.3\gridunit \@minus -.1\gridunit}%
  {.5\gridunit \@plus .1\gridunit}%
  {\headingfont\bfseries\fontsize{12.5}{19}\selectfont}}

%% ---------- Part opener ------------------------------------------------------
\renewcommand\part{%
  \cleardoublepage\thispagestyle{empty}%
  \secdef\@part\@spart}
\def\@part[#1]#2{%
  \refstepcounter{part}%
  \addcontentsline{toc}{part}{بخش \tartibi{part}\hspace{1em}#1}%
  {\centering
   \vspace*{9\baselineskip}%
   {\headingfont\fontsize{13.5}{17}\selectfont بخش \tartibi{part}\par}%
   \vspace{1.2\baselineskip}%
   {\naskhdisplay\ketab@hairline{1.55cm}\hskip .7em \ketab@fleuron\hskip .7em \ketab@hairline{1.55cm}\par}%
   \vspace{1.4\baselineskip}%
   {\naskhdisplay\bfseries\fontsize{24}{34}\selectfont #2\par}}%
  \cleardoublepage}

%% ---------- Poetry -----------------------------------------------------------
%% sher: classical two-hemistich (beyt) layout via bidipoem
\newenvironment{sher}
  {\par\vspace{1\gridunit \@minus .2\gridunit}\poemfont
   \setlength\baselineskip{\gridunit}%
   \begin{traditionalpoem}}
  {\end{traditionalpoem}\vspace{1\gridunit \@minus .2\gridunit}\par\noindent\ignorespaces}

%% ---------- Prose quotation (نقل‌قول) -----------------------------------------
\renewenvironment{quote}
  {\par
   \list{}{\leftmargin 1.7em \rightmargin 1.7em
     \topsep .5\gridunit \@plus .1\gridunit
     \partopsep\z@ \parsep\z@}%
   \item\relax\small
   \setlength\baselineskip{\gridunit}% register-locked leading
   \setlength\parindent{1em}}
  {\endlist}

%% ---------- Scholarly apparatus ----------------------------------------------
\autofootnoterule
%% Latin equivalent in a left-to-right footnote — the standard convention of
%% Persian theory translation (e.g. امر قطعه‌وار → footnote: the fragmentary)
\newcommand\termfn[2]{#1\LTRfootnote{\textit{#2}}}
%% Inline Latin gloss: فارسی (Latin)
\newcommand\termin[2]{#1 (\lr{\textit{#2}})}
%% Translator's note: appends the ــ م. siglum
\newcommand\mfootnote[1]{\footnote{#1 ــ م.}}

%% ---------- Front-matter pages ------------------------------------------------
\newcommand\halftitlepage{%
  \thispagestyle{empty}%
  \begin{center}
    \vspace*{6\baselineskip}
    {\naskhdisplay\bfseries\fontsize{16}{22}\selectfont \ketab@title\par}
  \end{center}
  \clearpage}

\newcommand\maketitlepage{%
  \thispagestyle{empty}%
  \begin{center}
    \vspace*{3.2\baselineskip}
    \ifdefempty{\ketab@series}{}{%
      {\headinglight\fontsize{10.5}{14}\selectfont \ketab@series\par}
      \vspace{.5\baselineskip}
      {\naskhdisplay\ketab@hairline{2.1cm}\par}
      \vspace{2.4\baselineskip}}
    {\naskhdisplay\bfseries\fontsize{27}{36}\selectfont \ketab@title\par}
    \ifdefempty{\ketab@subtitle}{}{%
      \vspace{.9\baselineskip}
      {\headingfont\fontsize{14}{19}\selectfont \ketab@subtitle\par}}
    \vspace{3.2\baselineskip}
    {\naskhdisplay\fontsize{15}{20}\selectfont \ketab@author\par}
    \ifdefempty{\ketab@translator}{}{%
      \vspace{1.3\baselineskip}
      {\headingfont\fontsize{13}{18}\selectfont ترجمهٔ \ketab@translator\par}}
    \vfill
    {\naskhdisplay\ketab@fleuron\par}
    \vspace{.8\baselineskip}
    {\headingfont\fontsize{12.5}{16}\selectfont \ketab@publisher\par}
    \vspace{.35\baselineskip}
    {\headinglight\fontsize{10.5}{14}\selectfont \ketab@city، \ketab@year\par}
    \vspace*{1.2\baselineskip}
  \end{center}
  \clearpage}

%% شناسنامه — the colophon / CIP page (verso of the title page)
\newcommand\colophonrow[2]{\mbox{}\quad #1: #2\\[2pt]}
\newcommand\makecolophon{%
  \thispagestyle{empty}%
  \vspace*{\fill}
  \begin{center}
  \begin{minipage}{.88\textwidth}
    \headinglight\fontsize{9.5}{17}\selectfont
    \noindent\rule{\linewidth}{0.4pt}\\[7pt]
    \colophonrow{سرشناسه}{\ketab@author}
    \colophonrow{عنوان و نام پدیدآور}{\ketab@title\ / \ketab@author؛ ترجمهٔ \ketab@translator}
    \ifdefempty{\ketab@originaltitle}{}{\colophonrow{عنوان اصلی}{\lr{\ketab@originaltitle}}}
    \colophonrow{مشخصات نشر}{\ketab@city: \ketab@publisher، \ketab@year.}
    \ifdefempty{\ketab@isbn}{}{\colophonrow{شابک}{\lr{\ketab@isbn}}}
    \noindent\rule{\linewidth}{0.4pt}\\[9pt]
    \colophonrow{چاپ}{\ketab@edition}
    \ifdefempty{\ketab@printrun}{}{\colophonrow{شمارگان}{\ketab@printrun نسخه}}
    \ifdefempty{\ketab@price}{}{\colophonrow{بها}{\ketab@price}}
    \\[3pt]
    \noindent همهٔ حقوق این اثر برای ناشر محفوظ است.\\[7pt]
    \noindent\rule{\linewidth}{0.4pt}
  \end{minipage}
  \end{center}
  \vspace*{2\baselineskip}
  \clearpage}

\newcommand\dedicationpage[1]{%
  \cleardoublepage\thispagestyle{empty}%
  \begin{center}
    \vspace*{9\baselineskip}
    {\naskhdisplay\fontsize{13}{22}\selectfont #1\par}
  \end{center}
  \clearpage}

\newcommand\epigraphpage[2]{%
  \cleardoublepage\thispagestyle{empty}%
  \begin{center}
    \vspace*{9\baselineskip}
    \begin{minipage}{.72\textwidth}
      \centering\poemfont\fontsize{12.5}{24}\selectfont #1\par
      \vspace{1.1\baselineskip}
      {\headinglight\fontsize{9.5}{12}\selectfont ــ #2\par}
    \end{minipage}
  \end{center}
  \clearpage}

%% ---------- Front / main matter -----------------------------------------------
%% Front matter carries abjad folios (الف، ب، ج …), the classical Iranian usage.
\renewcommand\frontmatter{%
  \cleardoublepage
  \@mainmatterfalse
  \pagenumbering{abjad}}
\renewcommand\mainmatter{%
  \cleardoublepage
  \@mainmattertrue
  \pagenumbering{arabic}}

%% ---------- Table of contents ---------------------------------------------------
\renewcommand\contentsname{فهرست}
\renewcommand\tableofcontents{%
  \chapter*{\contentsname}%
  \markboth{\contentsname}{\contentsname}%
  \@starttoc{toc}}

\renewcommand*\l@part[2]{%
  \addpenalty{-\@highpenalty}%
  \addvspace{1.8em \@plus\p@}%
  {\headingfont\bfseries\fontsize{12.5}{18}\selectfont
   \parindent\z@ \noindent #1\par}%
  \penalty\@highpenalty}

\renewcommand*\l@chapter[2]{%
  \ifnum \c@tocdepth >\m@ne
    \addpenalty{-\@highpenalty}%
    \vskip 1.05em \@plus\p@
    \setlength\@tempdima{2.1em}%
    \begingroup
      \parindent \z@ \rightskip \@pnumwidth
      \parfillskip -\@pnumwidth
      \leavevmode \headingfont\fontsize{12}{18}\selectfont
      \advance\leftskip\@tempdima
      \hskip -\leftskip
      {\bfseries #1}\nobreak\hskip .5em plus 1fil\relax
      \nobreak{#2}\par
      \penalty\@highpenalty
    \endgroup
  \fi}

%% ---------- نمایه: authoring commands & layout -----------------------------
\renewcommand\indexname{نمایه}
%% plain concept entry
\newcommand\ix[1]{\index{#1}}
%% name entry with Latin original: sorted by the Persian, displayed with both
\newcommand\namix[2]{\index{#1@#1 (\lr{\footnotesize #2})}}
%% letter heading emitted by tools/persian-index.py
\newcommand\ketabindexletter[1]{{\headingfont\bfseries #1}}

\renewenvironment{theindex}{%
  \if@twocolumn \@restonecolfalse \else \@restonecoltrue \fi
  \columnseprule\z@
  \columnsep 2.4em
  \twocolumn[\@makeschapterhead{\indexname}]%
  \markboth{\indexname}{\indexname}%
  \addcontentsline{toc}{chapter}{\indexname}%
  \thispagestyle{empty}%
  \small
  \setlength\baselineskip{.85\gridunit}%
  \parindent\z@
  \parskip\z@ \@plus .3\p@\relax
  \let\item\@idxitem}
  {\if@restonecol\onecolumn\else\clearpage\fi}
\renewcommand\@idxitem{\par\hangindent 1.4em}
\renewcommand\subitem{\@idxitem \hspace*{1.4em}}
\renewcommand\indexspace{\par\vskip .8\gridunit\relax}

%% ---------- QR audio links: print–web bridge --------------------------------
%% \KetabSite{https://…} once in the preamble; then \chapteraudio{fasl-1}
%% at a chapter's end typesets a small QR linking to the chapter's web
%% reading page (#/slug) with its voiceover.
\def\ketab@site{}
\newcommand\KetabSite[1]{\def\ketab@site{#1}}
\newcommand\chapteraudio[1]{%
  \ifdefempty{\ketab@site}{}{%
    \par\vspace{2\gridunit \@minus .5\gridunit}%
    {\centering
     {\naskhdisplay\ketab@hairline{2.4cm}\par}%
     \vspace{.8\gridunit}%
     \begin{LTR}\qrcode[height=1.5cm]{\ketab@site/\#/#1}\end{LTR}\par
     \vspace{.55\gridunit}%
     {\headinglight\fontsize{9}{13}\selectfont خوانشِ صوتیِ این فصل\par}%
    }\par}}

%% ---------- PDF metadata ----------------------------------------------------------
\AtBeginDocument{%
  \hypersetup{
    pdftitle={\ketab@title},
    pdfauthor={\ketab@author},
    pdfcreator={ketab.cls / XeLaTeX}}}

\endinput
