"""Build NOVA VPN's launcher, tray, notification and TV assets.

Run python tool/app_icons.py from app/ with Pillow installed. The supplied
assets/logo.png remains the immutable source for the full-color tile; the
native Android vectors use its shield, star and orbit so small icons stay crisp.
"""
import os

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
APP = os.path.join(HERE, '..')
CORE = os.path.join(APP, '..', 'core')
RES = os.path.join(APP, 'android', 'app', 'src', 'main', 'res')

# Android's adaptive-icon visible area is the middle 72 dp of its 108 dp
# canvas. Keeping the supplied tile at that size prevents its glow being
# cropped by a circular or rounded launcher mask.
ART = 72 / 108
INK = (8, 13, 24, 255)  # Midnight Black #080D18
DENSITY = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
WINDOWS_SIZES = [16, 20, 24, 32, 40, 48, 64, 128, 256]

ADAPTIVE = '''<?xml version="1.0" encoding="utf-8"?>
<!-- NOVA VPN on Android 8+: the supplied mark over Midnight Black.
     On Android 13+ with themed icons, the shield/star monochrome layer
     uses the theme's colors. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
'''


def symbol(size):
    """Load the supplied NOVA tile at the requested square size."""
    with Image.open(os.path.join(APP, 'assets', 'logo.png')) as source:
        return source.convert('RGBA').resize((size, size), Image.LANCZOS)


def android_vector(filename, dp, _share):
    """Write the crisp shield/star vectors used by Android icons."""
    shield = 'M54,18L84,29L84,52C84,72 70,86 54,92C38,86 24,72 24,52L24,29Z'
    star = 'M54,31L60,48L77,54L60,60L54,77L48,60L31,54L48,48Z'
    if filename == 'ic_stat_logo.xml':
        paths = [
            f'    <path android:fillColor="#00000000" android:strokeColor="#FFFFFFFF" android:strokeWidth="5" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="{shield}" />',
            f'    <path android:fillColor="#FFFFFFFF" android:pathData="{star}" />',
        ]
    else:
        paths = [
            f'    <path android:fillColor="#00000000" android:strokeColor="#FFFFFFFF" android:strokeWidth="4" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="{shield}" />',
            f'    <path android:fillColor="#FFFFFFFF" android:pathData="{star}" />',
            '    <path android:fillColor="#00000000" android:strokeColor="#FFFFFFFF" android:strokeWidth="3" android:strokeLineCap="round" android:pathData="M22,65C36,48 70,43 88,56" />',
            '    <path android:fillColor="#FFFFFFFF" android:pathData="M82,52m-4,0a4,4 0,1 1,8 0a4,4 0,1 1,-8 0" />',
        ]
    with open(os.path.join(RES, 'drawable', filename), 'w', newline='\n') as out:
        out.write(f'''<?xml version="1.0" encoding="utf-8"?>
<!-- NOVA's shield, star and orbit for Android's themed launcher icon. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{dp}dp" android:height="{dp}dp"
    android:viewportWidth="108" android:viewportHeight="108">
''')
        out.write('\n'.join(paths) + '\n</vector>\n')


def art_layer(art, size, share):
    """The art's visible part, its larger side share of size, centered."""
    art = art.crop(art.getchannel('A').getbbox())
    scale = size * share / max(art.size)
    w, h = max(1, round(art.width * scale)), max(1, round(art.height * scale))
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    layer.alpha_composite(art.resize((w, h), Image.LANCZOS), ((size - w) // 2, (size - h) // 2))
    return layer


def tile(glyph, size):
    """The visible middle of the adaptive icon, rounded."""
    canvas = round(size * 108 / 72)
    full = Image.new('RGBA', (canvas, canvas), INK)
    full.alpha_composite(art_layer(glyph, canvas, ART))
    cut = (canvas - size) // 2
    square = full.crop((cut, cut, cut + size, cut + size))
    mask = Image.new('L', (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size - 1, size - 1], radius=size // 5, fill=255)
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(square, (0, 0), mask)
    return out


def android(glyph):
    android_vector('ic_launcher_monochrome.xml', 108, ART)
    android_vector('ic_stat_logo.xml', 24, 0.92)
    for dpi, k in DENSITY.items():
        folder = os.path.join(RES, 'mipmap-' + dpi)
        os.makedirs(folder, exist_ok=True)
        px = round(108 * k)
        art_layer(glyph, px, ART).save(os.path.join(folder, 'ic_launcher_foreground.png'), optimize=True)
        Image.new('RGBA', (px, px), INK).save(os.path.join(folder, 'ic_launcher_background.png'), optimize=True)
        tile(glyph, round(48 * k)).save(os.path.join(folder, 'ic_launcher.png'), optimize=True)
    folder = os.path.join(RES, 'mipmap-anydpi-v26')
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, 'ic_launcher.xml'), 'w', newline='\n') as f:
        f.write(ADAPTIVE)


def tv_banner(glyph):
    """Android TV's banner, which its home screen shows in the apps row:
    the symbol and the name, 320 x 180 px (160 x 90 dp at xhdpi), on the
    app's dark navy (its night theme), which stands out from the TV's black
    home screen as the other apps' tiles do."""
    from PIL import ImageFont
    w, h = 320, 180
    out = Image.new('RGBA', (w, h), INK)
    mark = art_layer(glyph, 80, 1.0)
    out.alpha_composite(mark, (120, 25))
    font = ImageFont.truetype(os.path.join(APP, 'assets', 'fonts', 'Inter', 'Inter-Bold.ttf'), 24)
    ImageDraw.Draw(out).text((160, 130), 'NOVA VPN', anchor='mm', font=font, fill='white')
    folder = os.path.join(RES, 'drawable-xhdpi')
    os.makedirs(folder, exist_ok=True)
    out.save(os.path.join(folder, 'banner.png'), optimize=True)


def crisp(art, size):
    """A small size: shrunk from the full art, then sharpened and given a
    little more contrast and color, which a few pixels otherwise lose."""
    image = art_layer(art, size, 1.0)
    alpha = image.getchannel('A')
    rgb = image.convert('RGB').filter(ImageFilter.UnsharpMask(radius=0.6 if size <= 24 else 0.8, percent=120, threshold=0))
    rgb = ImageEnhance.Color(ImageEnhance.Contrast(rgb).enhance(1.06)).enhance(1.10)
    out = rgb.convert('RGBA')
    out.putalpha(alpha)
    return out


def write_ico(path, art):
    # Each size drawn from the full art; up to 48 px sharpened.
    images = [crisp(art, n) if n <= 48 else art_layer(art, n, 1.0) for n in WINDOWS_SIZES]
    images[-1].save(path, format='ICO', sizes=[(n, n) for n in WINDOWS_SIZES], append_images=images[:-1])


MACOS_SIZES = [16, 32, 64, 128, 256, 512, 1024]


def macos_icon(glyph):
    """The 1024 px macOS icon: the navy tile, 824 px with rounded corners,
    over a soft shadow, the symbol in its middle."""
    size, body = 1024, 824
    off = (size - body) // 2
    mask = Image.new('L', (body, body), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, body - 1, body - 1], radius=round(body * 0.225), fill=255)
    shadow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    shadow.paste((0, 0, 0, 90), (off, off + 12), mask)
    out = shadow.filter(ImageFilter.GaussianBlur(14))
    face = Image.new('RGBA', (body, body), INK)
    face.alpha_composite(art_layer(glyph, body, ART * 108 / 72 * 0.9))
    out.paste(face, (off, off), mask)
    return out


def macos(glyph):
    folder = os.path.join(APP, 'macos', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
    big = macos_icon(glyph)
    for n in MACOS_SIZES:
        big.resize((n, n), Image.LANCZOS).save(os.path.join(folder, 'app_icon_%d.png' % n), optimize=True)


def windows(tile_art):
    write_ico(os.path.join(APP, 'windows', 'runner', 'resources', 'app_icon.ico'), tile_art)


def core(tile_art):
    desktop = os.path.join(CORE, 'internal', 'desktop')
    write_ico(os.path.join(desktop, 'appicon.ico'), tile_art)
    art_layer(tile_art, 192, 1.0).save(os.path.join(CORE, 'internal', 'service', 'web', 'icon.png'), optimize=True)


# The tray's state colors: Ice Cyan while connected, semantic red on an
# error, and Electric Blue while Windows' system proxy points at the proxy,
# faded while asleep.
DOT_GOOD, DOT_BAD = (101, 199, 255), (226, 40, 80)
DOT_SET = (37, 139, 255)
TRAY_SIZES = [16, 20, 24, 32, 48, 64]


def asleep(color):
    return tuple(round(c * 0.45 + g * 0.55) for c, g in zip(color, (150, 160, 158)))


def tray_icon(frame=0, dot=None):
    """Four positions along the top edge show progress. A badge at the
    lower right keeps the state legible even in a 16 px Windows tray."""
    img = tile(symbol(512), 320)
    d = ImageDraw.Draw(img)
    if frame:
        x = 58 + (frame - 1) * 68
        d.rounded_rectangle((x - 24, 15, x + 24, 40), radius=12, fill='#FFC56D')
    if dot:
        d.ellipse((182, 182, 319, 319), fill=INK)
        d.ellipse((198, 198, 307, 307), fill=dot)
    return img.resize((80, 80), Image.LANCZOS)


def tray_size(big, n):
    image = big.resize((n, n), Image.LANCZOS)
    # Remove near-transparent ringing introduced by Lanczos on tiny icons.
    image.putalpha(image.getchannel('A').point(lambda a: 0 if a < 4 else a))
    return image


def save_ico(path, big):
    images = [tray_size(big, n) for n in TRAY_SIZES]
    images[-1].save(path, format='ICO', sizes=[(n, n) for n in TRAY_SIZES], append_images=images[:-1])


def tray():
    # The app's tray.
    app = os.path.join(APP, 'assets', 'tray')
    icons = {
        'off': tray_icon(),
        'on': tray_icon(dot=DOT_GOOD),
        'idle': tray_icon(dot=DOT_GOOD),
        'error': tray_icon(dot=DOT_BAD),
    }
    # Connecting: advance the amber light.
    for frame in range(1, 5):
        icons['busy%d' % frame] = tray_icon(frame)
    for name, big in icons.items():
        save_ico(os.path.join(app, name + '.ico'), big)
        # Linux (AppIndicator) takes a .png; 64 px stays sharp when scaled.
        tray_size(big, 64).save(os.path.join(app, name + '.png'), optimize=True)
    # The core's tray: an .ico for Windows, a 32 px .png elsewhere.
    folder = os.path.join(CORE, 'internal', 'desktop', 'tray')
    os.makedirs(folder, exist_ok=True)
    states = {
        'running': tray_icon(dot=DOT_GOOD),
        'set': tray_icon(dot=DOT_SET),
        'running-asleep': tray_icon(dot=asleep(DOT_GOOD)),
        'set-asleep': tray_icon(dot=asleep(DOT_SET)),
        'waiting': tray_icon(1),
        'error': tray_icon(dot=DOT_BAD),
        'off': tray_icon(),
    }
    for name, big in states.items():
        save_ico(os.path.join(folder, name + '.ico'), big)
        tray_size(big, 32).save(os.path.join(folder, name + '.png'), optimize=True)


def main():
    glyph = symbol(1536)
    square = tile(glyph, 1024)
    art_layer(square, 512, 1.0).save(
        os.path.join(APP, 'linux/runner/resources/app_icon.png'), optimize=True
    )
    # Documentation uses the supplied NOVA tile directly, not a regenerated
    # variant of the old icon.
    symbol(512).save(os.path.join(APP, '../docs/images/logo.png'), optimize=True)
    android(glyph)
    tv_banner(glyph)
    macos(glyph)
    windows(square)
    core(square)
    tray()


if __name__ == '__main__':
    main()
