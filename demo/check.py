"""Render the actual local website and exercise IME preview, tap, hold, copy simulation and reset."""
from io import BytesIO
from pathlib import Path
from playwright.sync_api import sync_playwright
from PIL import Image

out = Path("demo-shots")
out.mkdir(exist_ok=True)
with sync_playwright() as pw:
    browser = pw.chromium.launch(channel='chrome')
    page = browser.new_page(reduced_motion='reduce')
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto(Path("demo/index.html").resolve().as_uri())
    for width in [320,390,768,1024,1360]:
        page.set_viewport_size(dict(width=width, height=850))
        assert page.evaluate("document.documentElement.scrollWidth <= window.innerWidth"), width
        if width in (390,1360):
            page.screenshot(path=out / f"{width}.png")
    hud = page.locator("#hud")
    shift = page.locator("#shift")
    assert hud.is_visible() and hud.inner_text() == "中"
    frames = []
    def shot():
        picture = page.locator(".play").screenshot()
        frames.append(Image.open(BytesIO(picture)).convert('RGB'))
    def expect(value):
        actual = page.locator('#mode').inner_text()
        assert actual == value, actual
    shot()
    for lang in ('英','中'):
        shift.click()
        assert hud.is_visible() and hud.inner_text() == lang
        assert page.locator('#ime').inner_text() == lang
        shot()
        hud.wait_for(state="hidden", timeout=1800)
        shot()
    shift.focus()
    page.keyboard.press("Space")
    assert hud.inner_text() == "英"
    page.wait_for_timeout(320)
    shift.click()
    page.wait_for_timeout(390)
    assert hud.is_visible() and hud.inner_text() == "中"
    page.click('#caps')
    assert not hud.is_visible()
    expect('NORMAL')
    shot()
    page.click('#reset')
    expect('INSERT')
    shot()
    page.hover('#caps')
    page.mouse.down()
    page.wait_for_timeout(370)
    expect('CTRL')
    shot()
    page.mouse.up()
    expect('INSERT')
    shot()
    page.click('#hold')
    expect('CTRL+C')
    shot()
    page.click('#reset')
    page.focus('#caps')
    page.keyboard.press("Enter")
    expect('NORMAL')
    page.focus('#caps')
    page.keyboard.down('Space')
    page.wait_for_timeout(400)
    page.keyboard.up('Space')
    expect('NORMAL')
    assert page.locator('#ime').inner_text() == '英'
    page.click('details:nth-child(2) summary')
    assert page.locator('details:nth-child(2)').get_attribute('open') is not None
    mobile = browser.new_page(viewport=dict(width=390, height=840), has_touch=True, is_mobile=True)
    mobile.goto(Path("demo/index.html").resolve().as_uri())
    mobile.tap("#shift")
    assert mobile.locator("#hud").inner_text() == "英"
    mobile.tap("#caps")
    assert mobile.locator("#mode").inner_text() == "NORMAL"
    assert not mobile.locator("#hud").is_visible()
    assert not errors, errors
    frames[0].save(out / "demo.gif", save_all=True, append_images=frames[1:], duration=[1600,650,1500,650,1500,2200,1400,1800,1500,2200], loop=0)
    browser.close()
