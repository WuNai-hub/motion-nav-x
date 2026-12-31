#!/usr/bin/env python3
"""生成插件市场封面图 docs/marketplace/assets/cover_hd.jpg（2400×1200）。

设计：左侧品牌标题 + 10 款清单；右侧 2×5 网格展示 10 款导航特写（crop_01..10），
保证在插件市场列表的小缩略图里也能看到多款底部导航，而不是只有一款。
依赖：Pillow（PIL）；字体使用 macOS 自带的 Hiragino Sans GB。
用法：python3 scripts/release/make_marketplace_cover.py
"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
import glob, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ASSETS = os.path.join(ROOT, 'docs', 'marketplace', 'assets')
OUT = os.path.join(ASSETS, 'cover_hd.jpg')
W, H = 2400, 1200
FONT_PATH = '/System/Library/Fonts/Hiragino Sans GB.ttc'


def font(size, bold=False):
    return ImageFont.truetype(FONT_PATH, size, index=2 if bold else 0)


def main():
    # ---------- background ----------
    img = Image.new('RGB', (W, H), (7, 20, 24))
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)], fill=(int(7 + 8 * t), int(21 + 18 * t), int(25 + 20 * t)))

    # mint radial glow top-left
    glow = Image.new('RGB', (W, H), (0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-400, -500, 1300, 700], fill=(18, 62, 56))
    glow = glow.filter(ImageFilter.GaussianBlur(220))
    img = ImageChops.add(img, glow)
    d = ImageDraw.Draw(img)

    # ---------- left text block ----------
    LX = 110
    d.text((LX, 150), 'uni_modules · dange-mx-bottom-nav', font=font(32), fill=(112, 196, 172))
    d.text((LX, 215), 'MX Bottom Nav', font=font(116, True), fill=(247, 251, 250))
    d.rounded_rectangle([LX, 372, LX + 200, 378], radius=3, fill=(92, 205, 167))
    d.text((LX, 410), '10 款 canvas 自绘底部导航', font=font(58, True), fill=(233, 243, 240))
    d.text((LX, 492), 'uni-app x · 蒸汽模式 · 零图片 · 零依赖', font=font(36), fill=(150, 196, 184))

    bullets = [
        'expand / island / line / lens / flip',
        'orbit / drawer / spot / split / ink',
        'theme · preset · items 主题定制',
        'v-model · @change · motion · paused',
    ]
    by = 640
    for i, t in enumerate(bullets):
        col = (112, 196, 172) if i < 2 else (150, 196, 184)
        d.ellipse([LX, by + 12, LX + 12, by + 24], fill=(92, 205, 167))
        d.text((LX + 30, by), t, font=font(32), fill=col)
        by += 62

    # big "10" stat bottom-left
    f10 = font(176, True)
    d.text((LX, 900), '10', font=f10, fill=(92, 205, 167))
    w10 = d.textlength('10', font=f10)
    bx = int(LX + w10 + 28)
    d.text((bx, 955), '种底部导航', font=font(54, True), fill=(233, 243, 240))
    d.text((bx, 1030), 'Android · iOS · Web · 微信小程序 · 支付宝小程序 · 鸿蒙', font=font(26), fill=(130, 176, 164))

    # ---------- right grid: 2 cols x 5 rows, all 10 crops ----------
    crops = sorted(glob.glob(os.path.join(ASSETS, 'crop_*.png')))
    assert len(crops) == 10, len(crops)
    GX0, GY0, GAP = 1300, 70, 22
    COLS, ROWS = 2, 5
    CW = (W - GX0 - 60 - GAP) // COLS
    CH = (H - 2 * GY0 - (ROWS - 1) * GAP) // ROWS
    RAD = 26

    def rounded_mask(size, r):
        m = Image.new('L', size, 0)
        ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=r, fill=255)
        return m

    for idx, path in enumerate(crops):
        col = idx // ROWS
        row = idx % ROWS
        x0 = GX0 + col * (CW + GAP)
        y0 = GY0 + row * (CH + GAP)
        im = Image.open(path).convert('RGB')
        iw, ih = im.size
        sc = max(CW / iw, CH / ih)
        nw, nh = int(round(iw * sc)), int(round(ih * sc))
        im2 = im.resize((nw, nh), Image.LANCZOS)
        l = (nw - CW) // 2
        t = (nh - CH) // 2
        card = im2.crop((l, t, l + CW, t + CH))
        img.paste(card, (x0, y0), rounded_mask((CW, CH), RAD))
        d.rounded_rectangle([x0, y0, x0 + CW - 1, y0 + CH - 1], radius=RAD, outline=(255, 255, 255), width=2)

    img.save(OUT, quality=96, subsampling=0, optimize=True)
    print('COVER_OK', OUT, os.path.getsize(OUT), 'bytes', img.size)


if __name__ == '__main__':
    main()
