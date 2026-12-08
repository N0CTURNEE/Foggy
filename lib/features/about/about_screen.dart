import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/file_system/media_saver.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/sx_widgets.dart';

enum _Lang { en, fa }

                                                                             
                                                                             
const _creatorLink = 'https://t.me/the404bot?start=f27d0a7e18';

                                 
class _Step {
  final String title, body;
  const _Step(this.title, this.body);
}

                                                
   
                                         
                                                                                 
                                                            
                                                                           
class _T {
  final String tagline, intro;
  final List<String> chips;
  final String overviewTitle;
  final List<_Step> overview;
  final String encodeTitle, decodeTitle, historyTitle, tipsTitle;
  final List<_Step> encodeSteps, decodeSteps;
  final List<String> historyPoints, tips;
  final String creatorLabel, creatorName, creatorNote, creatorWarn;
  final String creatorOpen, creatorCopy, creatorOpenFailed, creatorCopied;
  const _T({
    required this.tagline,
    required this.intro,
    required this.chips,
    required this.overviewTitle,
    required this.overview,
    required this.encodeTitle,
    required this.decodeTitle,
    required this.historyTitle,
    required this.tipsTitle,
    required this.encodeSteps,
    required this.decodeSteps,
    required this.historyPoints,
    required this.tips,
    required this.creatorLabel,
    required this.creatorName,
    required this.creatorNote,
    required this.creatorWarn,
    required this.creatorOpen,
    required this.creatorCopy,
    required this.creatorOpenFailed,
    required this.creatorCopied,
  });
}

const _en = _T(
  tagline: 'Hide any file in the fog.',
  intro: 'Foggy turns your photos, videos and files into a cloud of '
      'meaningless text. Share it in any chat or e-mail and it stays '
      'unreadable to everyone, except the person you give the key to. '
      'They enter the key, and the original file comes back exactly as it was.',
  chips: [
    'Works offline',
    'No account',
    'Any file type',
  ],
  overviewTitle: 'The big picture',
  overview: [
    _Step('Lock',
        'Choose a file and a key. Foggy turns them into an encrypted text file.'),
    _Step('Send',
        'Send the text file and the key to the other person, each through a different channel.'),
    _Step('Unlock',
        'They import the text file, enter the same key and get your original file back.'),
  ],
  encodeTitle: 'Lock a file',
  decodeTitle: 'Unlock a file',
  historyTitle: 'History',
  tipsTitle: 'Good to know',
  encodeSteps: [
    _Step('Open the **ENCODE** tab',
        'It is the first tab on the home screen and is selected by default.'),
    _Step('Add a title (optional)',
        'A private label that helps you find this item later in History. Leave it empty and the file name is used.'),
    _Step('Choose your file',
        'Tap the dashed **Tap to upload** box, then pick **Image**, **Video** or **File / Audio** (PDF, documents, music, anything). '
            'The name and size appear so you can check it. Tap [[close]] to pick another file.'),
    _Step('Set a key',
        'Type your own key (at least 10 characters) or tap [[sparkle]] to generate a strong random one. Tap [[eye]] to show or hide it. '
            'The bar under the field fills up as the key gets stronger: longer, mixed upper and lower case, digits and symbols. '
            'The **Save key in History** box under it is off by default; tick it only if you want to be able to copy this key again later.'),
    _Step('Press **ENCODE**',
        'A progress ring shows the percentage. Big files take longer, and you can tap **Cancel** at any time.'),
    _Step('Save or share the encoded text',
        'When it says Encoded successfully, tap **DOWNLOAD TEXT FILE** to save it to your Downloads (or choose a place on the system Save screen), '
            'or **Share as text file** to send it through any messenger or e-mail.'),
    _Step('Send the key separately',
        'Tap **Copy key** and send the key through a different channel than the text file. '
            'Without the exact same key, nobody can open the file.'),
  ],
  decodeSteps: [
    _Step('Open the **DECODE** tab',
        'Tap **DECODE** at the top of the home screen.'),
    _Step('Import the encoded file',
        'Tap the dashed **Tap to import .txt** box and choose the text file you received. '
            'If it arrived in a messenger, save it to your phone first so you can find it. Tap the box again to change the file. '
            'A big file is first copied into Foggy, so **Preparing file…** appears for a moment (a big file can take a minute). Wait for it to finish and do not tap again.'),
    _Step('Enter the key',
        'Type the exact key the sender gave you, or tap [[paste]] to paste it from the clipboard. '
            'One wrong character, or a capital letter instead of a small one, makes decoding fail.'),
    _Step('Press **DECODE**',
        'Foggy prepares the text, checks the key and rebuilds the file while a progress ring shows the percentage. A big text file can take several minutes. You can tap **Cancel** at any moment.'),
    _Step('Preview and save',
        'Photos, videos and audio can be previewed right away. Tap **SAVE**: photos and videos go to your Gallery, every other file goes to Downloads. '
            'Tap **Done** when you are finished.'),
  ],
  historyPoints: [
    'Tap the round [[history]] button at the bottom of the home screen to see everything you have encoded or decoded, with the status of each.',
    'Open any item for its details. For an encoded item you can download the text file again (and copy the key, if you chose to save it). For a decoded item you can preview and save the file again.',
    'Items are kept on this phone only. Keys are NOT saved unless you tick **Save key in History** when encoding; a saved key is stored unencrypted, so use this only if you accept that risk. Use **Forget saved key** on an item or **Clear all** to remove them.',
  ],
  tips: [
    'Keep your key safe. If it is lost, the file cannot be recovered.',
    'Never send the key and the encoded text together in the same place.',
    'If decoding fails, check that you imported the complete, unedited text file, that the key is exactly the same (capital letters matter) and that the file really came from Foggy.',
    'Big files make big text files (about one third larger than the original), and that is normal. To send one, use **DOWNLOAD TEXT FILE** or **Share as text file** instead of copying. '
        'To decode a big text file your phone needs free space of roughly 2 to 3 times its size, so free up some storage if you see a "not enough storage" message.',
    'Foggy works without internet. Your files, keys and history never leave this phone.',
  ],
  creatorLabel: 'Created by',
  creatorName: 'Matin Ebadi',
  creatorNote: 'Use the link or the button below to send me an anonymous '
      'message, without your name, profile or identity being revealed. '
      'Suggestions and bug reports are welcome!',
  creatorWarn: 'Never send your keys or private files in this chat.',
  creatorOpen: 'Send an anonymous message',
  creatorCopy: 'Copy link',
  creatorOpenFailed: 'Could not open Telegram. The link was copied instead.',
  creatorCopied: 'Link copied',
);

const _fa = _T(
  tagline: 'هر فایلی را در مه پنهان کنید',
  intro: 'Foggy عکس‌ها، ویدیوها و فایل‌های شما را به متنی بی‌معنی و '
      'غیرقابل‌خواندن تبدیل می‌کند. این متن را در هر پیام‌رسان یا ایمیلی '
      'بفرستید؛ هیچ‌کس نمی‌تواند چیزی از آن بفهمد، مگر کسی که کلید را به او '
      'داده‌اید. با وارد کردن کلید، فایل اصلی دقیقاً همان‌طور که بود برمی‌گردد.',
  chips: [
    'بدون نیاز به اینترنت',
    'بدون حساب کاربری',
    'هر نوع فایل',
  ],
  overviewTitle: 'تصویر کلی',
  overview: [
    _Step('قفل کردن',
        'یک فایل و یک کلید انتخاب کنید. Foggy از آن‌ها یک فایل متنی رمزگذاری‌شده می‌سازد.'),
    _Step('ارسال',
        'فایل متنی و کلید را جداگانه و از دو مسیر متفاوت برای طرف مقابل بفرستید.'),
    _Step('باز کردن',
        'او فایل متنی را وارد برنامه می‌کند، همان کلید را می‌نویسد و فایل اصلی را پس می‌گیرد.'),
  ],
  encodeTitle: 'قفل کردن فایل',
  decodeTitle: 'باز کردن فایل',
  historyTitle: 'تاریخچه (History)',
  tipsTitle: 'نکات مهم',
  encodeSteps: [
    _Step('تب **ENCODE** را باز کنید',
        'این تب، اولین تب صفحهٔ اصلی است و به‌صورت پیش‌فرض انتخاب شده است.'),
    _Step('یک عنوان بنویسید (اختیاری)',
        'عنوان فقط برچسبی برای خودتان است تا بعداً این مورد را در History راحت پیدا کنید. اگر خالی بگذارید، نام فایل استفاده می‌شود.'),
    _Step('فایل را انتخاب کنید',
        'روی کادر خط‌چین **Tap to upload** بزنید و یکی از گزینه‌های **Image**، **Video** یا **File / Audio** را برگزینید (PDF، سند، موسیقی و هر فایل دیگری). '
            'نام و حجم فایل نمایش داده می‌شود تا مطمئن شوید. برای انتخاب فایل دیگر روی [[close]] بزنید.'),
    _Step('کلید را تعیین کنید',
        'کلید دلخواه خود را بنویسید (دست‌کم ۱۰ کاراکتر) یا با زدن [[sparkle]] یک کلید تصادفیِ قوی بسازید. با [[eye]] می‌توانید کلید را نشان دهید یا پنهان کنید. '
            'نوار زیر کادر هرچه کلید قوی‌تر باشد پُرتر می‌شود: کلید بلندتر، ترکیب حروف بزرگ و کوچک، عدد و نماد. '
            'گزینهٔ **Save key in History** زیر آن به‌صورت پیش‌فرض خاموش است؛ فقط اگر می‌خواهید بعداً بتوانید دوباره این کلید را کپی کنید، آن را بزنید.'),
    _Step('دکمهٔ **ENCODE** را بزنید',
        'یک حلقهٔ پیشرفت درصد کار را نشان می‌دهد. فایل‌های بزرگ‌تر زمان بیشتری می‌برند و هر زمان که بخواهید می‌توانید با **Cancel** آن را متوقف کنید.'),
    _Step('متن رمزگذاری‌شده را ذخیره یا ارسال کنید',
        'پس از پایان کار، با **DOWNLOAD TEXT FILE** آن را در پوشهٔ Downloads ذخیره کنید (یا محل ذخیره را در صفحهٔ سیستم انتخاب کنید)، '
            'یا با **Share as text file** از طریق هر پیام‌رسان یا ایمیل بفرستید.'),
    _Step('کلید را جداگانه بفرستید',
        'روی **Copy key** بزنید و کلید را از مسیری متفاوت با فایل متنی بفرستید. '
            'بدون همان کلید دقیق، هیچ‌کس نمی‌تواند فایل را باز کند.'),
  ],
  decodeSteps: [
    _Step('تب **DECODE** را باز کنید',
        'در بالای صفحهٔ اصلی روی **DECODE** بزنید.'),
    _Step('فایل رمزگذاری‌شده را وارد کنید',
        'روی کادر خط‌چین **Tap to import .txt** بزنید و فایل متنی‌ای را که دریافت کرده‌اید انتخاب کنید. '
            'اگر آن را از طریق پیام‌رسان گرفته‌اید، اول آن را روی گوشی ذخیره کنید تا پیدا شود. برای تغییر فایل، دوباره روی همین کادر بزنید. '
            'فایل بزرگ ابتدا داخل Foggy کپی می‌شود، پس برای لحظه‌ای عبارت **Preparing file…** را می‌بینید (فایل بزرگ ممکن است یک دقیقه طول بکشد). صبر کنید تمام شود و دوباره نزنید.'),
    _Step('کلید را وارد کنید',
        'دقیقاً همان کلیدی را بنویسید که فرستنده به شما داده است، یا با [[paste]] آن را از کلیپ‌بورد جای‌گذاری کنید. '
            'حتی یک کاراکتر اشتباه یا تفاوت حرف بزرگ و کوچک باعث شکست بازگشایی می‌شود.'),
    _Step('دکمهٔ **DECODE** را بزنید',
        'Foggy متن را آماده، کلید را بررسی و فایل را بازسازی می‌کند و در این مدت حلقهٔ پیشرفت درصد کار را نشان می‌دهد. فایل متنیِ بزرگ ممکن است چند دقیقه طول بکشد. هر لحظه می‌توانید **Cancel** را بزنید.'),
    _Step('پیش‌نمایش و ذخیره',
        'عکس، ویدیو و صدا همان‌جا قابل پیش‌نمایش‌اند. روی **SAVE** بزنید: عکس‌ها و ویدیوها در Gallery ذخیره می‌شوند و بقیهٔ فایل‌ها در Downloads. '
            'در پایان روی **Done** بزنید.'),
  ],
  historyPoints: [
    'روی دکمهٔ گرد [[history]] پایین صفحهٔ اصلی بزنید تا همهٔ عملیات رمزگذاری و بازگشایی‌تان را همراه با وضعیت هرکدام ببینید.',
    'هر مورد را که باز کنید، جزئیاتش نمایش داده می‌شود. برای مورد رمزگذاری‌شده می‌توانید فایل متنی را دوباره دانلود کنید (و اگر کلید را ذخیره کرده باشید، کپی‌اش کنید)؛ برای مورد بازگشایی‌شده هم می‌توانید فایل را دوباره پیش‌نمایش و ذخیره کنید.',
    'موارد فقط روی همین گوشی نگه‌داری می‌شوند. کلید فقط وقتی ذخیره می‌شود که هنگام رمزگذاری گزینهٔ **Save key in History** را بزنید؛ کلید ذخیره‌شده بدون رمز نگه‌داری می‌شود، پس فقط اگر این ریسک را می‌پذیرید فعالش کنید. با **Forget saved key** یا **Clear all** آن‌ها را پاک کنید.',
  ],
  tips: [
    'کلید را در جای امن نگه دارید. اگر گم شود، فایل قابل بازیابی نیست.',
    'هرگز کلید و متن رمزگذاری‌شده را با هم و در یک مکان نفرستید.',
    'اگر بازگشایی شکست خورد، بررسی کنید که فایل متنیِ کامل و ویرایش‌نشده را وارد کرده باشید، کلید دقیقاً یکسان باشد (حروف بزرگ و کوچک فرق دارند) و فایل واقعاً خروجی Foggy باشد.',
    'فایل‌های بزرگ، فایل متنیِ بزرگ می‌سازند (حدود یک‌سوم بزرگ‌تر از فایل اصلی) و این عادی است. برای ارسال، به‌جای کپی کردن از **DOWNLOAD TEXT FILE** یا **Share as text file** استفاده کنید. '
        'برای بازکردن فایل متنیِ بزرگ، گوشی شما تقریباً به ۲ تا ۳ برابر حجم آن فضای خالی نیاز دارد؛ اگر پیام «کمبود فضا» دیدید، کمی فضا آزاد کنید.',
    'Foggy بدون اینترنت کار می‌کند. فایل‌ها، کلیدها و تاریخچهٔ شما هرگز از این گوشی بیرون نمی‌روند.',
  ],
  creatorLabel: 'ساخته‌شده توسط',
  creatorName: 'متین عبادی',
  creatorNote: 'از طریق لینک یا دکمهٔ زیر می‌تونی بدون اینکه اسم، پروفایل و '
      'هویتت معلوم باشه برام پیام ناشناس بفرستی!',
  creatorWarn: 'هرگز کلید رمز یا فایل‌های خصوصی‌ات را در این چت نفرست.',
  creatorOpen: 'ارسال پیام ناشناس',
  creatorCopy: 'کپی لینک',
  creatorOpenFailed: 'باز کردن تلگرام ممکن نشد. به‌جای آن لینک کپی شد.',
  creatorCopied: 'لینک کپی شد',
);

                                                                      
const _chipIcons = [
  Icons.wifi_off_rounded,
  Icons.person_off_rounded,
  Icons.folder_open_rounded,
];
const _overviewIcons = [
  Icons.lock_rounded,
  Icons.ios_share_rounded,
  Icons.lock_open_rounded,
];
const _overviewColors = [SX.cyan, SX.violet, SX.mint];
const _encodeIcons = [
  Icons.tab_rounded,
  Icons.edit_note_rounded,
  Icons.cloud_upload_rounded,
  Icons.key_rounded,
  Icons.play_circle_rounded,
  Icons.download_rounded,
  Icons.send_rounded,
];
const _decodeIcons = [
  Icons.tab_rounded,
  Icons.upload_file_rounded,
  Icons.key_rounded,
  Icons.play_circle_rounded,
  Icons.save_alt_rounded,
];
const _tipIcons = [
  Icons.key_rounded,
  Icons.call_split_rounded,
  Icons.help_outline_rounded,
  Icons.description_rounded,
  Icons.wifi_off_rounded,
];
                                      
const _tipWarn = {0, 1};

const _inlineIcons = <String, IconData>{
  'sparkle': Icons.auto_awesome_rounded,
  'eye': Icons.visibility_rounded,
  'paste': Icons.content_paste_rounded,
  'close': Icons.close_rounded,
  'history': Icons.history_rounded,
};

const _warnColor = Color(0xFFFFB454);

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
                                                      
  _Lang _lang = _Lang.en;

  bool get _isFa => _lang == _Lang.fa;
  _T get _t => _isFa ? _fa : _en;

                                         
  String _num(int n) {
    if (!_isFa) return '$n';
    const d = '۰۱۲۳۴۵۶۷۸۹';
    return '$n'.split('').map((c) => d[int.parse(c)]).join();
  }

                                                            
  Widget _rich(String s, TextStyle base, Color accent) {
    final re = RegExp(r'\*\*(.+?)\*\*|\[\[(\w+)\]\]');
    final spans = <InlineSpan>[];
    var i = 0;
    for (final m in re.allMatches(s)) {
      if (m.start > i) spans.add(TextSpan(text: s.substring(i, m.start)));
      final label = m.group(1);
      if (label != null) {
                                                                              
        spans.add(TextSpan(
          text: '\u2066\u2009$label\u2009\u2069',
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w700,
            backgroundColor: accent.withValues(alpha: 0.13),
          ),
        ));
      } else {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Icon(_inlineIcons[m.group(2)] ?? Icons.circle,
                size: 16, color: accent),
          ),
        ));
      }
      i = m.end;
    }
    if (i < s.length) spans.add(TextSpan(text: s.substring(i)));
    return Text.rich(TextSpan(style: base, children: spans));
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
                                                                                
                                                         
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Expanded(
                    child: Text('About',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800)),
                  ),
                  _languageButton(),
                ]),
              ),
              const SizedBox(height: 12),
              Directionality(
                textDirection: _isFa ? TextDirection.rtl : TextDirection.ltr,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _hero(t),
                      const SizedBox(height: 16),
                      _creator(t),
                      const SizedBox(height: 16),
                      _overview(t),
                      const SizedBox(height: 16),
                      _guide(
                        title: t.encodeTitle,
                        badge: 'ENCODE',
                        color: SX.cyan,
                        gradient: SX.encodeGradient,
                        icon: Icons.lock_rounded,
                        steps: t.encodeSteps,
                        icons: _encodeIcons,
                      ),
                      const SizedBox(height: 16),
                      _guide(
                        title: t.decodeTitle,
                        badge: 'DECODE',
                        color: SX.mint,
                        gradient: SX.decodeGradient,
                        icon: Icons.lock_open_rounded,
                        steps: t.decodeSteps,
                        icons: _decodeIcons,
                      ),
                      const SizedBox(height: 16),
                      _history(t),
                      const SizedBox(height: 16),
                      _tips(t),
                    ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

                                                                          

  Widget _hero(_T t) {
    return GlassCard(
      borderColor: SX.cyan.withValues(alpha: 0.35),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SX.encodeGradient,
                boxShadow: [
                  BoxShadow(
                      color: SX.cyan.withValues(alpha: 0.45), blurRadius: 26),
                ],
              ),
              child: const Icon(Icons.lock_rounded, color: SX.bg, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                                                              
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: ShaderMask(
                        shaderCallback: (r) => const LinearGradient(
                                colors: [SX.cyan, SX.mint, SX.violet])
                            .createShader(r),
                        child: const Text('Foggy',
                            style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.1)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(t.tagline,
                        style: const TextStyle(
                            color: SX.text,
                            fontWeight: FontWeight.w600,
                            height: 1.4)),
                  ]),
            ),
          ]),
          const SizedBox(height: 18),
          Text(t.intro,
              style: const TextStyle(color: SX.muted, height: 1.65)),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < t.chips.length; i++) _chip(_chipIcons[i], t.chips[i]),
          ]),
        ]),
      ),
    );
  }

  Widget _chip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: SX.cyan.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: SX.cyan.withValues(alpha: 0.35)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: SX.cyan),
          const SizedBox(width: 7),
          Text(label,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        ]),
      );

                                                                          

  Future<void> _openCreatorLink() async {
    var opened = false;
    try {
      opened = await MediaSaver.openUrl(_creatorLink);
    } catch (_) {}
    if (opened) return;
    await Clipboard.setData(const ClipboardData(text: _creatorLink));
    _snack(_t.creatorOpenFailed);
  }

  Future<void> _copyCreatorLink() async {
    await Clipboard.setData(const ClipboardData(text: _creatorLink));
    _snack(_t.creatorCopied);
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Widget _creator(_T t) {
    return GlassCard(
      borderColor: SX.violet.withValues(alpha: 0.35),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SX.bg.withValues(alpha: 0.6),
                border: Border.all(color: SX.violet.withValues(alpha: 0.7)),
              ),
              child: Image.asset(
                'assets/images/creator_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person_rounded, color: SX.violet),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.creatorLabel,
                        style: const TextStyle(color: SX.muted, fontSize: 12.5)),
                    const SizedBox(height: 2),
                    Text(t.creatorName,
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w800)),
                  ]),
            ),
          ]),
          const SizedBox(height: 14),
          Text(t.creatorNote,
              style: const TextStyle(color: SX.muted, height: 1.65)),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.warning_amber_rounded, size: 18, color: _warnColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(t.creatorWarn,
                  style: const TextStyle(
                      color: _warnColor, height: 1.5, fontSize: 13)),
            ),
          ]),
          const SizedBox(height: 14),
          const Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              width: double.infinity,
              child: Text(_creatorLink,
                  style: const TextStyle(color: SX.cyan, fontSize: 12.5)),
            ),
          ),
          const SizedBox(height: 14),
          GradientButton(
            label: t.creatorOpen,
            icon: Icons.send_rounded,
            onPressed: _openCreatorLink,
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: _copyCreatorLink,
              icon: const Icon(Icons.copy_rounded, size: 18, color: SX.muted),
              label: Text(t.creatorCopy,
                  style: const TextStyle(color: SX.muted)),
            ),
          ),
        ]),
      ),
    );
  }

                                                                          

  Widget _overview(_T t) {
    return _card(
      title: t.overviewTitle,
      titleColor: SX.text,
      child: _timeline(
        count: t.overview.length,
        lineColor: SX.stroke,
        leading: (i) => _iconCircle(_overviewIcons[i], _overviewColors[i]),
        content: (i) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.overview[i].title,
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _overviewColors[i],
                      fontSize: 15)),
              const SizedBox(height: 3),
              Text(t.overview[i].body,
                  style: const TextStyle(
                      color: SX.muted, height: 1.5, fontSize: 13.5)),
            ]),
      ),
    );
  }

                                                                           

  Widget _guide({
    required String title,
    required String badge,
    required Color color,
    required Gradient gradient,
    required IconData icon,
    required List<_Step> steps,
    required List<IconData> icons,
  }) {
    assert(steps.length == icons.length);
    return GlassCard(
      borderColor: color.withValues(alpha: 0.30),
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  gradient: gradient, borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: SX.bg, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(badge,
                    style: TextStyle(
                        color: color,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2)),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          _timeline(
            count: steps.length,
            lineColor: color.withValues(alpha: 0.28),
            leading: (i) => Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.16),
                border: Border.all(color: color.withValues(alpha: 0.7)),
              ),
              child: Text(_num(i + 1),
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w800, fontSize: 14)),
            ),
            content: (i) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _rich(
                              steps[i].title,
                              const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  height: 1.35),
                              color),
                        ),
                        const SizedBox(width: 8),
                        Icon(icons[i],
                            size: 18, color: color.withValues(alpha: 0.75)),
                      ]),
                  const SizedBox(height: 5),
                  _rich(
                      steps[i].body,
                      const TextStyle(
                          color: SX.muted, height: 1.6, fontSize: 13.5),
                      color),
                ]),
          ),
        ]),
      ),
    );
  }

                                                                           

  Widget _history(_T t) {
    return _card(
      title: t.historyTitle,
      titleColor: SX.violet,
      leadingIcon: Icons.history_rounded,
      child: Column(children: [
        for (var i = 0; i < t.historyPoints.length; i++)
          Padding(
            padding: EdgeInsets.only(
                bottom: i == t.historyPoints.length - 1 ? 0 : 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: SX.violet),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _rich(
                    t.historyPoints[i],
                    const TextStyle(
                        color: SX.muted, height: 1.6, fontSize: 13.5),
                    SX.violet),
              ),
            ]),
          ),
      ]),
    );
  }

                                                                           

  Widget _tips(_T t) {
    return _card(
      title: t.tipsTitle,
      titleColor: SX.text,
      leadingIcon: Icons.lightbulb_rounded,
      child: Column(children: [
        for (var i = 0; i < t.tips.length; i++)
          Builder(builder: (_) {
            final warn = _tipWarn.contains(i);
            final c = warn ? _warnColor : SX.cyan;
            return Container(
              margin: EdgeInsets.only(bottom: i == t.tips.length - 1 ? 0 : 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.withValues(alpha: 0.28)),
              ),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(_tipIcons[i], size: 20, color: c),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _rich(
                          t.tips[i],
                          const TextStyle(
                              color: SX.text, height: 1.55, fontSize: 13.5),
                          c),
                    ),
                  ]),
            );
          }),
      ]),
    );
  }

                                                                           

  Widget _card({
    required String title,
    required Color titleColor,
    required Widget child,
    IconData? leadingIcon,
  }) {
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, color: titleColor, size: 22),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(title,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: titleColor)),
            ),
          ]),
          const SizedBox(height: 18),
          child,
        ]),
      ),
    );
  }

  Widget _iconCircle(IconData icon, Color color) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.16),
          border: Border.all(color: color.withValues(alpha: 0.7)),
        ),
        child: Icon(icon, size: 17, color: color),
      );

                                                                         
  Widget _timeline({
    required int count,
    required Color lineColor,
    required Widget Function(int) leading,
    required Widget Function(int) content,
  }) {
    return Column(children: [
      for (var i = 0; i < count; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: 32,
              child: Column(children: [
                leading(i),
                if (i < count - 1)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                          color: lineColor,
                          borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
              ]),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: i == count - 1 ? 0 : 20),
                child: content(i),
              ),
            ),
          ]),
        ),
    ]);
  }

                                                                          
  Widget _languageButton() {
    return PopupMenuButton<_Lang>(
      tooltip: 'Language',
      icon: const Icon(Icons.language_rounded, size: 28),
      color: SX.surface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      initialValue: _lang,
      onSelected: (l) => setState(() => _lang = l),
      itemBuilder: (_) => [
        CheckedPopupMenuItem<_Lang>(
          value: _Lang.en,
          checked: _lang == _Lang.en,
          child: const Text('English'),
        ),
        CheckedPopupMenuItem<_Lang>(
          value: _Lang.fa,
          checked: _lang == _Lang.fa,
          child: const Text('فارسی'),
        ),
      ],
    );
  }
}
