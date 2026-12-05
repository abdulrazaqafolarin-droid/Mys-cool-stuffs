#!/usr/bin/env python3
"""Fetch the MySchool novel catalogue and chapter revision summaries.

The public API exposes:

    GET https://myschool.ng/api/classroom/novels
    GET https://myschool.ng/api/classroom/novels/chapters

The chapters endpoint returns every chapter in one response and ignores
``novel_id``; this script filters locally. It writes:

    novels_raw.json          raw /api/classroom/novels response
    chapters_raw.json        raw /api/classroom/novels/chapters response
    novels_combined.json     normalized catalogue with nested chapters
    NOVELS_INDEX.md          human-readable index
    chapters_md/*.md         one Markdown file per novel that has chapters
    covers/*                 cover images (unless --no-covers)

The API returns novel metadata and revision summaries, not the full text of
the published novels. Use the exported JSON with the Flutter module:

    NovelsModule.screen(
      api: api,
      demoMode: true,
      assetPath: 'assets/novels/novels_combined.json',
    )

Then add the asset to pubspec.yaml:

    flutter:
      assets:
        - assets/novels/novels_combined.json
        - assets/novels/covers/

This script only uses the Python standard library.
"""

from __future__ import annotations

import argparse
import html
import json
import pathlib
import re
import sys
import time
import urllib.error
import urllib.request

BASE = "https://myschool.ng"
NOVELS_PATH = "/api/classroom/novels"
CHAPTERS_PATH = "/api/classroom/novels/chapters"
HEADERS = {
    "Accept": "application/json",
    "User-Agent": "MySchool/8.2.3 (Android)",
}


def fetch_json(path: str, timeout: int, retries: int = 3) -> dict:
    url = BASE + path
    last_error: Exception | None = None
    for attempt in range(1, retries + 1):
        try:
            request = urllib.request.Request(url, headers=HEADERS)
            with urllib.request.urlopen(request, timeout=timeout) as response:
                return json.loads(response.read().decode("utf-8"))
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
            last_error = exc
            if attempt < retries:
                wait = attempt * 3
                print(f"  retry {attempt}/{retries} for {path}: {exc} ({wait}s)")
                time.sleep(wait)
    raise SystemExit(f"Could not fetch {url}: {last_error}")


def strip_html(value: str | None) -> str:
    text = value or ""
    text = re.sub(r"<br\s*/?>", "\n", text, flags=re.I)
    text = re.sub(r"</p\s*>", "\n\n", text, flags=re.I)
    text = re.sub(r"</li\s*>", "\n", text, flags=re.I)
    text = re.sub(r"<[^>]+>", "", text)
    text = html.unescape(text)
    text = re.sub(r"[ \t]+\n", "\n", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


def safe_name(value: str) -> str:
    value = re.sub(r"[^A-Za-z0-9._ -]+", "_", value or "")
    return value.strip().replace(" ", "_")[:80] or "novel"


def download_cover(image: str, out_dir: pathlib.Path, timeout: int) -> bool:
    if not image:
        return False
    destination = out_dir / image
    if destination.exists() and destination.stat().st_size > 0:
        return True
    url = f"{BASE}/storage/novels/{image}"
    try:
        request = urllib.request.Request(
            url, headers={"User-Agent": HEADERS["User-Agent"]}
        )
        with urllib.request.urlopen(request, timeout=timeout) as response:
            destination.write_bytes(response.read())
        return True
    except Exception as exc:  # noqa: BLE001 - report and continue
        print(f"  cover failed: {image}: {exc}")
        return False


def build_combined(novels: dict, chapters: dict) -> list[dict]:
    by_novel: dict[str, list[dict]] = {}
    for chapter in chapters.get("data", []):
        by_novel.setdefault(str(chapter.get("novel_id")), []).append(chapter)

    combined: list[dict] = []
    for novel in novels.get("data", []):
        novel_id = str(novel.get("id"))
        chapter_rows = sorted(
            by_novel.get(novel_id, []),
            key=lambda row: (row.get("chapter_number") or 0, row.get("id") or 0),
        )
        image = novel.get("image")
        combined.append(
            {
                "id": novel.get("id"),
                "title": novel.get("title"),
                "description": novel.get("description"),
                "description_text": strip_html(novel.get("description")),
                "subject_id": novel.get("subject_id"),
                "is_current": novel.get("is_current"),
                "status": novel.get("status"),
                "image": image,
                "image_url": f"{BASE}/storage/novels/{image}" if image else None,
                "updated_at": novel.get("updated_at"),
                "exam_types": novel.get("exam_types"),
                "chapters": [
                    {
                        "id": chapter.get("id"),
                        "novel_id": chapter.get("novel_id"),
                        "chapter_number": chapter.get("chapter_number"),
                        "title": chapter.get("title"),
                        "description_html": chapter.get("description"),
                        "description_text": strip_html(chapter.get("description")),
                        "is_free": chapter.get("is_free"),
                        "status": chapter.get("status"),
                        "updated_at": chapter.get("updated_at"),
                    }
                    for chapter in chapter_rows
                ],
            }
        )
    return combined


def write_markdown(combined: list[dict], out_dir: pathlib.Path) -> None:
    chapter_count = sum(len(novel["chapters"]) for novel in combined)
    with_chapters = sum(1 for novel in combined if novel["chapters"])
    lines = [
        "# MySchool novels export",
        "",
        f"Source: `{BASE}{NOVELS_PATH}` and `{BASE}{CHAPTERS_PATH}`",
        "",
        f"Novels: {len(combined)} · with chapters: {with_chapters} · "
        f"chapter summaries: {chapter_count}",
        "",
    ]
    for novel in combined:
        lines.append(f"## {novel['title']}")
        lines.append("")
        if novel["description_text"]:
            lines.append(novel["description_text"])
            lines.append("")
        if novel["chapters"]:
            lines.append("### Chapters")
            lines.append("")
            for chapter in novel["chapters"]:
                lines.append(
                    f"- **{chapter['title']}** "
                    f"(#{chapter['chapter_number']})"
                )
            lines.append("")
        else:
            lines.append("_No chapter summaries available._")
            lines.append("")
    (out_dir / "NOVELS_INDEX.md").write_text(
        "\n".join(lines), encoding="utf-8"
    )

    chapter_dir = out_dir / "chapters_md"
    chapter_dir.mkdir(exist_ok=True)
    for novel in combined:
        if not novel["chapters"]:
            continue
        lines = [f"# {novel['title']}", ""]
        if novel["description_text"]:
            lines.extend([novel["description_text"], ""])
        for chapter in novel["chapters"]:
            lines.append(
                f"## {chapter['title']} (#{chapter['chapter_number']})"
            )
            lines.append("")
            if chapter["description_text"]:
                lines.extend([chapter["description_text"], ""])
        filename = f"{novel['id']}_{safe_name(novel['title'])}.md"
        (chapter_dir / filename).write_text(
            "\n".join(lines), encoding="utf-8"
        )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--out",
        type=pathlib.Path,
        default=pathlib.Path("novels_export"),
        help="output directory (default: ./novels_export)",
    )
    parser.add_argument(
        "--timeout",
        type=int,
        default=30,
        help="per-request timeout in seconds (default: 30)",
    )
    parser.add_argument(
        "--no-covers",
        action="store_true",
        help="skip cover downloads",
    )
    args = parser.parse_args()

    out_dir: pathlib.Path = args.out
    out_dir.mkdir(parents=True, exist_ok=True)

    print(f"Fetching {BASE}{NOVELS_PATH}")
    novels = fetch_json(NOVELS_PATH, args.timeout)
    print(f"  {len(novels.get('data', []))} novels")
    (out_dir / "novels_raw.json").write_text(
        json.dumps(novels, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    print(f"Fetching {BASE}{CHAPTERS_PATH}")
    chapters = fetch_json(CHAPTERS_PATH, args.timeout)
    print(f"  {len(chapters.get('data', []))} chapters")
    (out_dir / "chapters_raw.json").write_text(
        json.dumps(chapters, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    combined = build_combined(novels, chapters)
    (out_dir / "novels_combined.json").write_text(
        json.dumps(combined, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    write_markdown(combined, out_dir)

    if not args.no_covers:
        cover_dir = out_dir / "covers"
        cover_dir.mkdir(exist_ok=True)
        downloaded = 0
        for novel in combined:
            image = novel.get("image")
            if image and download_cover(image, cover_dir, args.timeout):
                downloaded += 1
        print(f"  {downloaded} cover images")

    total_chapters = sum(len(novel["chapters"]) for novel in combined)
    with_chapters = sum(1 for novel in combined if novel["chapters"])
    print(
        f"Done: {len(combined)} novels, {with_chapters} with chapters, "
        f"{total_chapters} chapter summaries"
    )
    print(f"Output: {out_dir.resolve()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
