"""Convert a Markdown file to a styled PDF via headless Chrome.
Usage: md2pdf.py input.md output.pdf
"""
import subprocess
import sys
import tempfile
from pathlib import Path

import markdown

CSS = """
@page { size: A4; margin: 16mm 14mm; }
body { font-family: -apple-system, 'Helvetica Neue', Arial, sans-serif; font-size: 10.5pt;
       line-height: 1.45; color: #1f2328; }
h1 { font-size: 20pt; color: #0b4f9c; border-bottom: 3px solid #0b4f9c; padding-bottom: 4px; }
h2 { font-size: 14.5pt; color: #0b4f9c; margin-top: 18px; border-bottom: 1px solid #c9d7ea;
     padding-bottom: 2px; page-break-after: avoid; }
h3 { font-size: 12pt; color: #24425f; margin-top: 12px; page-break-after: avoid; }
table { border-collapse: collapse; width: 100%; margin: 6px 0 10px; font-size: 9.5pt;
        page-break-inside: avoid; }
th, td { border: 1px solid #c9d1d9; padding: 4px 6px; vertical-align: top; text-align: left; }
th { background: #eaf1fb; }
tr:nth-child(even) td { background: #f8fafc; }
code { font-family: Menlo, Consolas, monospace; font-size: 9pt; background: #f1f3f5;
       padding: 1px 3px; border-radius: 3px; }
pre { background: #f6f8fa; border: 1px solid #d0d7de; border-radius: 4px; padding: 8px;
      font-size: 8.8pt; line-height: 1.35; white-space: pre-wrap; page-break-inside: avoid; }
pre code { background: none; padding: 0; }
hr { border: none; border-top: 1px dashed #c9d1d9; margin: 14px 0; }
a { color: #0b4f9c; text-decoration: none; }
"""


def main(src: str, dst: str) -> None:
    text = Path(src).read_text(encoding="utf-8")
    body = markdown.markdown(text, extensions=["tables", "fenced_code", "toc", "sane_lists"])
    html = f"<!doctype html><html><head><meta charset='utf-8'><style>{CSS}</style></head><body>{body}</body></html>"
    with tempfile.NamedTemporaryFile("w", suffix=".html", delete=False, encoding="utf-8") as f:
        f.write(html)
        html_path = f.name
    chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    subprocess.run(
        [chrome, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
         f"--print-to-pdf={Path(dst).resolve()}", f"file://{html_path}"],
        check=True, capture_output=True,
    )


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
