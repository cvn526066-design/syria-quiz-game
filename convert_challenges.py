import json
from pathlib import Path

SOURCE_PACKS_DIR = Path("tmp_packs")
OUTPUT_JSON_PATH = Path("assets/data/converted_challenges.json")
OUT_IMAGES_DIR = Path("assets/images/fathal")
OUT_AUDIO_DIR = Path("assets/audio/fathal")


def find_media_file(folder: Path, stem_name: str):
    if not folder.exists() or not stem_name:
        return None
    for f in folder.iterdir():
        if f.is_file() and f.stem == stem_name:
            return f
    return None


def copy_media_if_exists(src_folder: Path, asset_id: str, dest_folder: Path, prefix: str):
    found = find_media_file(src_folder, asset_id)
    if not found:
        return None
    dest_folder.mkdir(parents=True, exist_ok=True)
    target_name = f"{asset_id}{found.suffix.lower()}"
    target_path = dest_folder / target_name
    target_path.write_bytes(found.read_bytes())
    return f"{prefix}/{target_name}"


def convert_all() -> None:
    converted_challenges = []
    challenge_dirs = sorted(SOURCE_PACKS_DIR.rglob("challenge_*"))

    for ch_dir in challenge_dirs:
        if not ch_dir.is_dir():
            continue
        content_file = ch_dir / "content.json"
        if not content_file.exists():
            continue

        src_images = next((p for p in ch_dir.rglob("images") if p.is_dir()), ch_dir / "images")
        src_audios = next((p for p in ch_dir.rglob("audios") if p.is_dir()), ch_dir / "audios")

        raw = json.loads(content_file.read_text(encoding="utf-8"))
        ch_meta = raw.get("challenge", {})
        stages_out = []

        for st in raw.get("stages", []):
            st_type = st.get("type", "")
            payload = st.get("payload", {})
            item = {
                "id": st.get("id"),
                "type": st_type,
                "difficulty": st.get("difficulty", 1),
                "title": st.get("title", ""),
                "instruction": st.get("instruction") or "",
                "time_limit_sec": st.get("rules", {}).get("timeLimitSec", 12),
            }

            if st_type == "quote_image_choice":
                item["question"] = f"مين قال: «{payload.get('quote', '')}»؟"
                opts = []
                for opt in payload.get("options", []):
                    img_path = copy_media_if_exists(
                        src_images, opt.get("imageAsset", ""), OUT_IMAGES_DIR, "assets/images/fathal"
                    )
                    opts.append({"label": opt.get("label", ""), "image_url": img_path})
                item["options"] = opts
                item["correct_index"] = payload.get("correctIndex", 0)

            elif st_type in ("flash_image", "discover_character"):
                item["question"] = payload.get("question", "")
                item["options"] = payload.get("options", [])
                item["correct_index"] = payload.get("correctIndex", 0)
                item["image_url"] = copy_media_if_exists(
                    src_images, payload.get("imageAsset", ""), OUT_IMAGES_DIR, "assets/images/fathal"
                )
                if payload.get("revealImageAsset"):
                    item["reveal_image_url"] = copy_media_if_exists(
                        src_images, payload.get("revealImageAsset", ""), OUT_IMAGES_DIR, "assets/images/fathal"
                    )

            elif st_type == "image_choice":
                item["question"] = payload.get("question", "")
                opts = []
                for opt in payload.get("options", []):
                    img_path = copy_media_if_exists(
                        src_images, opt.get("imageAsset", ""), OUT_IMAGES_DIR, "assets/images/fathal"
                    )
                    opts.append({"label": opt.get("label", ""), "image_url": img_path})
                item["options"] = opts
                item["correct_index"] = payload.get("correctIndex", 0)

            elif st_type == "audio_listen":
                item["question"] = payload.get("question", "")
                item["options"] = payload.get("options", [])
                item["correct_index"] = payload.get("correctIndex", 0)
                item["audio_url"] = copy_media_if_exists(
                    src_audios, payload.get("audioAsset", ""), OUT_AUDIO_DIR, "assets/audio/fathal"
                )

            elif st_type == "true_false":
                item["statement"] = payload.get("statement", "")
                item["is_true"] = payload.get("isTrue", True)

            elif st_type == "order_series":
                item["items"] = payload.get("items", [])
                item["correct_order"] = payload.get("correctOrder", [])

            elif st_type == "question_answer":
                item["question"] = payload.get("question", "")
                item["options"] = payload.get("options", [])
                item["correct_index"] = payload.get("correctIndex", 0)

            elif st_type == "artist_match":
                pairs = []
                for p in payload.get("items", []):
                    img_path = copy_media_if_exists(
                        src_images, p.get("imageAsset", ""), OUT_IMAGES_DIR, "assets/images/fathal"
                    )
                    pairs.append({
                        "id": p.get("id"),
                        "name": p.get("name"),
                        "image_url": img_path,
                    })
                item["pairs"] = pairs

            elif st_type == "proverb_complete":
                item["template"] = payload.get("template", "")
                item["options"] = payload.get("options", [])
                item["correct_index"] = payload.get("correctIndex", 0)

            stages_out.append(item)

        converted_challenges.append({
            "id": ch_meta.get("id", ch_dir.name),
            "title": ch_meta.get("title", ch_dir.name),
            "max_attempts": ch_meta.get("maxAttempts", 3),
            "stages": stages_out,
        })

    OUTPUT_JSON_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT_JSON_PATH.write_text(
        json.dumps({"challenges": converted_challenges}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"تم تحويل {len(converted_challenges)} تحدياً إلى {OUTPUT_JSON_PATH}")


if __name__ == "__main__":
    convert_all()
