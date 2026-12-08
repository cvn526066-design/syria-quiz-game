import json
import os
import urllib.parse
import urllib.request
from pathlib import Path

JSON_PATH = Path("assets/data/all_quizzes.json")
IMAGES_DIR = Path("assets/images")
AUDIO_DIR = Path("assets/audio")

# حدد أرقام الأسئلة التي تريد تحويلها إلى صور أو صوت (مثلاً السؤال 2 في كل مرحلة)
IMAGE_QUESTION_INDEXES = {1}  # index 1 = السؤال الثاني
AUDIO_QUESTION_INDEXES = {2}  # index 2 = السؤال الثالث


def generate_ai_image(prompt_text: str, out_path: Path) -> bool:
    """توليد صورة بالذكاء الاصطناعي وحفظها محلياً."""
    safe_prompt = urllib.parse.quote(
        f"Clean educational quiz illustration, high clarity, no text, {prompt_text}"
    )
    url = f"https://image.pollinations.ai/prompt/{safe_prompt}?width=800&height=450&nologo=true"
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=45) as resp:
            data = resp.read()
            if len(data) > 500:
                out_path.write_bytes(data)
                return True
    except Exception as e:
        print(f"[Image Error] {out_path.name}: {e}")
    return False


def generate_tts_audio(text: str, out_path: Path) -> bool:
    """توليد ملف صوتي عربي عبر gTTS إن كانت المكتبة مثبتة."""
    try:
        from gtts import gTTS  # type: ignore

        tts = gTTS(text=text, lang="ar")
        tts.save(str(out_path))
        return True
    except ImportError:
        print("مكتبة gTTS غير مثبتة. ثبّتها بالأمر: pip install gtts")
        return False
    except Exception as e:
        print(f"[Audio Error] {out_path.name}: {e}")
        return False


def main() -> None:
    IMAGES_DIR.mkdir(parents=True, exist_ok=True)
    AUDIO_DIR.mkdir(parents=True, exist_ok=True)

    data = json.loads(JSON_PATH.read_text(encoding="utf-8"))

    for cat in data.get("categories", []):
        cat_title = cat.get("category_title", "")
        for stage in cat.get("stages", []):
            questions = stage.get("questions", [])
            for idx, q in enumerate(questions):
                qid = q.get("id", f"q_{idx}")
                prompt = q.get("prompt", "")

                if idx in IMAGE_QUESTION_INDEXES:
                    img_file = IMAGES_DIR / f"{qid}.jpg"
                    if generate_ai_image(f"{cat_title}: {prompt}", img_file):
                        q["type"] = "image"
                        q["image_url"] = f"assets/images/{img_file.name}"
                        q.pop("audio_url", None)
                        print(f"✔ صورة جاهزة: {q['image_url']}")

                elif idx in AUDIO_QUESTION_INDEXES:
                    aud_file = AUDIO_DIR / f"{qid}.mp3"
                    if generate_tts_audio(prompt, aud_file):
                        q["type"] = "audio"
                        q["audio_url"] = f"assets/audio/{aud_file.name}"
                        q.pop("image_url", None)
                        print(f"✔ صوت جاهز: {q['audio_url']}")

    JSON_PATH.write_text(
        json.dumps(data, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print("تم تحديث all_quizzes.json بنجاح.")


if __name__ == "__main__":
    main()
