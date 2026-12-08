# لينكات الدعاية والتتبع

اللعبة بتحفظ أول مصدر جيه منه كل جهاز، وبتضيفه لكل الأحداث في Firestore باسم:
`acq_source`, `acq_medium`, `acq_campaign`, `acq_ref`.

يعني لو حد جيه من TikTok، هتلاقي `acq_source = tiktok` على أول `app_open` و`install`.

## اللينكات الجاهزة

| القناة | اللينك |
| --- | --- |
| TikTok — البايو | `https://sega25.web.app/?utm_source=tiktok&utm_medium=bio&utm_campaign=launch` |
| TikTok — فيديو 1 | `https://sega25.web.app/?utm_source=tiktok&utm_medium=video&utm_campaign=launch&utm_content=video1` |
| TikTok — فيديو 2 | `https://sega25.web.app/?utm_source=tiktok&utm_medium=video&utm_campaign=launch&utm_content=video2` |
| TikTok — فيديو 3 | `https://sega25.web.app/?utm_source=tiktok&utm_medium=video&utm_campaign=launch&utm_content=video3` |
| Instagram — Reels | `https://sega25.web.app/?utm_source=instagram&utm_medium=reel&utm_campaign=launch` |
| Facebook — صفحة | `https://sega25.web.app/?utm_source=facebook&utm_medium=page&utm_campaign=launch` |
| Facebook — جروبات | `https://sega25.web.app/?utm_source=facebook&utm_medium=group&utm_campaign=launch` |
| WhatsApp — حالة | `https://sega25.web.app/?utm_source=whatsapp&utm_medium=status&utm_campaign=launch` |
| WhatsApp — برودكاست | `https://sega25.web.app/?utm_source=whatsapp&utm_medium=broadcast&utm_campaign=launch` |
| Telegram | `https://sega25.web.app/?utm_source=telegram&utm_medium=channel&utm_campaign=launch` |
| YouTube Shorts | `https://sega25.web.app/?utm_source=youtube&utm_medium=short&utm_campaign=launch` |
| مؤثر — اسمه | `https://sega25.web.app/?utm_source=influencer&utm_medium=dm&utm_campaign=launch&ref=اسم_الحساب` |

> غيّر `utm_content` لكل فيديو (video1, video2, video3) عشان تعرف أنهي فيديو جاب أكتر لعب.
> على Instagram Reels وYouTube Shorts استخدم نفس اللينك وغيّر `utm_source` و`utm_content` فقط.

## لينكات التحميل

- صفحة التحميل: `https://sega25.web.app/download`
- APK مباشر: `https://github.com/mohamedRajab0/Sega25/releases/latest/download/Sega25-1.2.4.apk`

لما تعمل حملة لتحميل التطبيق، استخدم لينك صفحة التحميل مع UTM، مش لينك APK مباشر،
عشان تقدر تقيس الزيارات.

## طريقة قراءة النتائج

1. افتح Firebase Console → مشروع `sega25-new`.
2. Firestore Database → مجموعة `events`.
3. فلتر على `event = install` وشوف توزيع `acq_source`.
4. فلتر على `event = quick_match_started` عشان تعرف مين بدأ يلعب فعلًا.
5. `retention_d1` و`retention_d7` بيظهروا بعد يوم وأسبوع من أول تثبيت.

> لو عايز تقارير أسهل، قولّي وأنا أعمللك سكريبت يطلع ملخص يومي.
