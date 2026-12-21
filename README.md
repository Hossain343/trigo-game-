# Trigo Game — Triathlete Character (Godot 4)

کاراکتر ورزشکار سه‌گانه (تری‌اتلون) ساخته‌شده از روی عکس مرجع، با حفظ چهره و استایل برای بازی در گادوت.

## کاراکتر — جزئیات حفظ‌شده از عکس

- **چهره:** پوست برنزه، ریش کوتاه تیره + سبیل، ابرو، بینی، گوش
- **کلاه شنا:** زرد با نوارهای نارنجی (تکسچر `assets/textures/swim_cap.png`)
- **عینک شنا:** مشکی با بند دور سر
- **تری‌سوت:** مشکی بدون آستین با پنل‌های قرمز کناری + نوشته `TRI` روی سینه (تکسچر `assets/textures/trisuit_front.png`)
- **شماره مسابقه:** بیب سفید با عدد روی سینه (قابل تغییر)
- **ساعت ورزشی:** روی مچ دست چپ
- **خالکوبی:** روی بازوی چپ
- **فرم بدن:** اتلتیک و عضلانی، شانه‌های پهن

> عکس اصلی مرجع: `assets/reference/character-reference.png`

## ساختار پروژه

```
project.godot
scenes/
  Character.tscn   ← کاراکتر اصلی (CharacterBody3D)
  Main.tscn        ← صحنه پیش‌نمایش (نور، زمین، دوربین)
scripts/
  character.gd     ← ساخت مدل + انیمیشن رویه‌ای
assets/
  reference/character-reference.png
  textures/trisuit_front.png
  textures/swim_cap.png
```

## نحوه استفاده در گادوت

1. پروژه را در **Godot 4.3+** باز کن (`project.godot`).
2. صحنه `scenes/Main.tscn` را اجرا کن تا پیش‌نمایش ببینی.
3. برای استفاده در بازی خودت، `scenes/Character.tscn` را Instance کن.

### تنظیمات از Inspector

| متغیر | توضیح |
|---|---|
| `skin_color` | رنگ پوست |
| `cap_color` | رنگ کلاه شنا |
| `suit_color` / `suit_accent_color` | رنگ تری‌سوت / پنل قرمز |
| `has_beard` / `has_goggles` / `has_watch` / `has_tattoo` | نمایش/مخفی جزئیات |
| `show_bib` / `race_number` | بیب مسابقه و عدد آن |
| `animation_mode` | `idle` / `run` / `swim_exit` |

### API اسکریپت

```gdscript
character.set_animation_mode("run")      # idle | run | swim_exit
character.set_race_number("12")          # تغییر شماره بیب
character.set_run_speed(10.0)            # سرعت دویدن
```

- `idle` — تنفس و حالت ایستاده
- `run` — دویدن با چرخه دست/پا
- `swim_exit` — ژست خروج از آب (مثل عکس مرجع: یک دست روی سینه)

## نکته

مدل به‌صورت رویه‌ای (Procedural) با Primitive Mesh ساخته می‌شود تا بدون نیاز به بلندر/فایل خارجی، مستقیم در گادوت قابل ویرایش باشد. برای رندر فوتورئال‌تر، می‌توان تکسچرهای `assets/textures/` را با مدل‌های سه‌بعدی حرفه‌ای جایگزین کرد.
