import csv
import re
import os
import time
import random
from pathlib import Path
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup


BASE_URL = "https://liftmanual.com"
CATEGORIES = [
    f"{BASE_URL}/strength/",
    f"{BASE_URL}/stretching/",
    f"{BASE_URL}/cardio/",
    f"{BASE_URL}/routines/"
]
MEDIA_DIR = Path("exercise_media")
HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/123.0.0.0 Safari/537.36"
    ),
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8",
    "Accept-Language": "en-US,en;q=0.9",
}


def is_valid_exercise_link(href: str) -> bool:
    if not href:
        return False
    parsed = urlparse(href)
    # Check if internal
    if parsed.netloc and "liftmanual.com" not in parsed.netloc:
        return False
    
    path = parsed.path.lower().strip("/")
    if not path:
        return False

    blocked = {
        "strength", "stretching", "cardio", "routines", "guides",
        "category", "tag", "wp-content", "wp-admin", "contact",
        "about", "privacy", "disclaimer", "page", "search"
    }
    
    parts = path.split("/")
    if parts[0] in blocked:
        return False
        
    return len(parts) == 1


def extract_media_url(exercise_name: str, exercise_url: str, session: requests.Session) -> str:
    """Brute Force Extraction: Exhaustive search with high-visibility logging."""
    try:
        time.sleep(random.uniform(1.5, 3.0))
        response = session.get(exercise_url, headers=HEADERS, timeout=15)
        if response.status_code == 403:
            print(f"  [Error 403] Blocked on {exercise_url}")
            return ""
        response.raise_for_status()
    except requests.RequestException as e:
        print(f"  [Error] Request failed for {exercise_url}: {e}")
        return ""

    soup = BeautifulSoup(response.text, "html.parser")
    # Search EVERYTHING
    all_imgs = soup.find_all("img")
    
    candidates = []
    norm_name = exercise_name.lower().strip()
    slug_name = re.sub(r"[^a-z0-9]+", "-", norm_name).strip("-")
    
    for img in all_imgs:
        # Check every possible attribute for a URL
        src = (
            img.get("data-lazy-src") or 
            img.get("data-src") or 
            img.get("data-lazy-srcset") or
            img.get("src") or ""
        )
        # Handle srcset case (take first part)
        src = src.split(" ")[0].split(",")[0].strip()
        
        if not src or src.startswith("data:image/"):
            continue
            
        full_url = urljoin(BASE_URL, src)
        alt = (img.get("alt") or "").lower().strip()
        
        score = 0
        
        # 1. Name Match (Super High Priority)
        if norm_name == alt or slug_name in full_url.lower():
            score += 500
        elif norm_name in alt or alt in norm_name:
            score += 200
            
        # 2. Format Match
        ext = "".join(Path(full_url.lower().split("?")[0]).suffixes)
        if ".gif" in ext:
            score += 100
        elif ".webp" in ext:
            score += 50
        elif ".jpg" in ext or ".jpeg" in ext:
            score += 25
            
        # 3. Size Hint (prefer larger dimensions if provided)
        width = int(img.get("width") or 0)
        if width > 500:
            score += 10
            
        # 4. Filter Clutter (penalty instead of skip)
        if any(x in full_url.lower() for x in ["logo", "gravatar", "ads", "pixel", "icon"]):
            score -= 1000  # Strong penalty but not fatal if it's the only one
            
        candidates.append({"url": full_url, "score": score, "alt": alt})

    if not candidates:
        print(f"  [Warning] No viable image candidates found on {exercise_url}")
        # Log snippet for debugging
        # print(response.text[:200])
        return ""

    # Sort and pick winner
    candidates.sort(key=lambda x: x["score"], reverse=True)
    winner = candidates[0]
    
    # Debug: Print choice if score is decent
    if winner["score"] > 0:
        print(f"  [✓] Picked image (Score {winner['score']}): {Path(winner['url']).name} | Alt: '{winner['alt']}'")
    else:
        # If best score is negative or zero, we still try it but warn
        print(f"  [?] Low-confidence choice (Score {winner['score']}): {Path(winner['url']).name}")
        
    return winner["url"]


def safe_slug(text: str) -> str:
    cleaned = re.sub(r"[^a-zA-Z0-9]+", "-", text.strip().lower())
    return cleaned.strip("-") or "exercise"


def infer_file_extension(media_url: str, content_type: str) -> str:
    lowered = media_url.lower().split("?")[0]
    for ext in [".gif", ".webp", ".png", ".jpeg", ".jpg"]:
        if lowered.endswith(ext):
            return ".jpg" if ext == ".jpeg" else ext
    
    content_type = (content_type or "").lower()
    if "gif" in content_type: return ".gif"
    if "webp" in content_type: return ".webp"
    return ".jpg"


def get_existing_file(file_stem: str) -> Path:
    """Matches any extension that is valid and non-empty."""
    for ext in [".gif", ".jpg", ".png", ".webp", ".jpeg"]:
        path = MEDIA_DIR / f"{file_stem}{ext}"
        if path.exists() and path.stat().st_size > 800: # Larger threshold
            return path
    return None


def download_media(media_url: str, file_stem: str, session: requests.Session) -> str:
    if not media_url:
        return ""

    # Double check skip
    existing = get_existing_file(file_stem)
    if existing:
        return str(existing)

    try:
        time.sleep(random.uniform(0.5, 1.0))
        response = session.get(media_url, headers=HEADERS, timeout=20)
        response.raise_for_status()
    except requests.RequestException as e:
        print(f"  [Error] Download failed for {media_url}: {e}")
        return ""

    content_type = response.headers.get("Content-Type", "")
    extension = infer_file_extension(media_url, content_type)
    file_path = MEDIA_DIR / f"{file_stem}{extension}"

    try:
        file_path.write_bytes(response.content)
    except OSError as e:
        print(f"  [Error] File write failed for {file_path}: {e}")
        return ""

    return str(file_path)


def scrape_exercises():
    session = requests.Session()
    session.headers.update(HEADERS)
    
    try:
        exercises = {}
        
        for category_url in CATEGORIES:
            print(f"Fetching index: {category_url}...")
            try:
                response = session.get(category_url, timeout=20)
                response.raise_for_status()
                soup = BeautifulSoup(response.text, "html.parser")

                count = 0
                for item in soup.find_all("a"):
                    name = item.get_text(strip=True)
                    href = item.get("href", "")
                    full_link = urljoin(BASE_URL, href)
                    if name and is_valid_exercise_link(full_link):
                        exercises.setdefault(name, full_link)
                        count += 1
                print(f"  Found {count} exercises.")
            except Exception as e:
                print(f"  Category Error: {e}")

        MEDIA_DIR.mkdir(exist_ok=True)
        rows = []
        total = len(exercises)
        print(f"\nTotal unique exercises: {total}")
        
        for i, name in enumerate(sorted(exercises.keys()), 1):
            url = exercises[name]
            stem = safe_slug(name)
            
            existing = get_existing_file(stem)
            if existing:
                rows.append((name, url, str(existing)))
                if i % 100 == 0:
                    print(f"[{i}/{total}] Already have media for {name}")
                continue

            print(f"[{i}/{total}] Scraping: {name}")
            media_url = extract_media_url(name, url, session)
            path = download_media(media_url, stem, session)
            
            rows.append((name, url, path))

        # Final export
        with open("lift_manual_workouts.csv", "w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(["Exercise Name", "Exercise URL", "Media File"])
            writer.writerows(rows)

        success = sum(1 for row in rows if row[2])
        print(f"\nDone! Final Coverage: {success}/{total} ({ (success/total)*100:.1f}%)")

    except Exception as e:
        print(f"Fatal Scraper Error: {e}")

if __name__ == "__main__":
    scrape_exercises()