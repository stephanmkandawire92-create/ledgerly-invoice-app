from PIL import Image

source = Image.open("assets/icon/ledgerly_icon.png").convert("RGBA")

source.thumbnail((256, 256), Image.Resampling.LANCZOS)

canvas = Image.new("RGBA", (256, 256), (255, 255, 255, 0))
canvas.alpha_composite(
    source,
    ((256-source.width)//2, (256-source.height)//2)
)

canvas.save(
    "windows/runner/resources/app_icon.ico",
    format="ICO",
    sizes=[(16,16),(24,24),(32,32),(48,48),(64,64),(128,128),(256,256)]
)

print("SUCCESS: Ledgerly Windows icon generated")
