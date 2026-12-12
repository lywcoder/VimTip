"""Render the actual local website and exercise tap, hold, copy simulation and reset."""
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
    frames = []
    def shot():
        picture = page.locator(".play").screenshot()
        frames.append(Image.open(BytesIO(picture)).convert('RGB'))
    def expect(value):
        actual = page.locator('#mode').inner_text()
        assert actual == value, actual
    shot()
    page.click('#caps')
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
    page.click('details:nth-child(2) summary')
    assert page.locator('details:nth-child(2)').get_attribute('open') is not None
    assert not errors, errors
    frames[0].save(out / "demo.gif", save_all=True, append_images=frames[1:], duration=[2500,3000,1500,2500,2500,3000], loop=0)
    browser.close()
