# 长安大学博士学位论文

编辑入口为 `main.tex`，排版及封面信息在 `chdsetup.tex`。在项目根目录运行 `make`，生成 `main.pdf` 和供源码跳转的 `main.synctex.gz`。编译需要 XeLaTeX、BibTeX 和 latexmk。

正文保存在 `chapters/`。文件名前的两位数字与目录章号一致。摘要与符号清单分别为 `abstract.tex` 和 `notation.tex`。

插图与绘图源文件位于 `figures/chapterNN/`，参考文献位于 `bib/`，正文表格位于 `tables/chapterNN/`，符号清单中的表格位于 `tables/frontmatter/`。每张表单独保存为一个 `.tex` 文件，由正文在原位置通过 `\input` 引入。实验原始数据在本地 `src/raw/chapterNN/` 留存，不纳入 Git。跨章使用的素材只保留一份。学校格式参考文件位于 `docs/`。
